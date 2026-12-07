-- ~/.config/hypr/hyprland/execs.lua
hl.on("hyprland.start", function()
	local startup = {
		"ssh-add /home/alpha/.ssh/id_ed25519",
		"awww-daemon",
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
