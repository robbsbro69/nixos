#!/usr/bin/env bash
# headphone-battery-sample.sh — one sample of every paired Bluetooth device that reports a battery.
# Runs from a systemd user timer every 2 min (modules/home/media/headphone-battery.nix).
#   dev-<MAC>.tsv : epoch <TAB> iso <TAB> battery <TAB> play|idle|on|off <TAB> profile
#                   appended on change + a 10 min heartbeat while connected (nothing while off)
#   devices.tsv   : one line per paired device, rewritten every run — the UI reads this
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/headphone-battery"
MANIFEST="$STATE_DIR/devices.tsv"
HEARTBEAT=600

mkdir -p "$STATE_DIR"
exec 9>"$STATE_DIR/.lock"
flock -n 9 || exit 0

now=$(date +%s)
iso=$(date -Iseconds)
manifest_tmp=$(mktemp "$STATE_DIR/.devices.XXXXXX") || exit 0
printf '# id\tname\ticon\tkind\tbatt\tconnected\tstate\tprofile\tepoch\n' > "$manifest_tmp"

bluetoothctl devices 2>/dev/null | sed -r 's/\x1b\[[0-9;]*m//g' | while read -r _ mac name; do
  [ -n "$mac" ] || continue
  info=$(bluetoothctl info "$mac" 2>/dev/null)
  name=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*Name: //p' | head -1)
  icon=$(printf '%s\n' "$info" | sed -n 's/^[[:space:]]*Icon: //p' | head -1)
  conn=0
  printf '%s\n' "$info" | grep -q 'Connected: yes' && conn=1

  case "$icon" in
    audio*) kind=audio ;;
    input*) kind=input ;;
    *) kind=other ;;
  esac

  batt=""
  state=off
  profile=""
  if [ "$conn" = 1 ]; then
    dev="/org/bluez/hci0/dev_${mac//:/_}"
    raw=$(busctl --system get-property org.bluez "$dev" org.bluez.Battery1 Percentage 2>/dev/null | awk '{print $2}')
    case "$raw" in
      ''|*[!0-9]*) batt="" ;;
      *) batt=$raw; [ "$batt" -gt 100 ] && batt=100 ;;
    esac
    if [ "$kind" = "audio" ]; then
      profile=$(pactl list cards 2>/dev/null \
                | awk -v c="Name: bluez_card.${mac//:/_}" '$0 ~ c { f=1 } f && /Active Profile:/ { sub(/.*Active Profile: */, ""); print; exit }')
      sink=$(pactl list short sinks 2>/dev/null \
             | awk -v m="bluez_output.${mac//:/_}" 'index($2, m) { print $NF; exit }')
      if [ "$sink" = "RUNNING" ]; then state="play"; else state="idle"; fi
    else
      state="on"
    fi
  fi

  ledger="$STATE_DIR/dev-${mac//:/_}.tsv"
  [ -s "$ledger" ] || printf '# epoch\tiso\tbatt\tstate\tprofile\n' > "$ledger"
  last_ts=$(tail -n 1 "$ledger" 2>/dev/null | cut -f1)
  prev_state=$(tail -n 1 "$ledger" 2>/dev/null | cut -f4)
  prev_batt=$(tail -n 1 "$ledger" 2>/dev/null | cut -f3)
  prev_prof=$(tail -n 1 "$ledger" 2>/dev/null | cut -f5)

  write=0
  if [ "$state" = "off" ]; then
    [ "$prev_state" != "off" ] && [ -n "$prev_state" ] && write=1
  else
    [ "$batt" != "$prev_batt" ] && write=1
    [ "$state" != "$prev_state" ] && write=1
    [ "$profile" != "$prev_prof" ] && write=1
    case "$last_ts" in
      ''|*[!0-9]*) write=1 ;;
      *) [ $((now - last_ts)) -ge "$HEARTBEAT" ] && write=1 ;;
    esac
  fi
  [ "$write" = "1" ] && printf '%s\t%s\t%s\t%s\t%s\n' "$now" "$iso" "$batt" "$state" "$profile" >> "$ledger"

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$mac" "${name:-$mac}" "$icon" "$kind" "$batt" "$conn" "$state" "$profile" "$now" >> "$manifest_tmp"
done

mv -f "$manifest_tmp" "$MANIFEST"
exit 0
