-- ~/.config/hypr/hyprland/rules.lua

-- No shadow for tiled windows
hl.window_rule({
	match = { float = false },
	no_shadow = true,
})

-- No shadow on floating windows/dialogs.
hl.window_rule({ match = { float = true }, no_shadow = true })

-- Floating dialogs/menus should stay fully opaque. Without the overrides the
-- global inactive_opacity (peak.lua) makes them see-through, which shows the
-- page/wallpaper through X11 popups.
hl.window_rule({ match = { float = true }, opacity = "1.0 override 1.0 override 1.0 override" })

-- Screen sharing indicator — float, pin, bottom-center
hl.window_rule({
	match = { title = ".*is sharing (a window|your screen).*" },
	float = true,
})
hl.window_rule({
	match = { title = ".*is sharing (a window|your screen).*" },
	pin = true,
})
hl.window_rule({
	match = { title = ".*is sharing (a window|your screen).*" },
	move = { "(monitor_w*0.5-window_w*0.5)", "(monitor_h-window_h-12)" },
})

-- Picture-in-Picture — float, pin, aspect-locked, bottom-right
hl.window_rule({
	match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
	float = true,
	pin = true,
	keep_aspect_ratio = true,
})
hl.window_rule({
	match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
	move = { "(monitor_w*0.73)", "(monitor_h*0.72)" },
})
hl.window_rule({
	match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
	size = { "(monitor_w*0.25)", "(monitor_h*0.25)" },
})

-- Telegram media viewer
hl.window_rule({ match = { title = "^(Media viewer)$" }, float = true })

-- Idle inhibit while watching videos
hl.window_rule({ match = { class = "^(mpv|.+exe|celluloid)$" }, idle_inhibit = "focus" })
hl.window_rule({ match = { class = "^(zen)$", title = "^(.*YouTube.*)$" }, idle_inhibit = "focus" })
hl.window_rule({ match = { class = "^(zen)$" }, idle_inhibit = "fullscreen" })

-- Zen Beta in workspace 1
hl.window_rule({ match = { class = "^(zen-beta|zen)$" }, workspace = "1 silent" })
hl.window_rule({ match = { class = "^(zen-beta|zen)$" }, suppress_event = "activate" })

-- Obsidian in workspace 2
hl.window_rule({ match = { class = "^(obsidian)$" }, workspace = "2 silent" })
hl.window_rule({ match = { class = "^(obsidian)$" }, suppress_event = "activate" })

-- Start Spotify in workspace 3 and follow it there
hl.window_rule({ match = { title = "^(Spotify( Premium)?)$" }, workspace = "3" })

-- Fix XWayland apps
hl.window_rule({ match = { xwayland = true }, rounding = 0 })
hl.window_rule({
	match = { class = "^(.*jetbrains.*)$", title = "^(Confirm Exit|Open Project|win424|win201|splash)$" },
	center = true,
})
hl.window_rule({ match = { class = "^(.*jetbrains.*)$", title = "^(splash)$" }, size = "640 400" })

-- File choosers (GTK portal + Zen's in-process picker): real floating dialog,
-- centred inside the bar's reserved work area, no shadow halo.
hl.window_rule({
	match = { class = "^(xdg-desktop-portal-gtk)$" },
	float = true,
	center = true,
	no_shadow = true,
})
hl.window_rule({
	match = { class = "^(zen|zen-beta)$", title = "^(File Upload|Open File|Save File|Select File)$" },
	float = true,
	center = true,
	no_shadow = true,
})

-- Dim around dialogs
hl.window_rule({ match = { class = "^(gcr-prompter)$" }, dim_around = true })
hl.window_rule({ match = { class = "^(xdg-desktop-portal-gtk)$" }, dim_around = true })
hl.window_rule({ match = { class = "^(.*polkit.*)$" }, dim_around = true })
hl.window_rule({ match = { class = "^(zen|zen-beta)$", title = "^(File Upload)$" }, dim_around = true })

-- ── Layer Rules ───────────────────────────────────────────────
hl.layer_rule({
	match = { namespace = "^(quickshell:notifications:overlay|quickshell:sidebar|quickshell:popup)$" },
	no_anim = true,
})

-- Pomodoro bomb — float, pin, top-right corner, no chrome
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, float = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, pin = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, size = "180 100" })
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, move = { "(monitor_w-window_w-40)", "40" } })
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, no_shadow = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, border_size = 0 })
-- Pomodoro blast overlay — separate process/class, full screen, no chrome
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, float = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, no_shadow = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, border_size = 0 })
-- Pomodoro blast overlay — separate process/class, forced to full monitor, no chrome
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, float = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, size = "monitor_w monitor_h" })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, move = "0 0" })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, no_shadow = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, border_size = 0 })

-- keep pomodoro-bomb overlays crisp (no jelly / halo)
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, no_wobble = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb)$" }, no_glow = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, no_wobble = true })
hl.window_rule({ match = { class = "^(pomodoro-bomb-blast)$" }, no_glow = true })
