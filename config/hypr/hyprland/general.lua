-- ~/.config/hypr/hyprland/general.lua

hl.config({
	input = {
		kb_layout = "us",
		repeat_delay = 200,
		repeat_rate = 35,
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {
			natural_scroll = true,
			disable_while_typing = true,
			clickfinger_behavior = true,
			scroll_factor = 0.7,
			tap_to_click = true,
		},
	},
})

hl.config({
	general = {
		gaps_in = 1,
		gaps_out = 2,
		border_size = 1,
		["col.active_border"] = "rgba(ffffffaa)",
		["col.inactive_border"] = "rgba(ffffffaa)", -- was rgba(666666aa)
		resize_on_border = false,
		no_focus_fallback = true,
		allow_tearing = false,
		layout = "dwindle",
		snap = {
			enabled = true,
			window_gap = 0,
			monitor_gap = 0,
			respect_gaps = true,
		},
	},
})

hl.config({
	gestures = {
		workspace_swipe_distance = 700,
		workspace_swipe_cancel_ratio = 0.2,
		workspace_swipe_min_speed_to_force = 5,
		workspace_swipe_direction_lock = true,
		workspace_swipe_direction_lock_threshold = 10,
		workspace_swipe_create_new = true,
	},
})

hl.config({
	decoration = {
		rounding = 2,
		rounding_power = 2,
		active_opacity = 1.0,
		inactive_opacity = 1.0, -- was 0.93
		fullscreen_opacity = 1.0,
		dim_inactive = false, -- was true
		dim_strength = 0.1,
		shadow = {
			enabled = true,
			range = 20,
			render_power = 3,
			color = "rgba(000000aa)",
		},
		blur = {
			enabled = true,
			size = 2,
			passes = 2,
			new_optimizations = true,
			xray = true,
			special = true, -- blur the Super+` drop-down terminal backdrop
			vibrancy = 0.10,
			vibrancy_darkness = 0.2,
			contrast = 1.0,
			brightness = 0.85,
			variant = "drops",
			drops = {
				speed = 4,
			},
			glass = {
				refraction = 10.0, -- droplet displacement (max 20)
				roughness = 0.8, -- droplet relief / lighting
				size = 40.0, -- droplet pattern size
			},
		},
	},
})

hl.config({
	dwindle = {
		preserve_split = true,
	},
})

hl.config({
	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		mouse_move_enables_dpms = true,
		key_press_enables_dpms = true,
		animate_manual_resizes = false,
		animate_mouse_windowdragging = false,
		enable_swallow = false,
		swallow_regex = "(bash|kitty)",
		allow_session_lock_restore = true,
		session_lock_xray = true,
		initial_workspace_tracking = false,
		focus_on_activate = true,
	},
})

hl.config({
	binds = {
		scroll_event_delay = 0,
		hide_special_on_workspace_change = true,
	},
})

hl.config({
	cursor = {
		no_hardware_cursors = 2,
		zoom_factor = 1,
		zoom_rigid = false,
		zoom_disable_aa = true,
		hotspot_padding = 1,
	},
})

hl.config({
	decoration = {
		wobble = {
			enabled = true,
			-- tunables if you want to tweak the jelly:
			-- intensity, stiffness, damping, mass, mesh
		},
	},
})
