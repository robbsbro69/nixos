-- ~/.config/hypr/hyprland/peak.lua
-- "Peak" look: solid monochrome borders, neutral shadow, no gaps / blur / rounding / animations.
-- Loaded LAST from hyprland.lua so it overrides general.lua / animations.lua.
-- To turn it all off: comment out  require("hyprland/peak")  in hyprland.lua.

-- ── Borders, gaps ─────────────────────────────────────────────
hl.config({
	general = {
		gaps_in = 0,
		gaps_out = 0,
		border_size = 2,
		col = {
			active_border = "rgba(ffffffcc)",
			inactive_border = "rgba(666666aa)",
		},
	},
})

-- ── Shadow + dimming ──────────────────────────────────────────
hl.config({
	decoration = {
		rounding = 0,
		rounding_power = 2.5,
		active_opacity = 1.0,
		inactive_opacity = 0.92,
		fullscreen_opacity = 1.0,
		dim_inactive = true,
		dim_strength = 0.08, -- gentle; raise to 0.15 for stronger focus
		shadow = {
			enabled = true,
			range = 18,
			render_power = 3,
			color = "rgba(00000066)",
			color_inactive = "rgba(00000044)",
		},
	},
})
