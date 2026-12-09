-- ~/.config/hypr/hyprland/execs.lua
hl.on("hyprland.start", function()
	local startup = {
		-- Keep the systemd user manager's environment complete: without
		-- XDG_SESSION_TYPE, Chromium/Electron apps launched by user services
		-- (quickshell) cannot pick Wayland and exit silently.
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE",
		"ssh-add /home/alpha/.ssh/id_ed25519",
		"hyprpaper",
		"wal --theme catppuccin-mocha-pink -n -q",
		"/home/alpha/.config/scripts/nightlight.sh restore",
		"systemctl --user start hypridle || pidof hypridle >/dev/null || hypridle",
		"wl-paste --type text --watch cliphist -max-items 1000000 store",
		"wl-paste --type image --watch cliphist -max-items 1000000 store",
		"polkit-agent",  -- hyprpolkitagent (falls back to polkit-gnome)
		"kdeconnect-indicator",
		"systemctl --user start blueman-applet",  -- persistent BlueZ pairing agent
		"systemctl --user restart quickshell",   -- supervised (Restart=always)
	}

	for _, cmd in ipairs(startup) do
		hl.exec_cmd(cmd)
	end
end)
