-- ~/.config/hypr/hyprland/hyprimate.lua
-- Smoke window close animation; opening uses Hyprland's normal animation.
-- Loaded after peak so wobble is disabled last.

hl.config({ decoration = { wobble = { enabled = false } } })

local home = os.getenv("HOME") or "/home/alpha"
hl.plugin.load(home .. "/.local/share/hypr/hyprimate.so")

hl.config({
	plugin = {
		["hyprimate"] = {
			window = {
				enabled = true,
				style = "smoke",
				during_workspace_switch = false,
				open = { enabled = false },
				close = {
					enabled = true,
					options = { smoke = { duration = 500 } },
				},
				movement = { enabled = false },
				move = { effect_duration = 200 },
				resize = { effect_duration = 200 },
				options = {
					smoke = {
						strength = 0.85,
						turbulence = 0.65,
						trail = 0.65,
						density = 1,
						variation = 0.5,
					},
				},
			},
			workspace = { enabled = false },
		},
	},
})
