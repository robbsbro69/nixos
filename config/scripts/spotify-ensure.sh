#!/usr/bin/env bash
# spotify-ensure.sh — make Spotify actually appear.
#
# Failure modes this handles:
#   * a launch right after the previous instance closed can die at startup and
#     leave a stale Chromium singleton (SingletonLock/Cookie/Socket)
#   * a live-but-windowless main process makes every new `spotify` print
#     "Opening in existing browser session." and exit with no window
#   * Chromium 146 registers its portal scope over D-Bus at startup; that call
#     can stall, so a failed launch gets one clean retry instead of a dead wait
#
# With no arguments: focus a running Spotify window, or clear a stuck instance
# and start a fresh one. With arguments (spotify: URIs, files): forward them to
# Spotify's normal single-instance handling.
#
# Spotify is launched in its own systemd user scope (app.slice), not in the
# launcher's cgroup. Chromium only moves the browser PID into its portal scope,
# so the GPU / network / storage helpers would otherwise stay in
# quickshell.service and die whenever Quickshell restarts.
#
# Everything lands in ~/.cache/spotify-ensure.log, including per-attempt timing.

set -u

# The Quickshell launcher runs as a systemd user service without
# XDG_SESSION_TYPE. The spicetify wrapper unsets DISPLAY (NIXOS_OZONE_WL=1), so
# without this Chromium cannot select the Wayland backend and Spotify exits 1
# in ~300ms with no output.
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-wayland}"

BASE="${XDG_CACHE_HOME:-$HOME/.cache}"
LOG="$BASE/spotify-ensure.log"
CACHE="$BASE/spotify"
mkdir -p "$CACHE"

POLL_MS=6000       # per attempt
DEAD_AFTER_MS=3000 # no Spotify process at all for this long → retry

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$LOG"; }
now_ms() { date +%s%3N; }

spotify_ws() {
	hyprctl clients -j 2>/dev/null |
		jq -r '.[] | select(((.class // "") | ascii_downcase) == "spotify") | .workspace.id' 2>/dev/null |
		head -n1
}

focus_ws() {
	case "$1" in '' | null) return 0 ;; esac
	hyprctl dispatch "hl.dsp.focus({ workspace = $1 })" >/dev/null 2>&1 || true
}

wrapped_pids() { pgrep -f 'share/spotify/\.spotify-wrapped( |$)' 2>/dev/null; }
main_pid() { pgrep -f 'share/spotify/\.spotify-wrapped --no-zygote$' 2>/dev/null | head -n1; }
scope_clients() { pgrep -f '^([^ ]*/)?systemd-run --user --scope.*spotify' 2>/dev/null; }

# TERM the whole CEF tree (and the systemd-run client), give it 1 s, then
# SIGKILL. A windowless instance is cleared immediately instead of being left
# behind for the next launch to hand off to.
stop_spotify() {
	local pid left
	pid=$(main_pid)
	[ -n "$pid" ] && log "stopping pid=$pid"
	pkill -TERM -f 'share/spotify/\.spotify-wrapped( |$)' 2>/dev/null || true
	pkill -TERM -f '^([^ ]*/)?systemd-run --user --scope.*spotify' 2>/dev/null || true
	for _ in $(seq 1 4); do
		left=$(wrapped_pids)$(scope_clients)
		[ -z "$left" ] && return 0
		sleep 0.25
	done
	log "still alive after TERM — SIGKILL"
	pkill -KILL -f 'share/spotify/\.spotify-wrapped( |$)' 2>/dev/null || true
	pkill -KILL -f '^([^ ]*/)?systemd-run --user --scope.*spotify' 2>/dev/null || true
	sleep 0.2
}

clear_singleton() {
	rm -f "$CACHE/SingletonLock" "$CACHE/SingletonCookie" "$CACHE/SingletonSocket"
}

SPOTIFY_BIN=$(command -v spotify 2>/dev/null) || {
	log "ERROR: spotify not on PATH"
	exit 1
}

# With arguments (spotify: URIs, files): hand off to the normal single-instance.
if [ "$#" -gt 0 ]; then
	log "open request: $*"
	exec "$SPOTIFY_BIN" --no-zygote "$@"
fi

# Already up? Focus it without touching the lock at all.
ws=$(spotify_ws)
if [ -n "$ws" ]; then
	log "running pid=$(main_pid) on ws=$ws — focusing"
	focus_ws "$ws"
	exit 0
fi

# One trigger at a time. A concurrent press waits a moment (instead of silently
# vanishing), then gives up because the other run is already starting Spotify.
exec 9>"$BASE/spotify-ensure.lock"
flock -w 1 9 || exit 0

ws=$(spotify_ws)   # re-check: the other run may have mapped the window by now
if [ -n "$ws" ]; then
	log "running pid=$(main_pid) on ws=$ws — focusing"
	focus_ws "$ws"
	exit 0
fi

# A live-but-windowless instance will swallow the next launch, so clear it now.
if [ -n "$(wrapped_pids)" ]; then
	log "no window but Spotify is running — stopping it"
	stop_spotify
fi
clear_singleton

# Start one attempt in its own scope; -f detaches so the launcher returns.
spawn_spotify() {
	if command -v systemd-run >/dev/null 2>&1; then
		setsid -f systemd-run --user --scope --collect --slice=app.slice -- \
			"$SPOTIFY_BIN" --no-zygote >>"$LOG" 2>&1 9>&-
	else
		log "systemd-run missing — launching directly"
		setsid -f "$SPOTIFY_BIN" --no-zygote >>"$LOG" 2>&1 9>&-
	fi
}

attempt=1
while [ "$attempt" -le 2 ]; do
	t0=$(now_ms)
	log "starting spotify (attempt $attempt)"
	spawn_spotify

	while :; do
		elapsed=$(( $(now_ms) - t0 ))
		ws=$(spotify_ws)
		if [ -n "$ws" ]; then
			log "started pid=$(main_pid) on ws=$ws after ${elapsed}ms (attempt $attempt) — focusing"
			focus_ws "$ws"
			exit 0
		fi
		if [ "$elapsed" -ge "$POLL_MS" ]; then
			log "attempt $attempt: no window after ${elapsed}ms — stopping"
			break
		fi
		if [ -z "$(wrapped_pids)" ] && [ "$elapsed" -ge "$DEAD_AFTER_MS" ]; then
			log "attempt $attempt: Spotify exited before a window — stopping"
			break
		fi
		sleep 0.1
	done

	stop_spotify
	clear_singleton
	attempt=$((attempt + 1))
done

log "ERROR: no Spotify window after 2 attempts"
exit 1
