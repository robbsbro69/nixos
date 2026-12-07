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
		"sleep 1 && QS_DROP_EXPENSIVE_FONTS=1 quickshell -p /home/alpha/.config/quickshell",
	}

	for _, cmd in ipairs(startup) do
		hl.exec_cmd(cmd)
	end
end)
