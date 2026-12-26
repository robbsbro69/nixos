//@ pragma UseQApplication
//@ pragma ShellId nixos-alpha-shell
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "."
import "./components"

ShellRoot {
	id: root
	property string configPath: Quickshell.env("HOME") + "/.config/quickshell"
	property string homePath: Quickshell.env("HOME")
	property string wallpaperPath: homePath + "/wallpapers"
	property string cachePath: homePath + "/.cache"
	property string statePath: configPath + "/state"

	// ── Theme — Catppuccin Mocha (dark) / Latte (light) ── qs-update:v1 ── qs-update:v2 ── qs-update:v3 ── qs-update:v4 ── qs-update:v5 ── qs-update:v6 ── qs-update:v7 ── qs-update:v8 ── qs-update:v10 ── qs-update:v11 ── qs-update:v12 ── qs-update:v13 ── qs-update:v14 ── qs-update:v15 ── qs-update:v16 ── qs-update:v32 ── qs-update:v28 ── qs-update:v29 ── qs-update:v30 ── qs-update:v31 ── qs-update:v27 ── qs-update:v17 ── qs-update:v18 ── qs-update:v19 ── qs-update:v20 ── qs-update:v9 ── qs-update:v21 ──
	// Toggle from the dashboard or `qs ipc call theme toggle`; persisted in state/theme-mode.
	property bool lightMode: false
	onLightModeChanged: UIState.lightMode = lightMode
	readonly property var themeList: [
		{ k: "mocha", t: "Catppuccin" },
		{ k: "rosepine", t: "Rosé Pine" },
		{ k: "nord", t: "Nord" },
		{ k: "dracula", t: "Dracula" },
		{ k: "gruvbox", t: "Gruvbox" },
		{ k: "tokyonight", t: "Tokyo Night" },
		{ k: "mono", t: "Monochrome" }
	]
	readonly property var palettes: ({
		mocha: {
			dark: { bg: "#1e1e2e", bar: "#181825", crust: "#11111b", surface: "#313244", fg: "#cdd6f4", red: "#f38ba8", green: "#a6e3a1", yellow: "#f9e2af", pink: "#f5c2e7", teal: "#94e2d5", dim: "#7f849c", blue: "#89b4fa", mauve: "#cba6f7", peach: "#fab387" },
			light: { bg: "#eff1f5", bar: "#e6e9ef", crust: "#dce0e8", surface: "#ccd0da", fg: "#4c4f69", red: "#d20f39", green: "#40a02b", yellow: "#df8e1d", pink: "#ea76cb", teal: "#179299", dim: "#6c6f85", blue: "#1e66f5", mauve: "#8839ef", peach: "#fe640b" }
		},
		rosepine: {
			dark: { bg: "#191724", bar: "#1f1d2e", crust: "#12101a", surface: "#26233a", fg: "#e0def4", red: "#eb6f92", green: "#9ccfd8", yellow: "#f6c177", pink: "#ebbcba", teal: "#31748f", dim: "#6e6a86", blue: "#9ccfd8", mauve: "#c4a7e7", peach: "#f6c177" },
			light: { bg: "#faf4ed", bar: "#fffaf3", crust: "#f2e9e1", surface: "#f2e9e1", fg: "#575279", red: "#b4637a", green: "#56949f", yellow: "#ea9d34", pink: "#d7827e", teal: "#286983", dim: "#797593", blue: "#56949f", mauve: "#907aa9", peach: "#ea9d34" }
		},
		nord: {
			dark: { bg: "#2e3440", bar: "#3b4252", crust: "#242933", surface: "#434c5e", fg: "#eceff4", red: "#bf616a", green: "#a3be8c", yellow: "#ebcb8b", pink: "#88c0d0", teal: "#8fbcbb", dim: "#4c566a", blue: "#81a1c1", mauve: "#b48ead", peach: "#d08770" },
			light: { bg: "#eceff4", bar: "#e5e9f0", crust: "#d8dee9", surface: "#d8dee9", fg: "#2e3440", red: "#bf616a", green: "#a3be8c", yellow: "#ebcb8b", pink: "#5e81ac", teal: "#8fbcbb", dim: "#4c566a", blue: "#81a1c1", mauve: "#b48ead", peach: "#d08770" }
		},
		dracula: {
			dark: { bg: "#282a36", bar: "#21222c", crust: "#191a21", surface: "#44475a", fg: "#f8f8f2", red: "#ff5555", green: "#50fa7b", yellow: "#f1fa8c", pink: "#ff79c6", teal: "#8be9fd", dim: "#6272a4", blue: "#8be9fd", mauve: "#bd93f9", peach: "#ffb86c" },
			light: { bg: "#fffbeb", bar: "#f5f1e1", crust: "#ece8d6", surface: "#dedccf", fg: "#1f1f1f", red: "#cb3a2a", green: "#14710a", yellow: "#846e15", pink: "#a3144d", teal: "#036a96", dim: "#6c664b", blue: "#036a96", mauve: "#644ac9", peach: "#a34d14" }
		},
		gruvbox: {
			dark: { bg: "#282828", bar: "#1d2021", crust: "#141617", surface: "#3c3836", fg: "#ebdbb2", red: "#fb4934", green: "#b8bb26", yellow: "#fabd2f", pink: "#fe8019", teal: "#8ec07c", dim: "#928374", blue: "#83a598", mauve: "#fabd2f", peach: "#fe8019" },
			light: { bg: "#fbf1c7", bar: "#f2e5bc", crust: "#ebdbb2", surface: "#d5c4a1", fg: "#3c3836", red: "#9d0006", green: "#79740e", yellow: "#b57614", pink: "#af3a03", teal: "#427b58", dim: "#7c6f64", blue: "#076678", mauve: "#b57614", peach: "#af3a03" }
		},
		tokyonight: {
			dark: { bg: "#1a1b26", bar: "#16161e", crust: "#101014", surface: "#292e42", fg: "#c0caf5", red: "#f7768e", green: "#9ece6a", yellow: "#e0af68", pink: "#7aa2f7", teal: "#73daca", dim: "#565f89", blue: "#7dcfff", mauve: "#bb9af7", peach: "#ff9e64" },
			light: { bg: "#e1e2e7", bar: "#d0d5e3", crust: "#c4c8da", surface: "#c4c8da", fg: "#3760bf", red: "#f52a65", green: "#587539", yellow: "#8c6c3e", pink: "#2e7de9", teal: "#118c74", dim: "#6172b0", blue: "#007197", mauve: "#9854f1", peach: "#b15c00" }
		},
		mono: {
			dark: { bg: "#161616", bar: "#101010", crust: "#000000", surface: "#2a2a2a", fg: "#e0e0e0", red: "#ffffff", green: "#c4c4c4", yellow: "#d8d8d8", pink: "#f0f0f0", teal: "#b0b0b0", dim: "#7a7a7a", blue: "#cfcfcf", mauve: "#e6e6e6", peach: "#d0d0d0" },
			light: { bg: "#f5f5f5", bar: "#ebebeb", crust: "#dedede", surface: "#d4d4d4", fg: "#1f1f1f", red: "#000000", green: "#444444", yellow: "#383838", pink: "#111111", teal: "#4a4a4a", dim: "#6b6b6b", blue: "#2b2b2b", mauve: "#1a1a1a", peach: "#333333" }
		}
	})
	property string themeName: "mocha"         // see themeList; saved in state/theme-name
	readonly property var pal: (palettes[themeName] || palettes.mocha)[lightMode ? "light" : "dark"]
	Binding { target: UIState; property: "pal"; value: root.pal }
	Binding { target: UIState; property: "accents"; value: root.accents }
	// primary (a) / secondary (b) accent per theme, as palette keys so each theme
	// resolves against its own palette (not the active one)
	readonly property var themeAccents: ({
		mocha:      ["pink",  "pink"],    // pink / pink
		rosepine:   ["mauve", "pink"],    // iris / rose
		nord:       ["pink",  "teal"],    // frost / frost-teal
		dracula:    ["mauve", "pink"],    // purple / pink
		gruvbox:    ["pink",  "mauve"],   // orange / yellow
		tokyonight: ["pink",  "pink"],    // blue / blue
		mono:       ["pink",  "mauve"]
	})
	function accentPair(k) {
		var p = (palettes[k] || palettes.mocha)[lightMode ? "light" : "dark"]
		var pair = themeAccents[k] || themeAccents.mocha
		return { a: p[pair[0]], b: p[pair[1]] }
	}
	readonly property var accents: accentPair(themeName)
	readonly property color walBackground: pal.bg
	readonly property color walForeground: pal.fg
	readonly property color walColor1:  pal.red      // critical/urgent
	readonly property color walColor2:  pal.green    // success/connected
	readonly property color walColor4:  pal.yellow   // warning
	readonly property color walColor5:  accents.a     // primary accent
	readonly property color walColor6:  pal.teal
	readonly property color walColor8:  pal.dim      // dim/overlay
	readonly property color walColor12: pal.blue
	readonly property color walColor13: accents.b    // secondary accent
	readonly property color walPeach:   pal.peach
	readonly property color barColor:   pal.bar
	// Inset cards / hover tints that read correctly on both dark and light panels
	// i3 style: popups open under the block that was clicked (Bar.qml sets i3PopCenter)
	property real i3PopCenter: -1
	// non-i3 styles: where the mouse last was over a bar notch; copied into i3PopCenter when a panel opens
	// i3PopCenter is the anchor along the bar: x on a horizontal bar, y on a side bar
	property real notchHoverX: -1
	property real notchHoverY: -1
	function _popSnap(open) {
		if (!open || barStyle === "i3") return
		if (barVertical) { if (notchHoverY >= 0) i3PopCenter = notchHoverY }
		else if (notchHoverX >= 0) i3PopCenter = notchHoverX
	}
	// current anchor for a panel opening now; hover is already up to date before the click,
	// so read it directly instead of racing _popSnap's visible-changed handler
	function popAnchor() {
		if (barStyle === "i3") return i3PopCenter
		return barVertical ? notchHoverY : notchHoverX
	}
	Connections {   // popalign4
		target: root
		function onBarMenuVisibleChanged() { root._popSnap(root.barMenuVisible) }
		function onBtVisibleChanged() { root._popSnap(root.btVisible) }
		function onCalendarVisibleChanged() { root._popSnap(root.calendarVisible) }
		function onClipboardVisibleChanged() { root._popSnap(root.clipboardVisible) }
		function onClockPanelVisibleChanged() { root._popSnap(root.clockPanelVisible) }
		function onDashboardVisibleChanged() { root._popSnap(root.dashboardVisible) }
		function onDiskPanelVisibleChanged() { root._popSnap(root.diskPanelVisible) }
		function onEqVisibleChanged() { root._popSnap(root.eqVisible) }
		function onHeadphonePanelVisibleChanged() { root._popSnap(root.headphonePanelVisible) }
		function onJarvisTimelineVisibleChanged() { root._popSnap(root.jarvisTimelineVisible) }
		function onJarvisVisibleChanged() { root._popSnap(root.jarvisVisible) }
		function onMemPanelVisibleChanged() { root._popSnap(root.memPanelVisible) }
		function onNetPanelVisibleChanged() { root._popSnap(root.netPanelVisible) }
		function onNotesVisibleChanged() { root._popSnap(root.notesVisible) }
		function onNotifCenterVisibleChanged() { root._popSnap(root.notifCenterVisible) }
		function onPomoVisibleChanged() { root._popSnap(root.pomoVisible) }
		function onRecordMenuVisibleChanged() { root._popSnap(root.recordMenuVisible) }
		function onScreenTimeVisibleChanged() { root._popSnap(root.screenTimeVisible) }
		function onWifiVisibleChanged() { root._popSnap(root.wifiVisible) }
	}
	function popRightAt(c, w, scr) {
		if (barVertical) return barInsetRight + 8
		if (c < 0) return 6
		var sw = scr ? scr.width : 1920
		return Math.max(6, Math.min(sw - w - 6, sw - c - w / 2))
	}
	function popRight(w, scr) {
		if (barVertical) return barInsetRight + 8
		if (i3PopCenter < 0) return 6
		var sw = scr ? scr.width : 1920
		return Math.max(6, Math.min(sw - w - 6, sw - i3PopCenter - w / 2))
	}
	// side-bar panels: vertical offset around the clicked notch, clamped on screen
	function popTop(h, scr) {
		var sh = scr ? scr.height : 1080
		var gap = 8 + barInsetTop
		if (!barVertical || i3PopCenter < 0) return gap
		return Math.max(gap, Math.min(sh - h - gap - barInsetBottom, i3PopCenter - h / 2))
	}
	// like popTop, but for an explicit anchor (e.g. the music notch)
	function popTopAt(c, h, scr) {
		var sh = scr ? scr.height : 1080
		var gap = 8 + barInsetTop
		if (!barVertical || c < 0) return gap
		return Math.round(Math.max(gap, Math.min(sh - h - gap - barInsetBottom, c - h / 2)))
	}
	// left/right margin for a panel that opens beside a side bar
	function sideOpenX() { return (barPosition === "left" ? barInsetLeft : barInsetRight) + 8 }
	function sideClosedX(w) { return -(w + 20) }
	function card(a)  { return lightMode ? Qt.rgba(walForeground.r, walForeground.g, walForeground.b, a * 0.13) : Qt.rgba(0, 0, 0, a) }
	function hover(a) { return lightMode ? Qt.rgba(walForeground.r, walForeground.g, walForeground.b, Math.min(0.16, a * 0.3)) : Qt.rgba(1, 1, 1, a) }
	function setTheme(k) {
		if (!palettes[k]) return
		themeName = k
		saveState("theme-name", k)
	}
	function nextTheme() {
		var i = 0
		for (var j = 0; j < themeList.length; j++) if (themeList[j].k === themeName) i = j
		setTheme(themeList[(i + 1) % themeList.length].k)
	}

	// ── Bar: position + visibility ── qs-update:v13 (state/bar) ──
	property string barPosition: "bottom"      // top | bottom | left | right
	property string barStyle: "default"        // default | i3 | minimal
	property string barMode: "shown"           // shown | auto (hide until the edge is touched) | hidden
	property bool barPeek: false
	property bool barMenuVisible: false
	readonly property bool barVertical: barPosition === "left" || barPosition === "right"
	readonly property int barThicknessBase: barStyle === "xp" ? 31 : barStyle === "i3" ? 22 : barStyle === "minimal" ? 24 : 28
	property bool barFloating: false          // floating: rounded bar with space around it
	property bool barSeparate: true           // default style: separate pills (true) or one single bar (false)
	readonly property int barThickness: barThicknessBase + (barFloating ? 8 : 0)
	// background per style (default keeps barColor)
	readonly property color barBgBase: barStyle === "islands" || barStyle === "floating" ? "transparent" : barStyle === "i3" ? "#000000" : barStyle === "xp" ? "transparent" : barStyle === "minimal" ? pal.bg : barColor
	readonly property bool anyPanelOpen: dashboardVisible || musicVisible || launcherVisible || wifiVisible || btVisible
		|| calendarVisible || notifCenterVisible || clipboardVisible || clockPanelVisible
		|| recordMenuVisible || pomoVisible || eqVisible || screenTimeVisible
		|| jarvisVisible || jarvisTimelineVisible || barMenuVisible || diskPanelVisible || memPanelVisible || netPanelVisible
		|| headphonePanelVisible
	// pomo-zen: a running focus session hides the bar (edge-peek still works)
	property bool pomoZenEnabled: true
	readonly property bool pomoZen: pomoZenEnabled && pomoRunning && pomoPhase === "focus"
	// focus-mode options (Pomodoro panel toggles, state/pomozen-opts: "<dnd> <hidebar>")
	property bool pomoZenDnd: true
	property bool pomoZenHideBar: true
	function pomoZenSet(which, on) {
		if (which === "dnd") {
			pomoZenDnd = on
			if (_zenActive) dndEnabled = on ? true : _zenPrevDnd
		} else pomoZenHideBar = on
		saveState("pomozen-opts", (pomoZenDnd ? "1" : "0") + " " + (pomoZenHideBar ? "1" : "0"))
	}
	FileView {
		path: root.statePath + "/pomozen-opts"
		onLoaded: {
			var p = text().trim().split(" ")
			if (p.length >= 2) { root.pomoZenDnd = p[0] === "1"; root.pomoZenHideBar = p[1] === "1" }
		}
	}
	property int pomoZenWs: 0                    // the focus workspace
	property int _zenPrevWs: 0
	property bool _zenPrevDnd: false
	property bool _zenActive: false
	// focus-cam: phone camera timelapse while a focus session runs (scripts/focuscam.sh)
	readonly property string focusCamScript: homePath + "/nixos-private/scripts/focuscam.sh"   // private; camera UI hidden when missing
	property bool focusCamAvailable: false        // true only when the private focuscam.sh exists
	Process {
		command: ["test", "-x", root.focusCamScript]
		running: true
		onExited: (code, status) => root.focusCamAvailable = code === 0
	}
	property string focusCamFacing: "front"      // front | back | off   (state/focuscam-facing)
	property bool focusCamPreview: false          // small live window in the corner (state/focuscam-preview)
	property bool focusCamScreen: false           // timelapse of the screen + camera window (state/focuscam-screen)
	readonly property bool focusCamOn: focusCamAvailable && focusCamFacing !== "off"
	// focus audio (state/focuscam-mic, focuscam-sound): either on → next session is recorded live with sound
	property bool focusCamMic: false
	property bool focusCamSound: false
	// which mic / which output (state/focuscam-mic-dev, focuscam-sound-dev; "" = system default)
	property string focusCamMicDev: ""
	property string focusCamSoundDev: ""
	property var focusCamMics: []          // [{ n: pulse name, d: description }]
	property var focusCamOuts: []
	property string focusCamDefMic: ""
	property string focusCamDefOut: ""
	function focusCamListDevices() { if (!fcDevProc.running) fcDevProc.running = true }
	function focusCamCycleDev(which) {
		var list = which === "mic" ? focusCamMics : focusCamOuts
		var cur = which === "mic" ? focusCamMicDev : focusCamSoundDev
		var names = [""].concat(list.map(function(x) { return x.n }))
		var nxt = names[(names.indexOf(cur) + 1) % names.length]
		if (which === "mic") focusCamMicDev = nxt; else focusCamSoundDev = nxt
		saveState("focuscam-" + which + "-dev", nxt === "" ? "default" : nxt)
	}
	function focusCamDevLabel(which) {
		var list = which === "mic" ? focusCamMics : focusCamOuts
		var cur = which === "mic" ? focusCamMicDev : focusCamSoundDev
		var find = function(n) { for (var i = 0; i < list.length; i++) if (list[i].n === n) return list[i].d; return n }
		if (cur === "") {
			var def = which === "mic" ? focusCamDefMic : focusCamDefOut
			return "Default" + (def !== "" ? " · " + find(def) : "")
		}
		return find(cur)
	}
	Process {
		id: fcDevProc
		command: ["sh", "-c", "command -v pactl >/dev/null || { echo '{}'; exit; }; printf '{\"src\":'; pactl -f json list sources; printf ',\"snk\":'; pactl -f json list sinks; printf ',\"ds\":\"%s\",\"dk\":\"%s\"}' \"$(pactl get-default-source)\" \"$(pactl get-default-sink)\""]
		stdout: StdioCollector {
			onStreamFinished: {
				var j = {}
				try { j = JSON.parse(this.text) } catch (e) { return }
				var nice = function(x) { return { n: x.name, d: (x.description || x.name).replace(/ Analog Stereo| Digital Stereo \(HDMI\)/, "") } }
				root.focusCamMics = (j.src || []).filter(function(x) { return !/\.monitor$/.test(x.name) }).map(nice)
				root.focusCamOuts = (j.snk || []).map(nice)
				root.focusCamDefMic = j.ds || ""
				root.focusCamDefOut = j.dk || ""
			}
		}
	}
	Process {
		running: true
		command: ["sh", "-c", "for k in mic sound; do v=$(cat \"$1/focuscam-$k-dev\" 2>/dev/null); [ \"$v\" = default ] && v=; printf '%s\\n' \"$v\"; done", "_", root.homePath + "/.config/quickshell/state"]
		stdout: StdioCollector { onStreamFinished: { var p = this.text.split("\n"); root.focusCamMicDev = p[0] || ""; root.focusCamSoundDev = p[1] || ""; root.focusCamListDevices() } }
	}
	function focusCamSetAudio(which, on) {
		if (which === "mic") focusCamMic = on; else focusCamSound = on
		saveState("focuscam-" + which, on ? "on" : "off")
	}
	Process {
		running: true
		command: ["sh", "-c", "for k in mic sound; do printf '%s ' \"$(cat \"$1/focuscam-$k\" 2>/dev/null || echo off)\"; done", "_", root.homePath + "/.config/quickshell/state"]
		stdout: StdioCollector { onStreamFinished: { var p = this.text.trim().split(/\s+/); root.focusCamMic = p[0] === "on"; root.focusCamSound = p[1] === "on" } }
	}
	function focusCamStart() {
		if (focusCamAvailable && (focusCamOn || focusCamScreen))
			Quickshell.execDetached([focusCamScript, "start", focusCamPreview ? "1" : "0", focusCamScreen ? "1" : "0"])
	}
	function focusCamTogglePreview() {
		focusCamPreview = !focusCamPreview
		saveState("focuscam-preview", focusCamPreview ? "on" : "off")
		Quickshell.execDetached([focusCamScript, "preview", focusCamPreview ? "on" : "off"])
	}
	function focusCamSetFacing(f) {
		focusCamFacing = f
		saveState("focuscam-facing", f)
		if (!pomoZen) return
		if (f === "off" && !focusCamScreen) Quickshell.execDetached([focusCamScript, "finish"])
		else Quickshell.execDetached(["bash", "-c", "sleep 0.3; \"$1\" start \"$2\" \"$3\"", "_", focusCamScript, focusCamPreview ? "1" : "0", focusCamScreen ? "1" : "0"])
	}
	function focusCamSetScreen(on) {
		focusCamScreen = on
		saveState("focuscam-screen", on ? "on" : "off")
		if (pomoZen) Quickshell.execDetached(["bash", "-c", "sleep 0.3; \"$1\" start \"$2\" \"$3\"", "_", focusCamScript,
			focusCamPreview ? "1" : "0", on ? "1" : "0"])
	}
	function pomoZenEnter() {
		if (_zenActive) return
		_zenActive = true
		focusCamStart()
		_zenPrevWs = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
		_zenPrevDnd = dndEnabled
		if (pomoZenDnd) dndEnabled = true
		closeSidePanels()
		if (pomoZenWs > 0 && _zenPrevWs !== pomoZenWs)
			Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + pomoZenWs + " })"])
	}
	function pomoZenExit() {
		if (!_zenActive) return
		_zenActive = false
		focusCamSettleTimer.restart()
		dndEnabled = _zenPrevDnd
		if (pomoZenWs > 0 && _zenPrevWs > 0 && _zenPrevWs !== pomoZenWs && Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === pomoZenWs)
			Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + _zenPrevWs + " })"])
	}
	Connections {
		target: root
		function onPomoZenChanged() { root.pomoZen ? root.pomoZenEnter() : root.pomoZenExit() }
	}
	readonly property bool barShown: (pomoZen && pomoZenHideBar) ? false : (barMode === "shown" || barPeek || (barMode === "auto" && anyPanelOpen))
	// space the bar takes on each edge — panels use these to open beside it
	readonly property int barInsetTop: barPosition === "top" && barMode !== "hidden" ? barThickness : 0
	readonly property int barInsetBottom: barPosition === "bottom" && barMode !== "hidden" ? barThickness : 0
	readonly property int barInsetLeft: barPosition === "left" && barMode !== "hidden" ? barThickness : 0
	readonly property int barInsetRight: barPosition === "right" && barMode !== "hidden" ? barThickness : 0
	readonly property int barGapV: barInsetTop + barInsetBottom + 8
	function setBarPosition(p) {
		if (["top", "bottom", "left", "right"].indexOf(p) < 0) return
		barPosition = p
		saveBar()
	}
	function cycleBarPosition() {
		var order = ["top", "right", "bottom", "left"]
		setBarPosition(order[(order.indexOf(barPosition) + 1) % order.length])
	}
	function setBarMode(m) {
		if (["shown", "auto", "hidden"].indexOf(m) < 0) return
		barMode = m
		barPeek = false
		saveBar()
	}
	function toggleBar() { setBarMode(barMode === "hidden" ? "shown" : "hidden") }
	function barPeekNow() { if (barMode !== "shown" || (pomoZen && pomoZenHideBar)) { barPeek = true; barHideTimer.stop() } }
	function barLeave() { if (barMode !== "shown" || (pomoZen && pomoZenHideBar)) barHideTimer.restart() }
	property string barOpacity: "opaque"       // opaque | transparent
	readonly property real barAlpha: barOpacity === "transparent" ? 0.55 : 1
	readonly property color barBg: Qt.rgba(barBgBase.r, barBgBase.g, barBgBase.b, barBgBase.a * barAlpha)
	function setBarOpacity(o) {
		if (["opaque", "transparent"].indexOf(o) < 0) return
		barOpacity = o
		saveBar()
	}
	function saveBar() { saveState("bar", barPosition + " " + barMode + " " + barStyle + " " + barOpacity + " " + (barFloating ? "float" : "attached") + " " + (barSeparate ? "separate" : "single")) }
	function setBarFloating(f) {
		barFloating = f
		saveBar()
	}
	function setBarSeparate(s) {
		barSeparate = s
		saveBar()
	}
	onBarStyleChanged: if (["default", "i3"].indexOf(barStyle) < 0) barStyle = "default"
	function setBarStyle(s) {
		if (["default", "i3"].indexOf(s) < 0) return
		barStyle = s
		saveBar()
	}
	function cycleBarStyle() {
		var order = ["default", "i3"]
		setBarStyle(order[(order.indexOf(barStyle) + 1) % order.length])
	}

	// ── Panel visibility ─────────────────────────────────────────────────
	property bool dashboardVisible: false
	property var _ui: UIState
	property bool musicVisible: false
	property bool launcherVisible: false
	property bool wifiVisible: false
	property bool btVisible: false
	property bool calendarVisible: false
	property bool dndEnabled: false
	onDndEnabledChanged: UIState.dndEnabled = dndEnabled
	property bool notifCenterVisible: false
	property bool clipboardVisible: false
	property bool clockPanelVisible: false
	property bool notesVisible: false
	property real musicAnchorX: -1          // screen x of the bar's music component (centre)
	property real musicAnchorY: -1          // screen y of the bar's music component (centre, side bars)
	property bool recordMenuVisible: false
	property bool nightLight: false
	property bool recording: false
	property real recStartedAt: 0
	property string recElapsedText: "00:00"
	readonly property string recordScript: homePath + "/.config/scripts/record.sh"
	property int nightTemp: 3000
	readonly property string nightScript: homePath + "/.config/scripts/nightlight.sh"

	// ── Pomodoro (state lives here so the bar notch keeps ticking) ──
	property bool pomoVisible: false
	property bool pomoRunning: false
	property string pomoPhase: "focus"          // focus | break | long
	property int pomoWorkMin: 30
	property int pomoLongEvery: 3          // long break after this many focus sessions
	property int pomoBreakMin: 5
	property int pomoLongMin: 15
	property int pomoSessions: 0
	property int pomoRemaining: 30 * 60
	property real pomoEndsAt: 0
	property bool pomoBlast: false
	property bool overviewVisible: false
	property bool diskPanelVisible: false
	property bool memPanelVisible: false
	property bool netPanelVisible: false
	property bool headphonePanelVisible: false
	property var netLive: ({})          // /run/netmon/live.json (netmon service): live + today per app / site
	readonly property string themeScript: homePath + "/.config/scripts/theme.sh"

	// ── v4: overview previews, equalizer, screen time ──
	property bool overviewPreviews: true
	property bool eqVisible: false
	property bool eqEnabled: false
	property var eqGains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	property string eqPreset: "Flat"
	readonly property string eqScript: homePath + "/.config/scripts/eq.sh"
	readonly property var eqPresets: ({
		"Flat":       [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"Bass":       [6, 5, 4, 2, 0, 0, 0, 0, 0, 0],
		"Treble":     [0, 0, 0, 0, 0, 1, 2, 4, 5, 6],
		"Vocal":      [-2, -1, 0, 2, 4, 4, 3, 1, 0, -1],
		"Rock":       [4, 3, 1, -1, -2, -1, 1, 3, 4, 4],
		"Electronic": [5, 4, 1, 0, -2, 1, 0, 1, 4, 5],
		"Loudness":   [5, 3, 0, 0, -1, 0, 0, 1, 3, 4]
	})
	property bool screenTimeVisible: false
	property var stData: ({})
	property bool stLoaded: false
	property real stLastTick: Date.now()
	readonly property bool stIdle: stIdleLoader.item ? stIdleLoader.item.isIdle : false
	property bool stLocked: false

	// ── v7: Jarvis (Pi) ──
	property bool jarvisVisible: false
	property bool jarvisTimelineVisible: false
	// Jarvis is private: everything Jarvis only shows/runs when its login file exists
	property bool jarvisEnabled: false
	Process {
		command: ["test", "-f", root.homePath + "/.config/jarvis/client.env"]
		running: true
		onExited: (code, status) => root.jarvisEnabled = code === 0
	}
	property var jarvisData: null
	property bool jarvisOnline: false
	property string jarvisError: ""
	property real jarvisSyncedAt: 0
	property bool jarvisBusy: false
	// tiny notch status block (/api/notch.json): downloads, releases, reminder, focus
	property var jarvisNotchData: null
	property bool jarvisNotchOnline: false
	property string jarvisNotchError: ""
	property real jarvisNotchSyncedAt: 0
	property bool jarvisStatus: true           // show the status block in the panel
	readonly property bool jarvisNotchActive: {
		if (root.pomoRunning) return true
		var d = root.jarvisNotchData
		if (!d) return false
		if ((d.downloads || []).length > 0) return true
		return !!(d.pomodoro && d.pomodoro.running)
	}
	property bool jarvisAlerts: false          // desktop notifications too (Telegram always gets them)
	property bool jarvisPrimed: false
	property string jarvisMsg: ""
	property var jarvisSeen: ({})
	property var jarvisPending: ({})
	// ── v10: notification feed (everything Jarvis sends to Telegram) ──
	property var jarvisFeed: []                // newest first, last 20
	property int jarvisFeedCursor: -1          // newest id seen
	property bool jarvisFeedOk: false          // Pi has /api/notifications
	property bool jarvisFeedCursorLoaded: false
	// ── v11: clearing the "From Jarvis" list (laptop only; Telegram keeps everything) ──
	property int jarvisFeedClearedTo: 0        // everything up to this id is cleared
	property var jarvisFeedHidden: ({})        // single cleared ids above that
	readonly property var jarvisFeedShown: jarvisFeed.filter(function(f) {
		return f.id > jarvisFeedClearedTo && !jarvisFeedHidden[f.id]
	})       // id → {at, text, critical} for today's upcoming reminders
	property var jarvisQueue: []
	readonly property string jarvisScript: homePath + "/.config/scripts/jarvis.sh"
	readonly property int jarvisBadge: {
		if (!jarvisData) return 0
		var n = 0, r = jarvisData.reminders || [], t = jarvisData.tasks || []
		for (var i = 0; i < r.length; i++) if (r[i].due && !r[i].acked) n++
		for (var j = 0; j < t.length; j++) if (t[j].overdue && !t[j].done) n++
		return n
	}
	readonly property bool jarvisCritical: {
		if (!jarvisData) return false
		var r = jarvisData.reminders || []
		for (var i = 0; i < r.length; i++) if (r[i].due && !r[i].acked && r[i].critical) return true
		return false
	}
	readonly property var iconAliases: ({
		"spotify": "spotify-client", "thunar": "org.xfce.thunar", "zen": "zen-browser",
		"zen-beta": "zen-browser", "org.telegram.desktop": "telegram",
		"brave-browser": "brave-browser", "obsidian": "obsidian", "kitty": "kitty"
	})
	signal pomoExploded()
	readonly property int pomoTotal: (pomoPhase === "focus" ? pomoWorkMin : (pomoPhase === "long" ? pomoLongMin : pomoBreakMin)) * 60
	readonly property real pomoProgress: pomoTotal > 0 ? 1 - pomoRemaining / pomoTotal : 0
	readonly property bool pomoActive: pomoRunning || pomoRemaining < pomoTotal
	readonly property color pomoColor: pomoPhase === "focus" ? walPeach : (pomoPhase === "long" ? walColor6 : walColor2)
	readonly property string pomoText: {
		var m = Math.floor(pomoRemaining / 60), sec = pomoRemaining % 60
		return (m < 10 ? "0" + m : m) + ":" + (sec < 10 ? "0" + sec : sec)
	}

	// ── Misc state ────────────────────────────────────────────────────────
	property bool ethConnected: false
	property var pfpFiles: []
	property string searchTerm: ""
	property string ethDevice: ""
	property var appList: []
	property var notifications: []
	property var notificationHistory: []
	property var appUsage: ({})

	// ── Launcher: slash commands / modes ─────────────────────────────────
	readonly property var launcherCommands: [
		{ cmd: "apps",    aliases: ["a"],        desc: "App launcher",              arg: "" },
		{ cmd: "wall",    aliases: ["wp"],       desc: "Wallpaper picker",          arg: "" },
		{ cmd: "nix",     aliases: ["n"],        desc: "Search & run a nix package", arg: "<package>" },
		{ cmd: "calc",    aliases: ["c", "="],   desc: "Calculate an expression",   arg: "<expr>" },
		{ cmd: "files",   aliases: ["f"],        desc: "Find and open a file",      arg: "<name>" },
		{ cmd: "windows", aliases: ["win"],      desc: "Switch to an open window",  arg: "<title>" },
		{ cmd: "web",     aliases: ["search"],   desc: "Search the web or open a URL", arg: "<query>" },
		{ cmd: "nepali",  aliases: ["ne"],       desc: "Romanized Nepali → Devanagari", arg: "<text>" },
		{ cmd: "help",    aliases: ["h"],        desc: "List all commands",         arg: "" }
	]
	property string launcherMode: "apps"        // apps|command|url|nix|calc|files|windows|web|nepali
	property string launcherQuery: ""
	property string launcherCommand: ""
	property var nixResults: []
	property var fileResults: []
	property var windowResults: []
	property string calcResult: ""
	property string calcExpr: ""
	property string webURL: ""
	property bool nixSearching: false
	property bool fileSearching: false
	property string nepaliResult: ""
	property string nepaliInput: ""
	property bool nepaliBusy: false

	signal launcherTextRequested(string text)

	readonly property string launcherModeIcon: {
		switch (launcherMode) {
			case "nix":     return "󰏖"
			case "calc":    return "󰃬"
			case "files":   return "󰈔"
			case "windows": return "󰖲"
			case "web":     return "󰖟"
			case "url":     return "󰖟"
			case "nepali":  return "󰗊"
			case "command": return "󰘳"
			default:        return "󰍉"
		}
	}
	readonly property string launcherPlaceholder: {
		switch (launcherMode) {
			case "nix":     return "Search nix packages (runs via comma)…"
			case "calc":    return "Expression, e.g. 2*(3+4) or sqrt(2)"
			case "files":   return "Search files under ~ …"
			case "windows": return "Switch to a window…"
			case "web":     return "Search the web or paste a URL…"
			case "url":     return "Press ↵ to open this URL"
			case "nepali":  return "Romanized Nepali → Devanagari (e.g. huncha)"
			case "command": return "Type a command — / to list all"
			default:        return "Search apps…   (type / for commands)"
		}
	}
	readonly property string launcherActionHint: {
		switch (launcherMode) {
			case "calc":    return "↵ copy"
			case "nepali":  return "↵ copy"
			case "files":   return "↵ open"
			case "windows": return "↵ focus"
			case "web":
			case "url":     return "↵ open"
			case "nix":     return "↵ run"
			case "command": return "↵ select"
			default:        return "↵ launch"
		}
	}
	readonly property string launcherEmptyText: {
		switch (launcherMode) {
			case "command": return "No matching command — type / to list everything"
			case "nix":     return nixSearching ? "Searching nix packages…" : "No matches — ↵ still runs it via comma"
			case "files":   return fileSearching ? "Searching files…" : "No files found"
			case "windows": return "No windows match"
			case "calc":    return calcExpr.length ? "Invalid expression" : "Type an expression, e.g. 2*(3+4)"
			case "nepali":  return nepaliBusy ? "Converting…" : (nepaliInput.length ? "Couldn't convert — showing the input" : "Type romanized Nepali, e.g. huncha")
			case "web":     return "Type a search query"
			default:        return "No apps found"
		}
	}

	readonly property var launcherResults: {
		if (launcherMode === "apps") {
			var apps = filteredApps
			var out = []
			for (var i = 0; i < apps.length; i++) {
				var a = apps[i]
				out.push({ kind: "app", name: a.name, sub: a.exec, icon: a.icon, exec: a.exec })
			}
			return out
		}
		if (launcherMode === "command") return launcherCommandResults
		if (launcherMode === "nix") return nixResults
		if (launcherMode === "files") return fileResults
		if (launcherMode === "windows") return filteredWindows
		if (launcherMode === "calc") {
			if (calcResult === "") return []
			return [{ kind: "calc", name: "= " + calcResult, sub: calcExpr, icon: "accessories-calculator", copy: calcResult }]
		}
		if (launcherMode === "nepali") {
			if (nepaliResult === "") return []
			return [{ kind: "nepali", name: nepaliResult, sub: nepaliInput, icon: "accessories-dictionary", copy: nepaliResult, font: "Noto Sans Devanagari" }]
		}
		if (launcherMode === "web" || launcherMode === "url") {
			if (webURL === "") return []
			var label = launcherMode === "url"
				? "Open " + launcherQuery
				: (launcherQuery.length ? "Search \"" + launcherQuery + "\"" : "Open URL")
			return [{ kind: "web", name: label, sub: webURL, icon: "applications-internet", url: webURL }]
		}
		return []
	}

	readonly property var launcherCommandResults: {
		var q = ("" + launcherQuery).toLowerCase()
		var out = []
		for (var i = 0; i < launcherCommands.length; i++) {
			var c = launcherCommands[i]
			var names = [c.cmd].concat(c.aliases)
			var hit = q === ""
			for (var j = 0; j < names.length; j++) {
				if (names[j].indexOf(q) === 0) { hit = true; break }
			}
			if (!hit) continue
			out.push({
				kind: "command",
				name: "/" + c.cmd,
				sub: c.desc + (c.arg ? "   " + c.arg : ""),
				icon: "application-x-executable",
				cmd: c.cmd,
				needArg: c.arg !== ""
			})
		}
		return out
	}

	readonly property var filteredWindows: {
		var q = ("" + launcherQuery).toLowerCase()
		var out = []
		for (var i = 0; i < windowResults.length; i++) {
			var w = windowResults[i]
			if (q !== "" && w.name.toLowerCase().indexOf(q) < 0 && w.sub.toLowerCase().indexOf(q) < 0) continue
			out.push(w)
		}
		return out
	}

	property var filteredApps: {
		var source = appList
		var usage = appUsage
		var q = ("" + searchTerm).toLowerCase()
		if (q !== "" && searchTerm.charAt(0) !== "/") {
			var result = []
			for (var i = 0; i < source.length; i++) {
				var entry = source[i]
				if (entry.name.toLowerCase().includes(q) || entry.exec.toLowerCase().includes(q))
					result.push(entry)
			}
			source = result
		}
		return source.slice().sort(function(a, b) {
			var countA = usage[a.name] || 0
			var countB = usage[b.name] || 0
			if (countB !== countA) return countB - countA
			return a.name.localeCompare(b.name)
		})
	}

	property int selectedIndex: 0
	property int activeTab: 0
	property string wallSearchTerm: ""
	property string wallCategory: "All"
	property var wallpaperCategories: ["All"]
	property var wallpaperList: []
	property var filteredWallpapers: {
		var result = []
		for (var i = 0; i < wallpaperList.length; i++) {
			var w = wallpaperList[i]
			if (wallCategory !== "All" && w.category !== wallCategory) continue
			if (wallSearchTerm !== "" && !w.name.toLowerCase().includes(wallSearchTerm)) continue
			result.push(w)
		}
		return result
	}
	property int wallSelectedIndex: 0
	property string currentWallpaper: ""
	property bool wallsLoaded: false
	property bool thumbsReady: false
	property bool walApplying: false
	property var wallpaperHashes: ({})

	// ── Wifi ─────────────────────────────────────────────────────────────
	property bool wifiEnabled: true
	property string wifiCurrentSSID: ""
	property int wifiSignal: 0
	property var wifiNetworks: []
	property bool wifiScanning: false
	property string wifiPasswordSSID: ""
	property bool wifiConnecting: false

	// ── Bluetooth ─────────────────────────────────────────────────────────
	property bool btEnabled: true
	property var btPairedDevices: []
	property var btAvailableDevices: []
	property bool btScanning: false
	property string btConnectingMAC: ""
	property var btErrors: ({})   // mac → short failure reason (cleared on success / reopen)

	// ── Gif / state ───────────────────────────────────────────────────────
	property int savedGifIndex: 0
	property var focusedScreen: Quickshell.screens[0]

	// ── Panel toggles ─────────────────────────────────────────────────────
	function toggleLauncher() { launcherVisible = !launcherVisible }
	function openLauncherTab(tab) {
		activeTab = tab
		if (tab === 1) loadWallpapers()
		if (!launcherVisible) launcherVisible = true
	}
	function toggleLauncherTab(tab) {
		if (launcherVisible && activeTab === tab) { launcherVisible = false; return }
		openLauncherTab(tab)
	}
	function setWallCategory(cat) {
		wallCategory = cat
		wallSelectedIndex = 0
	}
	function toggleDashboard() {
		dashboardVisible = !dashboardVisible
		if (dashboardVisible) { wifiVisible = false; btVisible = false }
	}
	function toggleMusic() { musicVisible = !musicVisible }
	function toggleWifi() {
		wifiVisible = !wifiVisible
		if (wifiVisible) { btVisible = false; dashboardVisible = false; refreshWifi() }
	}
	function toggleBluetooth() {
		btVisible = !btVisible
		if (btVisible) { wifiVisible = false; dashboardVisible = false; root.btErrors = ({}); refreshBluetooth() }
	}
	function closeAllPanels() {
		dashboardVisible = false; musicVisible = false; launcherVisible = false
		wifiVisible = false; btVisible = false; calendarVisible = false
		notifCenterVisible = false; clockPanelVisible = false; clipboardVisible = false
		recordMenuVisible = false; pomoVisible = false; overviewVisible = false
		eqVisible = false; screenTimeVisible = false; jarvisVisible = false; jarvisTimelineVisible = false; barMenuVisible = false; diskPanelVisible = false; memPanelVisible = false; netPanelVisible = false; headphonePanelVisible = false
	}
	function toggleCalendar() {
		calendarVisible = !calendarVisible
		if (calendarVisible) {
			dashboardVisible = false; musicVisible = false
			launcherVisible = false; wifiVisible = false; btVisible = false
		}
	}
	function toggleNotifCenter() { notifCenterVisible = !notifCenterVisible }
	function toggleDiskPanel() { diskPanelVisible = !diskPanelVisible }
	function toggleMemPanel()  { memPanelVisible = !memPanelVisible }
	function toggleNetPanel()  { netPanelVisible = !netPanelVisible }
	function toggleHeadphonePanel() { headphonePanelVisible = !headphonePanelVisible }
	function fmtRate(b) {   // bytes/s → "1.2M" / "340K" / "0"
		b = b || 0
		if (b >= 1048576) return (b / 1048576).toFixed(b >= 10485760 ? 0 : 1) + "M"
		if (b >= 1024) return Math.round(b / 1024) + "K"
		return b > 0 ? Math.round(b) + "B" : "0"
	}
	function fmtBytes(b) {  // bytes → "1.4 GB" / "230 MB"
		b = b || 0
		if (b >= 1073741824) return (b / 1073741824).toFixed(2) + " GB"
		if (b >= 1048576) return (b / 1048576).toFixed(b >= 104857600 ? 0 : 1) + " MB"
		if (b >= 1024) return Math.round(b / 1024) + " KB"
		return Math.round(b) + " B"
	}
	function toggleClockPanel()  { clockPanelVisible  = !clockPanelVisible  }
	function toggleClipboard()   { clipboardVisible   = !clipboardVisible   }

	// ── Notes / recorder / theme ──────────────────────────────────────
	function toggleNotes() {
		notesVisible = !notesVisible
		if (notesVisible) { clipboardVisible = false; recordMenuVisible = false }
	}
	function toggleRecordMenu() {
		recordMenuVisible = !recordMenuVisible
		if (recordMenuVisible) {
			wifiVisible = false; btVisible = false; dashboardVisible = false
			clipboardVisible = false
		}
	}
	function startRecording(mode, arg) {
		recordMenuVisible = false
		recLaunchTimer.mode = mode
		recLaunchTimer.arg = arg || ""
		recLaunchTimer.restart()
	}
	function stopRecording() {
		recordMenuVisible = false
		Quickshell.execDetached([recordScript, "stop"])
	}
	function toggleLightMode() {
		lightMode = !lightMode
		saveState("theme-mode", lightMode ? "light" : "dark")
		Quickshell.execDetached([themeScript, lightMode ? "light" : "dark"])
	}
	function toggleNightLight() {
		Quickshell.execDetached([nightScript, nightLight ? "off" : "on"])
		nightLight = !nightLight
		nightRecheck.restart()
	}
	function setNightTemp(step) {
		nightTemp = Math.max(1500, Math.min(6500, nightTemp + step * 250))
		nightTempApply.restart()
	}

	// ── App icons / names (desktop entries first, then the launcher's list) ──
	function iconFor(cls) {
		if (!cls) return ""
		var lc = ("" + cls).toLowerCase()
		var tryPath = function(name) {
			if (!name) return ""
			if (name.indexOf("/") === 0) return "file://" + name
			try { return Quickshell.iconPath(name, true) || "" } catch (e) { return "" }
		}
		try {
			var e = DesktopEntries.heuristicLookup(cls)
			if (e && e.icon) { var p = tryPath(e.icon); if (p) return p }
		} catch (err) {}
		var alias = tryPath(iconAliases[lc])
		if (alias) return alias
		for (var i = 0; i < appList.length; i++) {
			var a = appList[i]
			if (!a.icon) continue
			var ex = a.exec.toLowerCase().split(" ")[0].split("/").pop()
			if (ex === lc || a.icon.toLowerCase() === lc || a.name.toLowerCase() === lc) {
				var q = tryPath(a.icon)
				if (q) return q
			}
		}
		return tryPath(lc) || "image://icon/" + lc
	}
	function prettyName(cls) {
		if (!cls) return "Unknown"
		try {
			var e = DesktopEntries.heuristicLookup(cls)
			if (e && e.name) return e.name
		} catch (err) {}
		var lc = ("" + cls).toLowerCase()
		for (var i = 0; i < appList.length; i++) {
			var a = appList[i]
			var ex = a.exec.toLowerCase().split(" ")[0].split("/").pop()
			if (ex === lc || (a.icon && a.icon.toLowerCase() === lc)) return a.name
		}
		return cls.charAt(0).toUpperCase() + cls.slice(1)
	}
	function toggleOverviewPreviews() {
		overviewPreviews = !overviewPreviews
		saveState("overview-previews", overviewPreviews ? "on" : "off")
	}

	// ── Equalizer ──
	function eqArgs() { return eqGains.map(function(g) { return "" + g }) }
	// only one popup at a time: opening any panel closes the others
	readonly property var popupFlags: ["dashboardVisible", "musicVisible", "launcherVisible", "wifiVisible", "btVisible", "calendarVisible", "notifCenterVisible", "clipboardVisible", "clockPanelVisible", "recordMenuVisible", "pomoVisible", "eqVisible", "screenTimeVisible", "jarvisVisible", "jarvisTimelineVisible", "barMenuVisible", "notesVisible", "overviewVisible", "diskPanelVisible", "memPanelVisible", "netPanelVisible", "headphonePanelVisible"]
	function _onlyOne(flag) {
		if (!root[flag]) return
		for (var i = 0; i < popupFlags.length; i++)
			if (popupFlags[i] !== flag && root[popupFlags[i]]) root[popupFlags[i]] = false
	}
	Connections {
		target: root
		function onDashboardVisibleChanged() { root._onlyOne("dashboardVisible") }
		function onMusicVisibleChanged() { root._onlyOne("musicVisible") }
		function onLauncherVisibleChanged() { root._onlyOne("launcherVisible") }
		function onWifiVisibleChanged() { root._onlyOne("wifiVisible") }
		function onBtVisibleChanged() { root._onlyOne("btVisible") }
		function onCalendarVisibleChanged() { root._onlyOne("calendarVisible") }
		function onNotifCenterVisibleChanged() { root._onlyOne("notifCenterVisible") }
		function onClipboardVisibleChanged() { root._onlyOne("clipboardVisible") }
		function onClockPanelVisibleChanged() { root._onlyOne("clockPanelVisible") }
		function onRecordMenuVisibleChanged() { root._onlyOne("recordMenuVisible") }
		function onPomoVisibleChanged() { root._onlyOne("pomoVisible") }
		function onEqVisibleChanged() { root._onlyOne("eqVisible") }
		function onScreenTimeVisibleChanged() { root._onlyOne("screenTimeVisible") }
		function onJarvisVisibleChanged() { root._onlyOne("jarvisVisible") }
		function onJarvisTimelineVisibleChanged() { root._onlyOne("jarvisTimelineVisible") }
		function onBarMenuVisibleChanged() { root._onlyOne("barMenuVisible") }
		function onNotesVisibleChanged() { root._onlyOne("notesVisible") }
		function onOverviewVisibleChanged() { root._onlyOne("overviewVisible") }
		function onHeadphonePanelVisibleChanged() { root._onlyOne("headphonePanelVisible") }
	}
	Connections {
		target: root
		function onSearchTermChanged() {
			root.parseLauncherInput(root.searchTerm)
			root.selectedIndex = 0
		}
	}

	function closeSidePanels() {
		dashboardVisible = false; wifiVisible = false; btVisible = false; recordMenuVisible = false
		pomoVisible = false; clipboardVisible = false; notifCenterVisible = false
		eqVisible = false; screenTimeVisible = false; jarvisVisible = false; jarvisTimelineVisible = false; barMenuVisible = false; diskPanelVisible = false; memPanelVisible = false; netPanelVisible = false; headphonePanelVisible = false
	}
	function toggleEq() {
		var open = !eqVisible
		closeSidePanels()
		eqVisible = open
	}
	function setEqEnabled(on) {
		eqEnabled = on
		Quickshell.execDetached([eqScript, on ? "on" : "off"].concat(on ? eqArgs() : []))
		eqSave()
	}
	function setEqGain(i, g) {
		var a = eqGains.slice()
		a[i] = Math.max(-12, Math.min(12, g))
		eqGains = a
		eqPreset = "Custom"
		eqApply.restart()
	}
	function applyEqPreset(name) {
		var p = eqPresets[name]
		if (!p) return
		eqGains = p.slice()
		eqPreset = name
		eqApply.restart()
	}
	function eqSave() {
		saveState("eq", (eqEnabled ? "on" : "off") + " " + eqPreset + " " + eqGains.join(" "))
	}

	// ── Screen time ──
	function toggleScreenTime() {
		var open = !screenTimeVisible
		closeSidePanels()
		screenTimeVisible = open
	}
	function stToday() { return Qt.formatDate(new Date(), "yyyy-MM-dd") }
	function stDay() {
		var key = stToday()
		if (!stData[key]) stData[key] = { apps: {}, open: {}, hours: [] }
		var day = stData[key]
		if (!day.apps) day.apps = {}
		if (!day.open) day.open = {}
		if (!day.hours || day.hours.length < 24) {
			var h0 = []
			for (var i = 0; i < 24; i++) h0.push((day.hours && day.hours[i]) || 0)
			day.hours = h0
		}
		return day
	}
	// one poll from screentime-poll.sh → credit every app that was in use.
	//   apps  = active: focused, visible on any monitor, or playing media
	//   open  = has a window on any workspace (or playing media)
	//   hours = wall-clock time at the computer (not idle / locked)
	function stTick(text) {
		var now = Date.now()
		var dt = Math.min(15, (now - stLastTick) / 1000)
		stLastTick = now
		if (!stLoaded || dt <= 0) return
		var locked = false, focused = "", visibleWs = {}, clients = [], players = []
		var lines = ("" + text).split("\n")
		for (var i = 0; i < lines.length; i++) {
			var ln = lines[i]
			if (ln.length < 3) continue
			var tag = ln.charAt(0), rest = ln.substring(2).trim()
			var sp = rest.indexOf(" ")
			if (tag === "L") { locked = rest === "1"; root.stLocked = locked }
			else if (tag === "A") focused = rest
			else if (tag === "W") visibleWs[rest] = true
			else if (tag === "C" && sp > 0) clients.push({ ws: rest.substring(0, sp), cls: rest.substring(sp + 1) })
			else if (tag === "P" && sp > 0 && rest.substring(0, sp) === "Playing") players.push(rest.substring(sp + 1).toLowerCase())
		}
		// a video playing counts as being at the computer, even with no input
		var stVideoPlaying = players.some(function(pl) {
			return /firefox|zen|chrom|brave|vivaldi|librewolf|floorp|mpv|vlc|celluloid|totem|jellyfin|kodi|haruna|smplayer|freetube/.test(pl)
		})
		var away = locked || (stIdle && !stVideoPlaying)
		var active = {}, open = {}
		if (!away) {
			if (focused) active[focused] = true
			for (var c = 0; c < clients.length; c++) {
				open[clients[c].cls] = true
				if (visibleWs[clients[c].ws]) active[clients[c].cls] = true
			}
		}
		for (var p = 0; p < players.length; p++) {
			var base = players[p].split(".")[0]
			if (!base || base === "playerctld") continue
			var key = base
			for (var k = 0; k < clients.length; k++) {
				var lc = clients[k].cls.toLowerCase()
				if (lc && (lc === base || lc.indexOf(base) >= 0 || base.indexOf(lc) >= 0)) { key = clients[k].cls; break }
			}
			active[key] = true
			open[key] = true
		}
		var any = !away
		for (var a in open) { any = true; break }
		if (!any) return
		var day = stDay()
		for (var x in active) day.apps[x] = (day.apps[x] || 0) + dt
		for (var y in open) day.open[y] = (day.open[y] || 0) + dt
		if (!away) day.hours[new Date().getHours()] += dt
		stDataChanged()
	}
	function stLoad() {
		if (stLoaded) return
		try {
			var t = stFile.text()
			if (t && t.trim().length > 0) stData = JSON.parse(t)
		} catch (e) { console.warn("screentime: could not parse file", e) }
		stLoaded = true
	}
	function stSave() {
		if (!stLoaded) return
		var keys = Object.keys(stData).sort()
		stFile.setText(JSON.stringify(stData))
	}

	// ── Jarvis ──
	function toggleJarvis() {
		var open = !jarvisVisible
		closeSidePanels()
		jarvisVisible = open
	}
	function toggleJarvisTimeline() {
		var open = !jarvisTimelineVisible
		closeSidePanels()
		jarvisTimelineVisible = open
	}
	function jarvisRefresh() {
		if (jarvisProc.running) return
		jarvisBusy = true
		jarvisProc.running = true
	}
	function jarvisNotchRefresh() {
		if (!jarvisEnabled || !jarvisStatus || jarvisNotchProc.running) return
		jarvisNotchProc.running = true
	}
	function jarvisNotchIngest(text) {
		var j
		try { j = JSON.parse(text) } catch (e) { jarvisNotchOnline = false; jarvisNotchError = "bad answer"; return }
		if (j.offline) { jarvisNotchOnline = false; jarvisNotchError = j.error || "offline"; return }
		jarvisNotchOnline = true
		jarvisNotchError = ""
		jarvisNotchData = j
		jarvisNotchSyncedAt = Date.now()
	}
	function toggleJarvisStatus() {
		jarvisStatus = !jarvisStatus
		saveState("jarvis-status", jarvisStatus ? "on" : "off")
	}
	function jarvisIngest(text) {
		jarvisBusy = false
		var j
		try { j = JSON.parse(text) } catch (e) { jarvisOnline = false; jarvisError = "no answer from jarvis.sh"; return }
		if (j.offline) { jarvisOnline = false; jarvisError = j.error || "offline"; return }
		jarvisOnline = true
		jarvisError = ""
		jarvisData = j
		jarvisSyncedAt = Date.now()
		var seen = jarvisSeen, r = j.reminders || [], pend = {}, now = Date.now()
		for (var i = 0; i < r.length; i++) {
			var x = r[i]
			if (x.acked || seen[x.id]) continue
			if (!x.due) {
				var t = Date.parse(x.at)
				if (!isNaN(t)) pend[x.id] = { at: t, text: x.text, critical: !!x.critical }
				continue
			}
			// fired and waiting for /ack (critical): alert once
			seen[x.id] = true
			if (jarvisPrimed && jarvisAlerts) jarvisNotify(x.text, !!x.critical)
		}
		// keep reminders we were waiting for that just fired and dropped out of the list
		for (var k in jarvisPending)
			if (!pend[k] && !seen[k] && jarvisPending[k].at <= now && now - jarvisPending[k].at < 600000) pend[k] = jarvisPending[k]
		jarvisPending = pend
		jarvisSeen = seen
		jarvisPrimed = true
		jarvisAlertCheck()
	}
	function jarvisNotify(text, critical) {
		if (jarvisFeedOk) return            // the feed already covers reminders
		Quickshell.execDetached(["notify-send", "-a", "Jarvis", "-u", critical ? "critical" : "normal",
			critical ? "Critical reminder" : "Reminder", text])
	}
	// called every 20 s: alert reminders whose time has come (same moment Telegram gets them)
	function jarvisAlertCheck() {
		var now = Date.now(), p = jarvisPending, seen = jarvisSeen, changed = false
		for (var id in p) {
			if (p[id].at > now) continue
			if (!seen[id]) {
				seen[id] = true
				if (jarvisAlerts && now - p[id].at < 600000) jarvisNotify(p[id].text, p[id].critical)
			}
			delete p[id]
			changed = true
		}
		if (changed) { jarvisSeen = seen; jarvisPending = p; jarvisAfterAct.restart() }
	}
	function jarvisEsc(s) { return ("" + s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;") }
	function jarvisFeedPoll() {
		if (jarvisFeedProc.running || !jarvisFeedCursorLoaded) return
		jarvisFeedProc.command = [jarvisScript, "feed"].concat(jarvisFeedCursor >= 0 ? [String(jarvisFeedCursor)] : [])
		jarvisFeedProc.running = true
	}
	function jarvisFeedIngest(text) {
		var j
		try { j = JSON.parse(text) } catch (e) { return }
		if (j.unsupported) { jarvisFeedOk = false; return }
		if (j.offline) return
		jarvisFeedOk = true
		var items = (j.items || []).slice().sort(function(a, b) { return a.id - b.id })
		var first = jarvisFeedCursor < 0, now = Date.now(), cur = jarvisFeedCursor
		for (var i = 0; i < items.length; i++) {
			var it = items[i]
			if (it.id <= cur) continue
			cur = Math.max(cur, it.id)
			var age = now - Date.parse(it.at)
			// only alert fresh messages: no flood after the laptop was asleep or off
			if (!first && jarvisAlerts && !(age > 600000))
				Quickshell.execDetached(["notify-send", "-a", "Jarvis",
					"-u", it.level === "critical" ? "critical" : "normal",
					jarvisEsc(it.title || "Jarvis"), jarvisEsc(("" + (it.text || "")).substring(0, 400))])
		}
		if (first && typeof j.latest === "number") cur = Math.max(cur, j.latest)
		var merged = items.slice().reverse().concat(jarvisFeed)
		var seenIds = {}, out = []
		for (var k = 0; k < merged.length && out.length < 20; k++)
			if (!seenIds[merged[k].id]) { seenIds[merged[k].id] = true; out.push(merged[k]) }
		jarvisFeed = out
		if (cur !== jarvisFeedCursor) {
			jarvisFeedCursor = cur
			saveState("jarvis-feed-cursor", String(cur))
		}
		if (items.length > 0 && !first) jarvisAfterAct.restart()   // refresh today's view too
	}
	function jarvisClearSave() {
		var ids = Object.keys(jarvisFeedHidden).filter(function(k) { return parseInt(k) > jarvisFeedClearedTo })
		saveState("jarvis-feed-cleared", jarvisFeedClearedTo + " " + ids.join(","))
	}
	function jarvisClearFeedItem(id) {
		var h = jarvisFeedHidden
		h[id] = true
		jarvisFeedHidden = h
		jarvisClearSave()
	}
	function jarvisClearFeed() {
		var top = jarvisFeedClearedTo
		for (var i = 0; i < jarvisFeed.length; i++) top = Math.max(top, jarvisFeed[i].id)
		jarvisFeedClearedTo = top
		jarvisFeedHidden = ({})
		jarvisClearSave()
	}
	function jarvisSay(m) { jarvisMsg = m; jarvisMsgTimer.restart() }
	function jarvisRun(argv, label) {
		var q = jarvisQueue.slice()
		q.push({ argv: argv, label: label })
		jarvisQueue = q
		jarvisNext()
	}
	function jarvisNext() {
		if (jarvisActProc.running || jarvisQueue.length === 0) return
		var q = jarvisQueue.slice(), job = q.shift()
		jarvisQueue = q
		jarvisActProc.label = job.label
		jarvisActProc.command = [jarvisScript].concat(job.argv)
		jarvisActProc.running = true
	}
	function jarvisPatch(fn) {
		if (!jarvisData) return
		var d = JSON.parse(JSON.stringify(jarvisData))
		fn(d)
		jarvisData = d
	}
	function jarvisToggleTask(t) {
		var done = !t.done
		jarvisPatch(function(d) { (d.tasks || []).forEach(function(x) { if (x.id === t.id) { x.done = done; if (done) x.overdue = false } }) })
		jarvisRun([done ? "done" : "undo", t.id], (done ? "Done: " : "Reopened: ") + t.title)
	}
	function jarvisScheduleSet(b, done) {
		if (!b || b.id === undefined) return
		jarvisPatch(function(d) {
			(d.schedule || []).forEach(function(x) { if (String(x.id) === String(b.id)) x.done = done })
			if (b.kind === "task" && b.ref !== undefined)
				(d.tasks || []).forEach(function(x) {
					if (String(x.id) === String(b.ref)) { x.done = done; if (done) x.overdue = false }
				})
			if (b.kind === "todo" && b.ref !== undefined)
				(d.todos || []).forEach(function(x) {
					if (String(x.id) === String(b.ref)) x.done = done
				})
		})
		jarvisRun([done ? "scheddone" : "schedundo", String(b.id)], (done ? "Done: " : "Reopened: ") + b.title)
	}
	function jarvisAck(id) {
		jarvisPatch(function(d) { (d.reminders || []).forEach(function(x) { if (x.id === id) x.acked = true }) })
		jarvisRun(["ack", id], "Acknowledged")
	}
	function jarvisParseWhen(str) {
		var s = ("" + str).toLowerCase().trim(), now = new Date(), m
		m = s.match(/^in\s*(\d+)\s*(m|min|mins|minutes?|h|hr|hrs|hours?)$/)
		if (m) return new Date(now.getTime() + parseInt(m[1]) * (m[2].charAt(0) === "h" ? 3600000 : 60000))
		var shift = 0
		if (/^(tomorrow|tmr|tmrw)\b/.test(s)) { shift = 1; s = s.replace(/^(tomorrow|tmr|tmrw)\s*/, "") }
		if (s === "" && shift) s = "9:00"
		m = s.match(/^(?:at\s*)?(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm)?$/)
		if (!m) return null
		var h = parseInt(m[1]), mi = parseInt(m[2] || "0")
		if (m[3] === "pm" && h < 12) h += 12
		if (m[3] === "am" && h === 12) h = 0
		if (h > 23 || mi > 59) return null
		var d = new Date(now.getFullYear(), now.getMonth(), now.getDate() + shift, h, mi, 0)
		if (!shift && d.getTime() < now.getTime() - 60000) d.setDate(d.getDate() + 1)   // already past → tomorrow
		return d
	}
	function jarvisIso(d) {
		function p(n) { return (n < 10 ? "0" : "") + n }
		var off = -d.getTimezoneOffset(), sign = off >= 0 ? "+" : "-"
		off = Math.abs(off)
		return d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate()) + "T" + p(d.getHours()) + ":" + p(d.getMinutes())
			+ ":00" + sign + p(Math.floor(off / 60)) + ":" + p(off % 60)
	}
	function jarvisAdd(mode, text, when) {
		var dt = null, at = ""
		if (when !== "") {
			dt = jarvisParseWhen(when)
			if (!dt) { jarvisSay("error: can't read the time \"" + when + "\" — try 18:30, in 20m, tomorrow 9"); return false }
			at = jarvisIso(dt)
		}
		if (mode === "remind") {
			if (at === "") { jarvisSay("error: a reminder needs a time"); return false }
			jarvisRun(["remind", at, text], "Reminder set for " + Qt.formatDateTime(dt, "ddd HH:mm"))
		} else {
			jarvisRun(at !== "" ? ["task", text, at] : ["task", text], "Task added")
		}
		return true
	}
	function jarvisOpenDashboard() {
		Quickshell.execDetached(["bash", "-c", "u=$('" + jarvisScript + "' url); [ -n \"$u\" ] && xdg-open \"$u\""])
	}
	function setJarvisAlerts(on) {
		jarvisAlerts = on
		saveState("jarvis-alerts", on ? "on" : "off")
	}

	function toggleWorkspaceOverview() {
		overviewVisible = !overviewVisible
		if (overviewVisible) {
			launcherVisible = false; dashboardVisible = false; musicVisible = false
			recordMenuVisible = false; pomoVisible = false
			clipboardVisible = false; notifCenterVisible = false
		}
	}
	// bar scroll: next/previous existing workspace, no wrap-around, one step per gesture
	property real _wsScrollAt: 0
	function wsScroll(dir) {
		if (Date.now() - _wsScrollAt < 50) return
		_wsScrollAt = Date.now()
		var cur = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
		var ids = Hyprland.workspaces.values.map(function(w) { return w.id })
			.filter(function(i) { return i > 0 }).sort(function(a, b) { return a - b })
		var t = -1
		for (var i = 0; i < ids.length; i++) {
			if (dir > 0 && ids[i] > cur) { t = ids[i]; break }
			if (dir < 0 && ids[i] < cur) t = ids[i]
		}
		if (t > 0) Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + t + " })"])
	}
	function focusWorkspace(n) {
		overviewVisible = false
		Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + n + " })"])
	}
	function focusWindow(addr, ws) {
		if (!/^0x[0-9a-fA-F]+$/.test("" + addr) || !/^[A-Za-z0-9:_-]*$/.test("" + ws)) return   // secfix
		overviewVisible = false
		// Lua-config dispatchers; the selector form is tried both ways, plus the legacy dispatcher
		Quickshell.execDetached(["bash", "-c",
			"hyprctl dispatch 'hl.dsp.focus({ workspace = " + ws + " })' >/dev/null 2>&1; " +
			"hyprctl dispatch \"hl.dsp.focus({ window = 'address:" + addr + "' })\" >/dev/null 2>&1; " +
			"hyprctl dispatch focuswindow address:" + addr + " >/dev/null 2>&1; true"])
	}
	function togglePomodoro() {
		pomoVisible = !pomoVisible
		if (pomoVisible) {
			recordMenuVisible = false
			wifiVisible = false; btVisible = false; dashboardVisible = false
		}
	}
	function pomoStartPause() {
		if (pomoRunning) {
			pomoRemaining = Math.max(0, Math.ceil((pomoEndsAt - Date.now()) / 1000))
			pomoRunning = false
		} else {
			if (pomoRemaining <= 0) pomoRemaining = pomoTotal
			pomoEndsAt = Date.now() + pomoRemaining * 1000
			pomoRunning = true
		}
	}
	function pomoReset() {
		pomoRunning = false
		pomoRemaining = pomoTotal
		root.pomoPush("/api/pomodoro", { active: false, phase: pomoPhase, remaining: pomoRemaining, session: 0, sessions: pomoLongEvery })
	}
	function pomoPush(path, obj) {
		if (!root.jarvisEnabled) return
		Quickshell.execDetached(["bash", "-c",
			"set -a; . ~/.config/jarvis/client.env 2>/dev/null; set +a; curl -s -m 3 -X POST \"$JARVIS_URL" + path + "\" -H \"Authorization: Bearer $JARVIS_TOKEN\" -H \"Content-Type: application/json\" -d '" + JSON.stringify(obj) + "' >/dev/null 2>&1 || true"])
	}
	Timer {
		id: pomoPushTimer
		interval: 5000
		running: root.jarvisEnabled && root.pomoActive
		repeat: true
		triggeredOnStart: true
		onTriggered: {
			var rem = root.pomoRunning ? Math.max(0, Math.ceil((root.pomoEndsAt - Date.now()) / 1000)) : root.pomoRemaining
			root.pomoPush("/api/pomodoro", { active: root.pomoRunning, phase: root.pomoPhase, remaining: rem, session: (root.pomoSessions % root.pomoLongEvery) + 1, sessions: root.pomoLongEvery })
		}
	}
	function pomoSkip() { pomoAdvance(false) }
	function pomoAdvance(natural) {
		var finished = pomoPhase
		if (pomoPhase === "focus") {
			if (natural) pomoSessions++
			pomoPhase = (natural && pomoSessions % pomoLongEvery === 0) ? "long" : "break"
		} else {
			pomoPhase = "focus"
		}
		pomoRemaining = pomoTotal
		if (pomoRunning) pomoEndsAt = Date.now() + pomoRemaining * 1000
		if (!natural) return
		if (finished === "focus")
			root.pomoPush("/api/pomodoro/complete", { duration_sec: pomoWorkMin * 60, phase: "focus" })
		if (finished === "focus")
			Quickshell.execDetached(["notify-send", "-a", "Pomodoro",
				pomoPhase === "long" ? "Long break" : "Break time",
				"Session " + pomoSessions + " done — fuse reset, go breathe."])
		else
			Quickshell.execDetached(["notify-send", "-a", "Pomodoro", "Back to work", "Break's over, the fuse is lit again."])
		Quickshell.execDetached(["python3", configPath + "/assets/boom.py"])
		pomoBlast = true
		pomoExploded()
	}
	function pomoAdjust(which, step) {
		if (which === "focus") pomoWorkMin = Math.max(1, Math.min(180, pomoWorkMin + step))
		else if (which === "long") pomoLongMin = Math.max(1, Math.min(120, pomoLongMin + step))
		else if (which === "every") pomoLongEvery = Math.max(2, Math.min(8, pomoLongEvery + step))
		else pomoBreakMin = Math.max(1, Math.min(60, pomoBreakMin + step))
		var cur = pomoPhase === "focus" ? "focus" : pomoPhase
		if (!pomoRunning && cur === which) pomoRemaining = pomoTotal
		saveState("pomodoro", pomoWorkMin + " " + pomoBreakMin + " " + pomoLongMin + " " + pomoLongEvery)
	}

	// ── Notification helpers ──────────────────────────────────────────────
	function addNotification(nid, app, title, body) {
		if (dndEnabled) return
		var dur = Math.max(5000, Math.min(30000, body.length * 80 + 3000))
		var current = notifications.slice()
		if (current.length >= 3) current.shift()
		current.push({ nid: nid, app: app, title: title, body: body, duration: dur })
		notifications = current
		var hist = notificationHistory.slice()
		hist.unshift({ nid: nid, app: app, title: title, body: body, time: new Date() })
		if (hist.length > 50) hist.pop()
		notificationHistory = hist
	}
	function clearNotifHistory() { notificationHistory = [] }
	function removeNotification(nid) {
		var current = notifications.slice()
		for (var i = 0; i < current.length; i++) {
			if (current[i].nid === nid) { current.splice(i, 1); notifications = current; return }
		}
	}

	// ── Bluetooth helpers ─────────────────────────────────────────────────
	function refreshBluetooth() {
		root.btPairedDevices = []; root.btAvailableDevices = []
		root.btScanning = false; root.btConnectingMAC = ""
		if (!btStatusProc.running) btStatusProc.running = true
	}
	function btSetPaired(list) {
		var errs = {}
		var seen = {}
		for (var i = 0; i < list.length; i++) {
			seen[list[i].mac] = true
			if (list[i].connected) delete errs[list[i].mac]   // drop stale errors
		}
		for (var k in root.btErrors) {
			if (seen[k]) errs[k] = root.btErrors[k]
		}
		root.btErrors = errs
		// only swap the model when something changed — avoids ListView rebuild churn on every poll
		var cur = root.btPairedDevices
		var same = cur.length === list.length
		if (same) {
			for (var j = 0; j < list.length; j++) {
				var a = cur[j], b = list[j]
				if (!a || a.mac !== b.mac || a.name !== b.name || a.connected !== b.connected
				    || a.battery !== b.battery || a.icon !== b.icon) { same = false; break }
			}
		}
		if (!same) root.btPairedDevices = list
	}
	function btShortError(raw) {
		var s = ("" + raw).replace(/\x1b\[[0-9;]*m/g, "")
		if (/create-socket/i.test(s)) return "Refused — switch device to BT"
		if (/Host is down|page.?timeout|br-connection-page-timeout|Connection reset/i.test(s))
			return "Unreachable — turn device on"
		if (/not available|No such device/i.test(s)) return "Not found — put device in pair mode"
		if (/Authentication|auth.?fail/i.test(s)) return "Auth failed — re-pair"
		if (/No default controller|adapter-not-powered|No Bluetooth/i.test(s))
			return "Adapter problem"
		if (/InProgress|already in progress/i.test(s)) return ""
		if (/Failed|Error/i.test(s)) return "Connect failed"
		return ""
	}
	function btActionOutput(raw) {
		var mac = btActionProc.actionMac
		if (!mac) return
		var clean = ("" + raw).replace(/\x1b\[[0-9;]*m/g, "")
		if (clean.trim().length === 0) return
		var lines = clean.split("\n")
		var err = ""
		for (var i = 0; i < lines.length; i++) {
			var l = lines[i]; if (l.length === 0) continue
			if (/Connection successful|Pairing successful|AlreadyConnected|Already connected|Connected: yes|Device has been removed|Successful disconnected/i.test(l))
				err = ""
			else if (/Failed|Host is down|Authentication|page.?timeout|not available|Error/i.test(l))
				err = root.btShortError(l) || "Failed"
		}
		var e = {}
		for (var k in root.btErrors) e[k] = root.btErrors[k]
		if (err !== "") e[mac] = err
		else delete e[mac]
		root.btErrors = e
	}
	function btSendAction(mac, body) {
		btActionProc.actionMac = mac
		btActionProc.command = ["bash", "-c", body]
		btActionProc.running = true
	}
	function connectBt(mac) {
		if (!/^[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}$/.test("" + mac)) return   // secfix
		root.btConnectingMAC = mac
		btSendAction(mac,
			"bluetoothctl scan off >/dev/null 2>&1; " +
			"if ! bluetoothctl info " + mac + " 2>/dev/null | grep -q 'Paired: yes'; then " +
			"bluetoothctl --timeout 30 pair " + mac + " 2>&1; " +
			"bluetoothctl --timeout 10 trust " + mac + " 2>&1; " +
			"fi; " +
			"bluetoothctl --timeout 30 connect " + mac + " 2>&1")
	}
	function disconnectBt(mac) {
		if (!/^[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}$/.test("" + mac)) return   // secfix
		btSendAction(mac, "echo -e 'disconnect " + mac + "\\nquit' | bluetoothctl 2>&1")
	}
	function pairBt(mac) {
		if (!/^[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}$/.test("" + mac)) return   // secfix
		root.btConnectingMAC = mac
		btSendAction(mac,
			"bluetoothctl scan off >/dev/null 2>&1; " +
			"bluetoothctl pairable on >/dev/null 2>&1; " +
			"bluetoothctl --timeout 30 pair " + mac + " 2>&1; " +
			"bluetoothctl --timeout 10 trust " + mac + " 2>&1; " +
			"bluetoothctl --timeout 30 connect " + mac + " 2>&1")
	}
	function repairBt(mac) {
		if (!/^[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}$/.test("" + mac)) return   // secfix
		root.btConnectingMAC = mac
		btSendAction(mac,
			"echo -e 'disconnect " + mac + "\\nremove " + mac + "\\nquit' | bluetoothctl 2>&1; " +
			"sleep 1; " +
			"bluetoothctl scan off >/dev/null 2>&1; " +
			"bluetoothctl pairable on >/dev/null 2>&1; " +
			"bluetoothctl --timeout 30 pair " + mac + " 2>&1; " +
			"bluetoothctl --timeout 10 trust " + mac + " 2>&1; " +
			"bluetoothctl --timeout 30 connect " + mac + " 2>&1")
	}
	function forgetBt(mac) {
		if (!/^[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}$/.test("" + mac)) return   // secfix
		btSendAction(mac, "echo -e 'remove " + mac + "\\nquit' | bluetoothctl 2>&1")
	}

	// ── Wifi helpers ──────────────────────────────────────────────────────
	function refreshWifi() {
		root.wifiNetworks = []; root.wifiScanning = true
		if (!wifiStatusProc.running)  wifiStatusProc.running  = true
		if (!wifiCurrentProc.running) wifiCurrentProc.running = true
		if (!wifiScanProc.running)    wifiScanProc.running    = true
	}

	// ── State persistence ─────────────────────────────────────────────────
	function saveState(key, value) {
		if (!/^[A-Za-z0-9._-]+$/.test("" + key)) return   // secfix
		saveStateProc.command = ["bash", "-c", 'mkdir -p "$1" && printf "%s\n" "$3" > "$1/$2"',
			"_", statePath, key, "" + value]
		saveStateProc.running = true
	}
	function loadState(key, callback) {
		loadStateProc.stateKey = key
		loadStateProc.callback = callback
		loadStateProc.command  = ["cat", statePath + "/" + key]
		loadStateProc.running  = true
	}

	// ── App launching ─────────────────────────────────────────────────────
	function launchApp(app) {
		var cmd = app.exec
		launchProc.command = ["bash", "-c", "nohup " + cmd + " >/dev/null 2>&1 & disown"]
		launchProc.running = true
		var usage = appUsage; var updated = {}
		for (var key in usage) updated[key] = usage[key]
		updated[app.name] = (updated[app.name] || 0) + 1
		appUsage = updated
		saveUsageProc.command = ["bash", "-c",
			"echo '" + JSON.stringify(updated) + "' > '" + root.configPath + "/app_usage.json'"]
		saveUsageProc.running = true
		root.launcherVisible = false
	}

	// ── Launcher: slash-command parsing & actions ───────────────────────
	function launcherLooksUrl(t) {
		return /^https?:\/\/\S+$/i.test(t) || /^www\.\S+$/i.test(t)
	}
	function resolveLauncherCommand(name) {
		var q = ("" + name).toLowerCase()
		for (var i = 0; i < launcherCommands.length; i++) {
			var c = launcherCommands[i]
			if (c.cmd === q) return c.cmd
			for (var j = 0; j < c.aliases.length; j++)
				if (c.aliases[j] === q) return c.cmd
		}
		return ""
	}
	function parseLauncherInput(text) {
		var t = "" + text
		launcherCommand = ""
		calcResult = ""
		webURL = ""
		if (t.charAt(0) !== "/") {
			launcherQuery = t
			if (launcherLooksUrl(t)) {
				launcherMode = "url"
				webURL = /^www\./i.test(t) ? "https://" + t : t
				return
			}
			launcherMode = "apps"
			return
		}
		var rest = t.substring(1)
		var sp = rest.indexOf(" ")
		if (sp < 0) {
			launcherMode = "command"
			launcherQuery = rest
			return
		}
		var head = rest.substring(0, sp)
		var tail = rest.substring(sp + 1)
		var canon = resolveLauncherCommand(head)
		if (canon === "") {
			launcherMode = "command"
			launcherQuery = head
			return
		}
		launcherCommand = canon
		launcherQuery = tail
		switch (canon) {
			case "nix":     launcherMode = "nix";     scheduleNixSearch(); break
			case "calc":    launcherMode = "calc";    scheduleCalc(); break
			case "files":   launcherMode = "files";   scheduleFileSearch(); break
			case "windows": launcherMode = "windows"; loadWindows(); break
			case "web":     launcherMode = "web";     buildWebURL(tail); break
			case "nepali":  launcherMode = "nepali";  scheduleNepali(); break
			default:        launcherMode = "command"; launcherQuery = head; break
		}
	}
	function scheduleCalc()       { calcDebounce.restart() }
	function scheduleNixSearch()  { nixDebounce.restart() }
	function scheduleFileSearch() { fileDebounce.restart() }
	function scheduleNepali()     { nepaliDebounce.restart() }

	function runCalc() {
		calcExpr = launcherQuery.trim()
		if (calcExpr === "") { calcResult = ""; return }
		calcProc.running = false
		calcProc.query = calcExpr
		calcProc.running = true
	}
	function runNixSearch() {
		var q = launcherQuery.trim()
		nixResults = []
		if (q === "") { nixSearching = false; return }
		nixSearching = true
		nixSearchProc.running = false
		nixSearchProc.acc = []
		nixSearchProc.query = q
		nixSearchProc.running = true
	}
	function runFileSearch() {
		var q = launcherQuery.trim()
		fileResults = []
		if (q === "") { fileSearching = false; return }
		fileSearching = true
		fdSearchProc.running = false
		fdSearchProc.acc = []
		fdSearchProc.query = q
		fdSearchProc.running = true
	}
	function runNepali() {
		var q = launcherQuery.trim()
		nepaliInput = q
		nepaliResult = ""
		if (q === "") { nepaliBusy = false; return }
		nepaliBusy = true
		nepaliProc.running = false
		nepaliProc.query = q
		nepaliProc.running = true
	}
	function loadWindows() {
		windowListProc.running = false
		windowListProc.running = true
	}
	function buildWebURL(q) {
		q = ("" + q).trim()
		launcherQuery = q
		if (q === "") { webURL = ""; return }
		if (/^https?:\/\//i.test(q)) { webURL = q; return }
		if (/^www\./i.test(q)) { webURL = "https://" + q; return }
		webEncodeProc.running = false
		webEncodeProc.query = q
		webEncodeProc.running = true
	}

	function runLauncherResult(item) {
		if (!item) return
		if (item.kind === "app") { launchApp(item); return }
		if (item.kind === "command") { runLauncherCommand(item.cmd, item.needArg); return }
		if (item.kind === "calc") { copyText(item.copy); launcherVisible = false; return }
		if (item.kind === "nepali") { copyText(item.copy); launcherVisible = false; return }
		if (item.kind === "file") { openPath(item.path); launcherVisible = false; return }
		if (item.kind === "window") { focusWindow(item.address, item.ws); launcherVisible = false; return }
		if (item.kind === "web") { openURL(item.url); launcherVisible = false; return }
		if (item.kind === "nix") { runComma(item.exec); launcherVisible = false; return }
	}
	function runLauncherCommand(cmd, needArg) {
		if (needArg) { launcherTextRequested("/" + cmd + " "); return }
		switch (cmd) {
			case "apps":    launcherTextRequested(""); activeTab = 0; break
			case "wall":    launcherTextRequested(""); activeTab = 1; loadWallpapers(); break
			case "help":    launcherTextRequested("/"); break
		}
	}
	function openURL(u) {
		if (!/^https?:\/\//i.test("" + u)) return
		Quickshell.execDetached(["xdg-open", u])
	}
	function openPath(p) {
		if (!p || ("" + p).charAt(0) !== "/") return
		Quickshell.execDetached(["xdg-open", p])
	}
	function copyText(t) {
		copyProc.command = ["bash", "-c", "printf %s \"$1\" | wl-copy", "_", "" + t]
		copyProc.running = true
	}
	function runComma(exe) {
		if (!/^[A-Za-z0-9._+-]+$/.test("" + exe)) return
		Quickshell.execDetached(["kitty", "-e", "comma", exe])
	}

	// ── Wallpaper application (hyprpaper + lock-screen copy, no wal) ─────────
	function applyWallpaper(wallpaper) {
		root.currentWallpaper = wallpaper.path
		root.launcherVisible = false
		root.walApplying = true
		applyWallProc.command = ["bash", "-c",   // secfix: path passed as $1
			'pkill "^.?mpvpaper" 2>/dev/null; ln -sf -- "$1" "$2/current" && hyprctl hyprpaper wallpaper ",$1,cover" >/dev/null',
			"_", wallpaper.path, root.wallpaperPath]
		applyWallProc.running = true
	}

	function loadWallpapers() {
		if (wallpaperListProc.running) return
		wallpaperListProc.acc = []; root.wallsLoaded = false; root.thumbsReady = false
		wallpaperListProc.running = true
	}

	// ── Component init ────────────────────────────────────────────────────
	Component.onCompleted: { // noxp fallback
		if (root.barStyle === "xp" || root.barStyle === "enjoy") root.barStyle = "default"
		initStateDir.running = true
		if (Hyprland.focusedMonitor) {
			for (var i = 0; i < Quickshell.screens.length; i++) {
				if (Quickshell.screens[i].name === Hyprland.focusedMonitor.name) {
					root.focusedScreen = Quickshell.screens[i]; break
				}
			}
		}
	}
	Connections {
		target: UIState
		function onNotificationAdded(nid, app, title, body) {
			var hist = root.notificationHistory.slice()
			hist.unshift({ nid: nid, app: app, title: title, body: body, time: new Date() })
			if (hist.length > 50) hist.pop()
			root.notificationHistory = hist
		}
	}

	// ── Processes ─────────────────────────────────────────────────────────
	Process {
		id: initStateDir
		command: ["mkdir", "-p", root.statePath]
		onExited: {
			appListProc.running  = true
			loadUsageProc.running = true
			currentWallProc.running = true
			thumbDirProc.running = true
			loadGifIndexProc.running = true
			loadThemeProc.running = true
			nightCheckProc.running = true
			loadPomoProc.running = true
			loadEqProc.running = true
			loadPrevProc.running = true


		}
	}
	Process {
		id: loadGifIndexProc
		command: ["bash", "-c", "cat '" + root.statePath + "/gif-index' 2>/dev/null || echo '0'"]
		stdout: SplitParser {
			onRead: data => {
				var idx = parseInt(data.trim())
				root.savedGifIndex = isNaN(idx) ? 0 : idx
			}
		}
	}
	Process { id: saveStateProc }
	Process {
		id: loadStateProc
		property string stateKey: ""
		property var callback: null
		stdout: SplitParser {
			onRead: data => { if (loadStateProc.callback) loadStateProc.callback(data.trim()) }
		}
	}
	Process { id: launchProc }
	Process { id: saveUsageProc }

	Process {
		id: applyWallProc
		onExited: {
			if (!walStepLock.running) walStepLock.running = true
		}
	}
	Process {
		id: walStepLock
		command: {
			var wp = root.currentWallpaper   // secfix: no shell
			return ["convert", wp + (wp.endsWith(".gif") || wp.endsWith(".webp") ? "[0]" : ""), "-resize", "1920x", "-quality", "85",
				root.wallpaperPath + "/.current-lock.jpg"]
		}
		onExited: root.walApplying = false
	}

	Process {
		id: currentWallProc
		command: ["bash", "-c", "readlink -f '" + root.wallpaperPath + "/current' 2>/dev/null || echo ''"]
		stdout: SplitParser { onRead: data => root.currentWallpaper = data.trim() }
	}
	Process {
		id: loadUsageProc
		command: ["bash", "-c", "cat '" + root.configPath + "/app_usage.json' 2>/dev/null || echo '{}'"]
		stdout: SplitParser {
			splitMarker: ""
			onRead: data => {
				try { root.appUsage = JSON.parse(data.trim()) } catch(e) { root.appUsage = {} }
			}
		}
	}

	Process {
		id: thumbDirProc
		command: ["mkdir", "-p", root.cachePath + "/wallpaper-thumbs"]
		onExited: root.loadWallpapers()
	}
	Process {
		id: wallpaperListProc
		property var acc: []
		command: ["bash", "-c",
			"find '" + root.wallpaperPath + "' -mindepth 1 -maxdepth 2 -type f " +
			"\\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.png' -o -iname '*.webp' \\) " +
			"! -name '.*' ! -path '*/.*' ! -path '*/videos/*' 2>/dev/null | sort"]
		stdout: SplitParser {
			onRead: data => {
				var path = data.trim()
				if (path.length === 0) return
				var parts = path.split("/"); var name = parts[parts.length - 1]
				var rel = path.substring(root.wallpaperPath.length + 1)
				var slash = rel.indexOf("/")
				var category = slash >= 0 ? rel.substring(0, slash) : "Uncategorized"
				wallpaperListProc.acc.push({ name: name, path: path, category: category })
			}
		}
		onExited: {
			root.wallpaperList = wallpaperListProc.acc
			var seen = {}; var cats = []; var hasRoot = false
			for (var i = 0; i < wallpaperListProc.acc.length; i++) {
				var c = wallpaperListProc.acc[i].category
				if (c === "Uncategorized") { hasRoot = true }
				else if (!seen[c]) { seen[c] = true; cats.push(c) }
			}
			cats.sort(function(a, b) { return a.localeCompare(b) })
			var allCats = ["All"].concat(cats)
			if (hasRoot) allCats.push("Uncategorized")
			root.wallpaperCategories = allCats
			if (allCats.indexOf(root.wallCategory) < 0) root.wallCategory = "All"
			root.wallsLoaded = true
			if (!thumbGenProc.running) thumbGenProc.running = true
		}
	}
	Process {
		id: thumbGenProc
		command: ["bash", "-c",
			"THUMB_DIR='" + root.cachePath + "/wallpaper-thumbs' && " +
			"WALL_DIR='" + root.wallpaperPath + "' && cd \"$THUMB_DIR\" && " +
			"find \"$WALL_DIR\" -mindepth 1 -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' " +
			"-o -iname '*.gif' -o -iname '*.png' -o -iname '*.webp' \\) " +
			"! -name '.*' ! -path '*/.*' ! -path '*/videos/*' 2>/dev/null | " +
			"while IFS= read -r f; do " +
			"  hash=$(echo -n \"$f\" | md5sum | cut -d' ' -f1); " +
			"  thumb=\"$THUMB_DIR/${hash}.jpg\"; " +
			"  if [ ! -f \"$thumb\" ] || [ \"$f\" -nt \"$thumb\" ]; then " +
			"    if command -v vipsthumbnail >/dev/null 2>&1; then " +
			"      case \"$f\" in " +
			"        *.gif|*.webp) convert \"${f}[0]\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
			"        *) vipsthumbnail \"$f\" -s 180x120 -o \"$thumb\" 2>/dev/null || convert \"$f\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
			"      esac; " +
			"    else " +
			"      case \"$f\" in " +
			"        *.gif|*.webp) convert \"${f}[0]\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
			"        *) convert \"$f\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
			"      esac; " +
			"    fi; " +
			"  fi; " +
			"done"
		]
		onExited: {
			root.thumbsReady = true
			if (!hashAllProc.running) hashAllProc.running = true
		}
	}
	Process {
		id: hashAllProc
		command: ["bash", "-c",
			"find '" + root.wallpaperPath + "' -mindepth 1 -maxdepth 2 -type f " +
			"\\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.png' -o -iname '*.webp' \\) " +
			"! -name '.*' ! -path '*/.*' ! -path '*/videos/*' 2>/dev/null | " +
			"while IFS= read -r f; do echo \"$f|$(echo -n \"$f\" | md5sum | cut -d' ' -f1)\"; done"]
		stdout: SplitParser {
			onRead: data => {
				var parts = data.trim().split("|")
				if (parts.length === 2 && parts[0] && parts[1]) {
					var updated = root.wallpaperHashes
					updated[parts[0]] = parts[1]
					root.wallpaperHashes = updated
					root.wallpaperHashesChanged()
				}
			}
		}
	}

	Process {
		id: appListProc
		command: ["bash", "-c",
			"IFS=: read -ra dirs <<< \"$XDG_DATA_DIRS\"; " +
			"dirs+=(\"$HOME/.local/share\"); " +
			"for dir in \"${dirs[@]}\"; do " +
			"  for f in \"$dir/applications\"/*.desktop; do " +
			"    [ -f \"$f\" ] || continue; " +
			"    grep -qi '^NoDisplay=true' \"$f\" && continue; " +
			"    grep -qi '^Hidden=true' \"$f\" && continue; " +
			"    name=$(grep -m1 '^Name=' \"$f\" | cut -d= -f2-); " +
			"    exec=$(grep -m1 '^Exec=' \"$f\" | cut -d= -f2- | sed 's/ %[fFuUdDnNickvm]//g'); " +
			"    icon=$(grep -m1 '^Icon=' \"$f\" | cut -d= -f2-); " +
			"    [ -z \"$name\" ] && continue; " +
			"    [ -z \"$exec\" ] && continue; " +
			"    printf '%s\\t%s\\t%s\\n' \"$name\" \"$exec\" \"$icon\"; " +
			"  done; " +
			"done | sort -f -t$'\\t' -k1,1 | awk -F'\\t' '!seen[$1]++'"]
		stdout: SplitParser {
			onRead: data => {
				var line = data.trim()
				if (line.length === 0) return
				var parts = line.split("\t")
				if (parts.length < 2) return
				var current = root.appList.slice()
				current.push({ name: parts[0], exec: parts[1], icon: parts.length > 2 ? parts[2] : "" })
				root.appList = current
			}
		}
	}

	// ── Launcher: search processes & debounce timers ───────────────────
	Timer { id: calcDebounce; interval: 130; onTriggered: root.runCalc() }
	Timer { id: nixDebounce;  interval: 250; onTriggered: root.runNixSearch() }
	Timer { id: fileDebounce; interval: 250; onTriggered: root.runFileSearch() }
	Timer { id: nepaliDebounce; interval: 350; onTriggered: root.runNepali() }

	Process {
		id: calcProc
		property string query: ""
		command: ["python3", root.homePath + "/.config/scripts/calc.py", calcProc.query]
		stdout: StdioCollector {
			onStreamFinished: {
				if (calcProc.query !== root.calcExpr || root.launcherMode !== "calc") return
				root.calcResult = this.text.trim()
				root.selectedIndex = 0
			}
		}
	}

	Process {
		id: nepaliProc
		property string query: ""
		command: ["bash", root.homePath + "/.config/scripts/nepali-roman.sh", nepaliProc.query]
		stdout: StdioCollector {
			onStreamFinished: {
				if (nepaliProc.query !== root.nepaliInput || root.launcherMode !== "nepali") return
				root.nepaliResult = this.text.trim()
				root.nepaliBusy = false
				root.selectedIndex = 0
			}
		}
	}

	Process {
		id: nixSearchProc
		property string query: ""
		property var acc: []
		command: ["nix-locate", "--minimal", "--type", "x", "--whole-name", "--", nixSearchProc.query]
		stdout: SplitParser {
			onRead: data => {
				var line = data.trim()
				if (line !== "" && nixSearchProc.acc.indexOf(line) < 0) nixSearchProc.acc.push(line)
			}
		}
		onExited: {
			if (nixSearchProc.query !== root.launcherQuery.trim() || root.launcherMode !== "nix") return
			var out = []
			for (var i = 0; i < nixSearchProc.acc.length && out.length < 40; i++) {
				var p = nixSearchProc.acc[i]
				out.push({ kind: "nix", name: p, sub: "run '" + nixSearchProc.query + "' via comma", icon: "application-x-executable", exec: nixSearchProc.query })
			}
			if (out.length === 0)
				out.push({ kind: "nix", name: nixSearchProc.query, sub: "not in the index — still try via comma", icon: "application-x-executable", exec: nixSearchProc.query })
			root.nixResults = out
			root.nixSearching = false
			root.selectedIndex = 0
		}
	}

	Process {
		id: fdSearchProc
		property string query: ""
		property var acc: []
		command: ["bash", "-c",
			"if command -v fd >/dev/null 2>&1; then " +
			"  exec fd --type f --hidden --max-depth 5 --max-results 60 " +
			"    --exclude .git --exclude node_modules --exclude .cache " +
			"    --exclude .local --exclude .nix-profile -- \"$1\" \"$2\"; " +
			"else " +
			"  find \"$2\" -maxdepth 5 -type f -iname \"*$1*\" " +
			"    -not -path '*/.git/*' -not -path '*/.cache/*' -not -path '*/node_modules/*' " +
			"    2>/dev/null | head -60; " +
			"fi",
			"_", fdSearchProc.query, root.homePath]
		stdout: SplitParser {
			onRead: data => {
				var p = data.trim()
				if (p !== "") fdSearchProc.acc.push(p)
			}
		}
		onExited: {
			if (fdSearchProc.query !== root.launcherQuery.trim() || root.launcherMode !== "files") return
			var out = []
			for (var i = 0; i < fdSearchProc.acc.length && i < 60; i++) {
				var p = fdSearchProc.acc[i]
				var base = p.split("/").pop()
				out.push({ kind: "file", name: base, sub: p, icon: "text-x-generic", path: p })
			}
			root.fileResults = out
			root.fileSearching = false
			root.selectedIndex = 0
		}
	}

	Process {
		id: windowListProc
		command: ["hyprctl", "clients", "-j"]
		stdout: StdioCollector {
			onStreamFinished: {
				if (root.launcherMode !== "windows") return
				try {
					var arr = JSON.parse(this.text)
					var out = []
					for (var i = 0; i < arr.length; i++) {
						var c = arr[i]
						if (!c || c.hidden || !c.workspace || c.workspace.id <= 0) continue
						var cls = c["class"] || c.initialClass || "app"
						out.push({
							kind: "window",
							name: c.title || c.initialTitle || cls,
							sub: cls + " · ws " + c.workspace.id,
							icon: cls,
							cls: cls,
							address: c.address,
							ws: "" + c.workspace.id
						})
					}
					out.sort(function(a, b) { return a.sub.localeCompare(b.sub) })
					root.windowResults = out
					root.selectedIndex = 0
				} catch (e) { root.windowResults = [] }
			}
		}
	}

	Process {
		id: webEncodeProc
		property string query: ""
		command: ["python3", "-c", "import sys,urllib.parse;print('https://duckduckgo.com/?q='+urllib.parse.quote(sys.argv[1]))", webEncodeProc.query]
		stdout: SplitParser {
			onRead: data => {
				var u = data.trim()
				if (u !== "" && webEncodeProc.query === root.launcherQuery && root.launcherMode === "web")
					root.webURL = u
			}
		}
	}
	Process { id: copyProc }

	// ── Theme / night light / recorder state ───────────────────────────
	Process {
		id: loadThemeNameProc
		running: true
		command: ["bash", "-c", "cat '" + root.statePath + "/theme-name' 2>/dev/null || echo mocha"]
		stdout: SplitParser {
			onRead: data => { var k = data.trim(); if (root.palettes[k]) root.themeName = k }
		}
	}
	Process {
		id: loadThemeProc
		command: ["bash", "-c", "cat '" + root.statePath + "/theme-mode' 2>/dev/null || echo dark"]
		stdout: SplitParser {
			onRead: data => {
				root.lightMode = data.trim() === "light"
				Quickshell.execDetached([root.themeScript, root.lightMode ? "light" : "dark"])
			}
		}
	}
	Process {
		id: nightCheckProc
		command: [root.nightScript, "status"]
		stdout: SplitParser {
			onRead: data => {
				var p = data.trim().split(" ")
				root.nightLight = p[0] === "on"
				var t = parseInt(p[1])
				if (!isNaN(t) && !nightTempApply.running) root.nightTemp = t
			}
		}
	}
	Timer { id: nightRecheck; interval: 1500; onTriggered: if (!nightCheckProc.running) nightCheckProc.running = true }
	Timer {
		id: nightTempApply
		interval: 400
		onTriggered: Quickshell.execDetached([root.nightScript, "set", "" + root.nightTemp])
	}
	Timer {
		interval: 5000; repeat: true; running: root.dashboardVisible
		onTriggered: if (!nightCheckProc.running) nightCheckProc.running = true
	}

	// ── Equalizer state ──────────────────────────────────────────────
	Timer {
		id: eqApply
		interval: 150
		onTriggered: {
			if (root.eqEnabled) Quickshell.execDetached([root.eqScript, "set"].concat(root.eqArgs()))
			root.eqSave()
		}
	}
	Process {
		id: loadEqProc
		command: ["bash", "-c", "cat '" + root.statePath + "/eq' 2>/dev/null || echo 'off Flat 0 0 0 0 0 0 0 0 0 0'"]
		stdout: SplitParser {
			onRead: data => {
				var p = data.trim().split(" ")
				if (p.length < 12) return
				var g = []
				for (var i = 2; i < 12; i++) g.push(parseFloat(p[i]) || 0)
				root.eqGains = g
				root.eqPreset = p[1]
				root.eqEnabled = p[0] === "on"
				if (root.eqEnabled) Quickshell.execDetached([root.eqScript, "on"].concat(root.eqArgs()))
			}
		}
	}
	Process {
		id: loadPrevProc
		command: ["bash", "-c", "cat '" + root.statePath + "/overview-previews' 2>/dev/null || echo on"]
		stdout: SplitParser { onRead: data => root.overviewPreviews = data.trim() !== "off" }
	}

	// ── Screen time tracking ─────────────────────────────────────────
	Process {
		id: stMkdir
		running: true
		command: ["mkdir", "-p", root.homePath + "/.local/share/quickshell"]
	}
	FileView {
		id: stFile
		path: root.homePath + "/.local/share/quickshell/screentime.json"
		onLoaded: root.stLoad()
		onLoadFailed: root.stLoaded = true
	}
	Process {
		id: stProc
		command: [root.homePath + "/.config/scripts/screentime-poll.sh"]
		stdout: StdioCollector { onStreamFinished: root.stTick(this.text) }
	}
	Timer {
		interval: 5000; running: true; repeat: true
		onTriggered: if (!stProc.running) stProc.running = true
	}
	Timer {
		interval: 60000; running: true; repeat: true
		onTriggered: root.stSave()
	}
	Loader { id: stIdleLoader; source: "components/StIdle.qml" }

	// ── Jarvis ──────────────────────────────────────────────────────
	Process {
		id: jarvisProc
		command: [root.jarvisScript, "today"]
		stdout: StdioCollector { onStreamFinished: root.jarvisIngest(this.text) }
		onExited: root.jarvisBusy = false
	}
	Process {
		id: jarvisNotchProc
		command: [root.jarvisScript, "notch"]
		stdout: StdioCollector { onStreamFinished: root.jarvisNotchIngest(this.text) }
	}
	Process {
		id: jarvisActProc
		property string label: ""
		stdout: StdioCollector {
			onStreamFinished: {
				var r = this.text.trim()
				root.jarvisSay(r === "ok" ? jarvisActProc.label : (r.indexOf("error") === 0 ? r : "error: " + (r || "no answer")))
			}
		}
		onExited: { root.jarvisNext(); jarvisAfterAct.restart() }
	}
	Timer {
		interval: 20000; running: true; repeat: true
		onTriggered: root.jarvisAlertCheck()
	}
	Process {
		id: jarvisFeedProc
		stdout: StdioCollector { onStreamFinished: root.jarvisFeedIngest(this.text) }
	}
	Process {
		id: loadJarvisCursorProc
		running: true
		command: ["bash", "-c", "cat '" + root.statePath + "/jarvis-feed-cursor' 2>/dev/null || echo -1"]
		stdout: SplitParser {
			onRead: data => {
				var n = parseInt(data.trim())
				root.jarvisFeedCursor = isNaN(n) ? -1 : n
				root.jarvisFeedCursorLoaded = true
				root.jarvisFeedPoll()
			}
		}
	}
	Timer {
		// feed poll: Telegram-like latency (~30 s)
		interval: 30000; running: true; repeat: true
		onTriggered: root.jarvisFeedPoll()
	}
	Process {
		id: loadJarvisClearedProc
		running: true
		command: ["bash", "-c", "cat '" + root.statePath + "/jarvis-feed-cleared' 2>/dev/null || echo 0"]
		stdout: SplitParser {
			onRead: data => {
				var p = data.trim().split(" ")
				root.jarvisFeedClearedTo = parseInt(p[0]) || 0
				var h = {}
				if (p[1]) p[1].split(",").forEach(function(x) { var n = parseInt(x); if (!isNaN(n)) h[n] = true })
				root.jarvisFeedHidden = h
			}
		}
	}
	Timer { id: jarvisAfterAct; interval: 500; onTriggered: root.jarvisRefresh() }
	Timer { id: jarvisMsgTimer; interval: 5000; onTriggered: root.jarvisMsg = "" }
	Timer {
		interval: root.jarvisVisible ? 20000 : 60000
		running: root.jarvisEnabled; repeat: true; triggeredOnStart: true
		onTriggered: root.jarvisRefresh()
	}
	Timer {
		// tight poll only while something is live; idle polls are cheap and quiet
		interval: root.jarvisNotchActive ? 3000 : 30000
		running: root.jarvisEnabled && root.jarvisStatus; repeat: true; triggeredOnStart: true
		onTriggered: root.jarvisNotchRefresh()
	}
	Process {
		id: loadJarvisAlertsProc
		running: true
		command: ["bash", "-c", "cat '" + root.statePath + "/jarvis-alerts' 2>/dev/null || echo off"]
		stdout: SplitParser { onRead: data => root.jarvisAlerts = data.trim() === "on" }
	}
	Process {
		id: loadJarvisStatusProc
		running: true
		command: ["bash", "-c", "cat '" + root.statePath + "/jarvis-status' 2>/dev/null || echo on"]
		stdout: SplitParser { onRead: data => root.jarvisStatus = data.trim() !== "off" }
	}

	// ── Bar state ─────────────────────────────────────────────────────
	Timer { id: barHideTimer; interval: 700; onTriggered: root.barPeek = false }
	Process {
		id: loadBarProc
		running: true
		command: ["bash", "-c", "cat '" + root.statePath + "/bar' 2>/dev/null || echo 'bottom shown'"]
		stdout: SplitParser {
			onRead: data => {
				var p = data.trim().split(" ")
				if (p.indexOf("float") >= 0) root.barFloating = true
				if (p.indexOf("single") >= 0) root.barSeparate = false
				if (p.indexOf("separate") >= 0) root.barSeparate = true
				if (["top", "bottom", "left", "right"].indexOf(p[0]) >= 0) root.barPosition = p[0]
				if (["default", "i3"].indexOf(p[2]) >= 0) root.barStyle = p[2]
				if (["opaque", "transparent"].indexOf(p[3]) >= 0) root.barOpacity = p[3]
				if (["shown", "auto", "hidden"].indexOf(p[1]) >= 0) root.barMode = p[1]
			}
		}
	}

	// ── Pomodoro clock ────────────────────────────────────────────────
	Timer {
		interval: 250
		repeat: true
		running: root.pomoRunning
		onTriggered: {
			var r = Math.ceil((root.pomoEndsAt - Date.now()) / 1000)
			if (r <= 0) { root.pomoRemaining = 0; root.pomoAdvance(true) }
			else root.pomoRemaining = r
		}
	}

	// ── pomodoro survives reloads (state/pomodoro-run) ──────────────────
	property bool pomoRestored: false
	function pomoDayKey() { var d = new Date(); return d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate() }
	function pomoPersist() {
		if (!pomoRestored) return
		saveState("pomodoro-run", JSON.stringify({ phase: pomoPhase, running: pomoRunning, endsAt: pomoEndsAt,
			remaining: pomoRemaining, sessions: pomoSessions, day: pomoDayKey() }))
	}
	function pomoRestore(text) {
		try {
			var o = JSON.parse(("" + text).trim())
			if (["focus", "break", "long"].indexOf(o.phase) >= 0) pomoPhase = o.phase
			pomoSessions = o.day === pomoDayKey() ? (o.sessions | 0) : 0
			pomoRemaining = pomoTotal
			if (o.running && o.endsAt > Date.now() - 10 * 60000) {   // stale (>10 min past) → start fresh
				pomoEndsAt = o.endsAt
				pomoRemaining = Math.max(0, Math.ceil((o.endsAt - Date.now()) / 1000))
				pomoRunning = true          // the tick timer finishes the phase if it already ran out
			} else if (o.remaining > 0 && o.remaining <= pomoTotal) {
				pomoRemaining = o.remaining // paused mid-phase
			}
		} catch (e) {}
		pomoRestored = true
	}
	Process {
		id: pomoRunLoadProc
		command: ["cat", root.statePath + "/pomodoro-run"]
		stdout: StdioCollector { onStreamFinished: root.pomoRestore(this.text) }
		onExited: (code, status) => { if (code !== 0) root.pomoRestored = true }
	}
	Timer { id: pomoPersistTimer; interval: 400; onTriggered: root.pomoPersist() }
	Connections {
		target: root
		function onPomoRunningChanged()  { pomoPersistTimer.restart() }
		function onPomoPhaseChanged()    { pomoPersistTimer.restart() }
		function onPomoSessionsChanged() { pomoPersistTimer.restart() }
		function onPomoEndsAtChanged()   { pomoPersistTimer.restart() }
		function onPomoRemainingChanged() { if (!root.pomoRunning) pomoPersistTimer.restart() }
	}

	Process {
		id: loadPomoProc
		command: ["bash", "-c", "cat '" + root.statePath + "/pomodoro' 2>/dev/null || echo '30 5 15 3'"]
		stdout: SplitParser {
			onRead: data => {
				var p = data.trim().split(" ").map(function(x) { return parseInt(x) })
				if (p[0] > 0) root.pomoWorkMin = p[0]
				if (p[1] > 0) root.pomoBreakMin = p[1]
				if (p[2] > 0) root.pomoLongMin = p[2]
				if (p[3] > 0) root.pomoLongEvery = p[3]
				// untouched old defaults (25/5/15, no 4th field) → the new 30-minute default
				if (p.length < 4 && p[0] === 25 && p[1] === 5 && p[2] === 15) root.pomoWorkMin = 30
				if (!root.pomoRunning) root.pomoRemaining = root.pomoTotal
				if (!root.pomoRestored && !pomoRunLoadProc.running) pomoRunLoadProc.running = true
			}
		}
	}
	Timer {
		id: recLaunchTimer
		interval: 350
		repeat: false
		property string mode: "full"
		property string arg: ""
		onTriggered: {
			var cmd = [root.recordScript, recLaunchTimer.mode]
			if (recLaunchTimer.arg !== "") cmd.push(recLaunchTimer.arg)
			Quickshell.execDetached(cmd)
		}
	}
	Process {
		id: recPollProc
		command: ["bash", "-c", "pgrep -af 'gpu-screen-recorder(-wrapped)? -w' | grep -v /Videos/focus/ | grep -q ."]
		onExited: (code, status) => {
			var on = code === 0
			if (on && !root.recording) root.recStartedAt = Date.now()
			root.recording = on
		}
	}
	Timer {
		interval: 1000; running: true; repeat: true; triggeredOnStart: true
		onTriggered: {
			if (!recPollProc.running) recPollProc.running = true
			if (root.recording) {
				var t = Math.max(0, Math.floor((Date.now() - root.recStartedAt) / 1000))
				var h = Math.floor(t / 3600), m = Math.floor((t % 3600) / 60), sec = t % 60
				function p2(n) { return n < 10 ? "0" + n : "" + n }
				root.recElapsedText = (h > 0 ? h + ":" : "") + p2(m) + ":" + p2(sec)
			} else {
				root.recElapsedText = "00:00"
			}
		}
	}

	// ── Ethernet ──────────────────────────────────────────────────────────
	Process {
		id: ethProc
		command: ["bash", "-c",
			"result=$(nmcli -t -f device,type,state dev 2>/dev/null | grep ':ethernet:connected$' | head -1 | cut -d: -f1); " +
			"if [ -n \"$result\" ]; then echo \"1|$result\"; else echo \"0|\"; fi"]
		stdout: SplitParser {
			onRead: data => {
				var parts = data.trim().split("|")
				root.ethConnected = parts[0] === "1"
				root.ethDevice = parts.length > 1 ? parts[1] : ""
			}
		}
	}
	Timer {
		interval: 5000; running: true; repeat: true; triggeredOnStart: true
		onTriggered: { if (!ethProc.running) ethProc.running = true }
	}

	// ── Wifi processes ────────────────────────────────────────────────────
	Process {
		id: wifiStatusProc
		command: ["bash", "-c", "nmcli radio wifi 2>/dev/null || echo 'disabled'"]
		stdout: SplitParser { onRead: data => root.wifiEnabled = data.trim() === "enabled" }
	}
	Process {
		id: wifiCurrentProc
		command: ["bash", "-c", "nmcli -t -f active,ssid,signal dev wifi 2>/dev/null | grep '^yes' | head -1"]
		stdout: SplitParser {
			onRead: data => {
				var parts = data.trim().split(":")
				if (parts.length >= 3) {
					root.wifiCurrentSSID = parts[1]; root.wifiSignal = parseInt(parts[2]) || 0
				} else { root.wifiCurrentSSID = ""; root.wifiSignal = 0 }
			}
		}
	}
	Process {
		id: wifiScanProc
		command: ["bash", "-c",
			"nmcli -t -f ssid,signal,security dev wifi list --rescan yes 2>/dev/null | head -20"]
		stdout: SplitParser {
			onRead: data => {
				var line = data.trim(); if (line.length === 0) return
				var parts = line.split(":"); if (parts.length < 2) return
				var ssid = parts[0]; if (ssid === "" || ssid === root.wifiCurrentSSID) return
				var signal = parseInt(parts[1]) || 0
				var security = parts.length >= 3 ? parts[2] : ""
				var current = root.wifiNetworks.slice()
				for (var i = 0; i < current.length; i++) { if (current[i].ssid === ssid) return }
				current.push({ ssid: ssid, signal: signal, security: security })
				root.wifiNetworks = current
			}
		}
		onExited: root.wifiScanning = false
	}
	Process {
		id: wifiToggleProc
		command: ["bash", "-c", root.wifiEnabled ? "nmcli radio wifi off" : "nmcli radio wifi on"]
		onExited: {
			if (!wifiStatusProc.running) wifiStatusProc.running = true
			if (!root.wifiEnabled) wifiScanDelayTimer.start()
		}
	}
	Timer {
		id: wifiScanDelayTimer; interval: 2000; repeat: false
		onTriggered: refreshWifi()
	}
	Process {
		id: wifiConnectProc
		property string ssid: ""
		property string password: ""
		command: {
			if (password !== "")
				return ["nmcli", "dev", "wifi", "connect", ssid, "password", password]   // secfix: no shell
			else
				return ["nmcli", "dev", "wifi", "connect", ssid]
		}
		onExited: {
			root.wifiConnecting = false; root.wifiPasswordSSID = ""
			if (!wifiCurrentProc.running) wifiCurrentProc.running = true
		}
	}
	Process {
		id: wifiDisconnectProc
		command: ["bash", "-c",
			"nmcli dev disconnect wlan0 2>/dev/null; nmcli dev disconnect wlp0s20f3 2>/dev/null; " +
			"nmcli dev disconnect $(nmcli -t -f device,type dev | grep ':wifi$' | cut -d: -f1 | head -1) 2>/dev/null"]
		onExited: { root.wifiCurrentSSID = ""; root.wifiSignal = 0 }
	}

	// ── Bluetooth processes ───────────────────────────────────────────────
	Process {
		id: btStatusProc
		command: ["bash", "-c",
			"echo -e 'show\\nquit' | bluetoothctl 2>/dev/null | grep -q 'Powered: yes' && echo 'true' || echo 'false'"]
		stdout: SplitParser { onRead: data => root.btEnabled = data.trim() === "true" }
		onExited: { if (root.btEnabled && !btDevicesProc.running) btDevicesProc.running = true }
	}
	Process {
		id: btToggleOnProc
		command: ["bash", "-c", "echo -e 'power on\\nquit' | bluetoothctl 2>/dev/null"]
		onExited: btToggleDelayTimer.start()
	}
	Timer { id: btToggleDelayTimer; interval: 1000; repeat: false; onTriggered: refreshBluetooth() }
	Process {
		id: btToggleOffProc
		command: ["bash", "-c", "echo -e 'power off\\nquit' | bluetoothctl 2>/dev/null"]
		onExited: { root.btEnabled = false; root.btPairedDevices = []; root.btAvailableDevices = [] }
	}
	Process {
		id: btDevicesProc
		command: ["bash", "-c",
			"bluetoothctl devices 2>/dev/null | sed -r 's/\\x1b\\[[0-9;]*m//g' | grep '^Device' | while read -r line; do " +
			"mac=$(echo \"$line\" | awk '{print $2}'); name=$(echo \"$line\" | cut -d' ' -f3-); " +
			"info=$(bluetoothctl info \"$mac\" 2>/dev/null | sed -r 's/\\x1b\\[[0-9;]*m//g'); " +
			"paired=$(echo \"$info\" | grep -oP 'Paired: \\K\\w+'); " +
			"connected=$(echo \"$info\" | grep -oP 'Connected: \\K\\w+'); " +
			"battery=$(echo \"$info\" | grep -oP 'Battery Percentage:.*\\(\\K[0-9]+'); " +
			"icon=$(echo \"$info\" | grep -oP 'Icon: \\K\\S+'); " +
			"if [ \"$paired\" = \"yes\" ]; then printf '%s\\t%s\\t%s\\t%s\\t%s\\n' \"$mac\" \"$name\" \"${connected:-no}\" \"$battery\" \"$icon\"; fi; done"]
		stdout: StdioCollector {
			onStreamFinished: {
				var lines = this.text.split("\n")
				var list = []
				for (var i = 0; i < lines.length; i++) {
					var line = lines[i].trim(); if (line.length === 0) continue
					var p = line.split("\t"); if (p.length < 3 || p[0].length !== 17) continue
					list.push({
						mac: p[0], name: p[1] || p[0], connected: p[2] === "yes",
						battery: p.length > 3 && p[3] !== "" ? parseInt(p[3]) : -1,
						icon: p.length > 4 ? p[4] : ""
					})
				}
				root.btSetPaired(list)   // full replace → stale devices disappear
			}
		}
	}
	Process {
		id: btScanProc
		command: ["bash", "-c",
			"bluetoothctl --timeout 8 scan on >/dev/null 2>&1; " +
			"bluetoothctl scan off >/dev/null 2>&1; " +
			"bluetoothctl devices 2>/dev/null | sed -r 's/\\x1b\\[[0-9;]*m//g' | grep '^Device' | while read -r line; do " +
			"mac=$(echo \"$line\" | awk '{print $2}'); " +
			"name=$(echo \"$line\" | cut -d' ' -f3-); " +
			"paired=$(bluetoothctl info \"$mac\" 2>/dev/null | sed -r 's/\\x1b\\[[0-9;]*m//g' | grep -oP 'Paired: \\K\\w+'); " +
			"echo \"$name\" | grep -Eqi '^([0-9a-f]{2}-){5}[0-9a-f]{2}$' && continue; " +
			"[ \"$paired\" != 'yes' ] && [ -n \"$name\" ] && [ \"$name\" != \"$mac\" ] && echo \"${mac}|${name}\"; " +
			"done"]
		stdout: SplitParser {
			onRead: data => {
				var line = data.trim(); if (line.length === 0) return
				var parts = line.split("|"); if (parts.length < 2) return
				var mac = parts[0]; var name = parts[1]; if (mac.length !== 17) return
				var current = root.btAvailableDevices.slice()
				for (var j = 0; j < current.length; j++) { if (current[j].mac === mac) return }
				current.push({ mac: mac, name: name })
				root.btAvailableDevices = current
			}
		}
		onExited: root.btScanning = false
	}
	Process {
		id: btActionProc
		property string actionMac: ""
		stdout: StdioCollector { onStreamFinished: root.btActionOutput(this.text) }
		stderr: StdioCollector { onStreamFinished: root.btActionOutput(this.text) }
		onExited: { root.btConnectingMAC = ""; btActionDelayTimer.start() }
	}
	Timer { id: btActionDelayTimer; interval: 2500; repeat: false; onTriggered: refreshBluetooth() }
	Timer {
		id: btBatteryTimer
		interval: 3600000   // re-read BlueZ device/battery state every hour
		repeat: true
		running: root.btEnabled
		onTriggered: { if (!btDevicesProc.running) btDevicesProc.running = true }
	}
	Timer {   // live state while the panel is open (devices can connect/reconnect on their own)
		id: btLiveTimer
		interval: 2500
		repeat: true
		running: root.btVisible && root.btEnabled
		onTriggered: { if (!btDevicesProc.running) btDevicesProc.running = true }
	}

	// ── Hyprland monitor tracking ─────────────────────────────────────────
	Connections {
		target: Hyprland
		function onRawEvent(event) {
			if (event.name === "focusedmon") {
				var parts = event.data.split(",")
				if (parts.length >= 1) {
					var monName = parts[0].trim()
					for (var i = 0; i < Quickshell.screens.length; i++) {
						if (Quickshell.screens[i].name === monName) {
							root.focusedScreen = Quickshell.screens[i]; break
						}
					}
				}
			}
		}
	}

	// ── Panels ────────────────────────────────────────────────────────────
	Variants {
		model: Quickshell.screens
		delegate: Component {
			Bar { required property var modelData; screen: modelData }
		}
	}
	Dashboard {}
	MusicPanel {}
	WifiPanel {}
	BluetoothPanel {}
	LauncherPanel {}
	CalendarPanel {}
	NotificationPopup {}
	NotifCenter {}
	ClipboardPanel {}
	ClockPanel {}
	NotesPanel {}
	RecordMenu {}
	PomodoroPanel {}
	// focus-cam: decide pause vs. finish once the pomodoro state has settled
	Timer {
		id: focusCamSettleTimer
		interval: 400
		onTriggered: {
			if (root.pomoZen || !root.focusCamAvailable) return
			var paused = root.pomoPhase === "focus" && root.pomoActive
			Quickshell.execDetached([root.focusCamScript, paused ? "pause" : "finish"])
		}
	}
	Connections {
		target: root
		function onPomoActiveChanged() {
			if (root.focusCamAvailable && !root.pomoActive && !root.pomoZen) Quickshell.execDetached([root.focusCamScript, "finish"])
		}
	}
	FileView {
		path: root.statePath + "/focuscam-facing"
		onLoaded: { var t = text().trim(); if (["front", "back", "off"].indexOf(t) >= 0) root.focusCamFacing = t }
	}
	FileView {
		path: root.statePath + "/focuscam-preview"
		watchChanges: true
		onFileChanged: reload()
		onLoaded: root.focusCamPreview = text().trim() === "on"
	}
	FileView {
		path: root.statePath + "/focuscam-screen"
		onLoaded: root.focusCamScreen = text().trim() === "on"
	}
	IpcHandler {
		target: "focuscam"
		function preview() { root.focusCamTogglePreview() }
		function front()   { root.focusCamSetFacing("front") }
		function back()    { root.focusCamSetFacing("back") }
		function off()     { root.focusCamSetFacing("off") }
		function screen()  { root.focusCamSetScreen(!root.focusCamScreen) }
	}
	PomoZen {}
	BlastOverlay {}
	WorkspaceOverview {}
	EqPanel {}
	Wellbeing { id: wellbeing }
	WellbeingOverlay { controller: wellbeing }
	ScreenTimePanel { wellbeing: wellbeing }
	Loader { active: root.jarvisEnabled; source: Qt.resolvedUrl("components/JarvisPanel.qml") }
	Loader { active: root.jarvisEnabled; source: Qt.resolvedUrl("components/JarvisTimeline.qml") }
	// DISK / MEM panels (bar blocks)
	Connections {
		target: root
		function onDiskPanelVisibleChanged() { if (root.diskPanelVisible && typeof root._onlyOne === "function") root._onlyOne("diskPanelVisible") }
		function onMemPanelVisibleChanged()  { if (root.memPanelVisible && typeof root._onlyOne === "function") root._onlyOne("memPanelVisible") }
		function onNetPanelVisibleChanged()  { if (root.netPanelVisible && typeof root._onlyOne === "function") root._onlyOne("netPanelVisible") }
	}
	// NET: live network usage (netmon service) — read every second while the panel is open, every 2 s otherwise
	Process {
		id: netProc
		command: ["cat", "/run/netmon/live.json"]
		stdout: StdioCollector {
			onStreamFinished: { try { root.netLive = JSON.parse(this.text) } catch (e) {} }
		}
	}
	Timer {
		interval: root.netPanelVisible ? 1000 : 2000
		running: true; repeat: true; triggeredOnStart: true
		onTriggered: if (!netProc.running) netProc.running = true
	}
	IpcHandler { target: "net"; function toggle() { root.toggleNetPanel() } }
	NetPanel {}
	IpcHandler { target: "disk"; function toggle() { root.toggleDiskPanel() } }
	IpcHandler { target: "mem";  function toggle() { root.toggleMemPanel() } }
	DiskPanel {}
	MemPanel {}
	IpcHandler { target: "headphone"; function toggle() { root.toggleHeadphonePanel() } }
	HeadphonePanel {}
	BarMenu {}
	BarReveal {}

	// ── IPC handlers ──────────────────────────────────────────────────────
	IpcHandler { target: "notifcenter";   function toggle() { root.toggleNotifCenter() } }
	IpcHandler { target: "calendar";      function toggle() { root.toggleCalendar() } }
	IpcHandler {
		target: "launcher"
		function toggle() { root.toggleLauncherTab(0) }
		function apps() { root.openLauncherTab(0) }
		function wallpapers() { root.openLauncherTab(1) }
		function query(text: string) { root.openLauncherTab(0); root.launcherTextRequested(text) }
	}
	IpcHandler { target: "dashboard";  function toggle() { root.toggleDashboard() } }
	IpcHandler { target: "music";      function toggle() { root.toggleMusic() } }
	IpcHandler {
		target: "wallpaper"
		// Super+W → wallpaper picker (same centered popup)
		function toggle() { root.toggleLauncherTab(1) }
		// backwards-compatible alias:  qs ipc call wallpaper grid
		function grid() { root.openLauncherTab(1) }
	}
	IpcHandler {
		target: "randomwallpaper"
		function apply(path: string) {
			root.applyWallpaper({ path: path, name: path.split("/").pop() })
		}
	}
	IpcHandler { target: "wifi";      function toggle() { root.toggleWifi() } }
	IpcHandler { target: "bluetooth"; function toggle() { root.toggleBluetooth() } }
	IpcHandler { target: "clipboard"; function toggle() { root.toggleClipboard() } }
	IpcHandler {
		target: "pomozen"
		function dnd()    { root.pomoZenSet("dnd", !root.pomoZenDnd) }
		function bar()    { root.pomoZenSet("bar", !root.pomoZenHideBar) }
		function on()     { root.pomoZenEnabled = true }
		function off()    { root.pomoZenEnabled = false }
		function toggle() { root.pomoZenEnabled = !root.pomoZenEnabled }
	}
	IpcHandler { target: "notes";      function toggle() { root.toggleNotes() } }
	IpcHandler {
		target: "record"
		function menu()   { root.toggleRecordMenu() }
		function full()   { root.startRecording("full", "") }
		function region() { root.startRecording("region", "") }
		function stop()   { root.stopRecording() }
	}
	IpcHandler {
		target: "theme"
		function toggle()          { root.toggleLightMode() }
		function set(name: string) { root.setTheme(name) }
		function next()            { root.nextTheme() }
	}
	IpcHandler { target: "nightlight"; function toggle() { root.toggleNightLight() } }
	IpcHandler {
		target: "pomodoro"
		function toggle()     { root.togglePomodoro() }
		function startPause() { root.pomoStartPause() }
		function reset()      { root.pomoReset() }
		function skip()       { root.pomoSkip() }
	}
	IpcHandler { target: "overview"; function toggle() { root.toggleWorkspaceOverview() } }
	IpcHandler { target: "eq";         function toggle() { root.toggleEq() } }
	IpcHandler { target: "screentime"; function toggle() { root.toggleScreenTime() } }
	IpcHandler {
		target: "bar"
		function toggle()                { root.toggleBar() }
		function autohide()              { root.setBarMode(root.barMode === "auto" ? "shown" : "auto") }
		function mode(m: string)         { root.setBarMode(m) }
		function position(p: string)     { root.setBarPosition(p) }
		function cycle()                 { root.cycleBarPosition() }
		function style(s: string)        { root.setBarStyle(s) }
		function nextstyle()             { root.cycleBarStyle() }
		function floating()               { root.setBarFloating(!root.barFloating) }
		function transparency(o: string) { root.setBarOpacity(o) }
		function menu()                  { root.barMenuVisible = !root.barMenuVisible }
	}
	IpcHandler {
		target: "jarvis"
		function toggle()  { root.toggleJarvis() }
		function refresh() { root.jarvisRefresh() }
		function timeline() { root.toggleJarvisTimeline() }
	}
}
