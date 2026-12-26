import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Qt5Compat.GraphicalEffects
import Quickshell.Services.SystemTray

PanelWindow {
	id: bar
	visible: true
    	WlrLayershell.layer: WlrLayer.Top
    	WlrLayershell.namespace: "quickshell"
	// ── v13: any edge, auto-hide ──
	readonly property string barPosition: root.barPosition
	readonly property bool vertical: root.barVertical
	readonly property int thickness: root.barThickness
	readonly property real hideOffset: root.barShown ? 0 : -(thickness + 6)
	// shrink both ends a little if they'd overlap (long titles on a side bar)
	readonly property real sectionScale: vertical
		? Math.min(1, (height - 20) / Math.max(1, bar.vertNeed))
		: Math.min(1, (width - 20) / Math.max(1, leftSection.width + centerSection.width + rightSection.width + 12))
	exclusionMode: root.barMode === "shown" && !(root.pomoZen && root.pomoZenHideBar) ? ExclusionMode.Auto : ExclusionMode.Ignore
	anchors {
		top: bar.barPosition !== "bottom"
		bottom: bar.barPosition !== "top"
		left: bar.barPosition !== "right"
		right: bar.barPosition !== "left"
	}
	margins {
		top: bar.barPosition === "top" ? bar.hideOffset : 0
		bottom: bar.barPosition === "bottom" ? bar.hideOffset : 0
		left: bar.barPosition === "left" ? bar.hideOffset : 0
		right: bar.barPosition === "right" ? bar.hideOffset : 0
	}
	Behavior on margins.top { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
	Behavior on margins.bottom { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
	Behavior on margins.left { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
	Behavior on margins.right { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
	implicitHeight: bar.thickness
	implicitWidth: bar.thickness
	property date nowTime: new Date()
	Timer { interval: 1000; running: bar.vertical; repeat: true; triggeredOnStart: true; onTriggered: bar.nowTime = new Date() }
	// side bar: shrink both ends + media only if they'd overlap
	readonly property bool enjoy: root.barStyle === "enjoy"   // Enjoy = Default look minus the work stuff
	readonly property string style: enjoy ? "default" : root.barStyle
	readonly property int secGap: bar.vertical ? 1 : (style === "islands" ? 2 : 1)   // space between components (tighter on a side bar)
	readonly property int pad: style === "i3" ? 8 : 6    // padding inside a component
	// Default bar: pill segments hugging the workspace / music / centre / status groups.
	readonly property bool segmented: bar.style === "default" && root.barSeparate
	readonly property real segPad: 8
	readonly property real segGap: 6
	readonly property real segRadius: root.barFloating ? 12 : 10
	readonly property real segOffset: root.barFloating ? (bar.vertical ? bar.floatGap : bar.floatSide) : 0
	readonly property real segCross: root.barFloating ? (bar.vertical ? bar.floatSide : bar.floatGap) : 0
	readonly property real segCrossSize: Math.max(1, (bar.vertical ? bar.width : bar.height) - 2 * segCross)
	readonly property real mediaPad: (bar.pad + 14) / 2   // built-in padding inside the media notch
	readonly property int endInset: bar.segmented ? Math.round(bar.segPad) : (style === "floating" ? 6 : 2)   // gap from the bar's ends
	readonly property int iconW: style === "default" || style === "islands" ? 28 : 24                        // icon-only components
	readonly property int iconBtnW: Math.max(18, bar.iconW - 6)    // compact right-side icon buttons
	readonly property real vertNeed: leftSection.height + centerSection.height + rightSection.height + (bar.mediaText !== "" ? mediaNotch.height + 2 * secGap + 12 : 0) + 2 * bar.endInset
	// side bar: top group = workspaces + music, center group centered, status group at the bottom
	readonly property real mediaY: bar.vertical
		? leftSection.y + leftSection.height * sectionScale + (bar.segmented ? bar.segPad + bar.segGap : secGap + 9)
		: 0
	readonly property real topGroupBottom: bar.vertical
		? (bar.mediaText !== ""
			? mediaY + mediaNotch.height * sectionScale
			: leftSection.y + leftSection.height * sectionScale)
		: leftSection.y + leftSection.height * sectionScale
	readonly property real centerSectionY: {
		var h = centerSection.height * sectionScale
		var lo = topGroupBottom + secGap
		var hi = rightSection.y + rightSection.height * (1 - sectionScale) - secGap - h
		return Math.max(lo, Math.min(hi, (height - h) / 2))
	}
	readonly property bool mediaFits: true
    	color: "transparent"   // qs-update v33: window stays transparent; colour drawn below
	readonly property var segBounds: {
		var vert = bar.vertical
		var off = bar.segOffset
		var total = vert ? bar.height : bar.width
		var pad = bar.segPad
		var gap = bar.segGap
		var hasMusic = mediaNotch.visible && (vert ? mediaNotch.height > 0 : mediaNotch.width > 0)
		var lx = off
		var wsEnd = off + (vert
			? leftSection.y + leftSection.height * leftSection.scale
			: leftSection.x + leftSection.width * leftSection.scale)
		var lr = wsEnd + pad
		var m0 = 0, m1 = 0
		if (hasMusic) {
			var mL = off + (vert
				? mediaNotch.y + mediaNotch.height * (1 - mediaNotch.scale) / 2
				: mediaNotch.x + mediaNotch.width * (1 - mediaNotch.scale) / 2)
			var mR = off + (vert
				? mediaNotch.y + mediaNotch.height * (1 + mediaNotch.scale) / 2
				: mediaNotch.x + mediaNotch.width * (1 + mediaNotch.scale) / 2)
			var mp = vert ? 0 : Math.max(0, bar.mediaPad - pad)
			m0 = Math.max(mL + mp, lr + gap)
			m1 = mR - mp
		}
		var c0, c1
		if (vert) {
			c0 = off + centerSectionY - pad
			c1 = off + centerSectionY + centerSection.height * centerSection.scale + pad
		} else {
			c0 = off + centerSection.x + centerSection.width * (1 - centerSection.scale) / 2 - pad
			c1 = off + centerSection.x + centerSection.width * (1 + centerSection.scale) / 2 + pad
		}
		var rx = off + (vert
			? rightSection.y + rightSection.height * (1 - rightSection.scale) - pad
			: rightSection.x + rightSection.width * (1 - rightSection.scale) - pad)
		var rr = total - off
		if (hasMusic) {
			if (m1 > c0 - gap) {
				var mm = (m1 + c0) / 2
				m1 = Math.max(m0, mm - gap / 2)
				c0 = mm + gap / 2
				if (c0 < m1 + gap) c0 = m1 + gap
			}
		} else if (lr > c0 - gap) {
			var m1g = (lr + c0) / 2
			lr = m1g - gap / 2
			c0 = m1g + gap / 2
		}
		if (c1 > rx - gap) {
			var m2 = (c1 + rx) / 2
			c1 = m2 - gap / 2
			rx = m2 + gap / 2
		}
		return { lx: lx, lr: lr, hasMusic: hasMusic, m0: m0, m1: m1, c0: c0, c1: Math.max(c0, c1), rx: rx, rr: rr }
	}
	Rectangle {
		visible: !bar.segmented
		anchors.fill: parent
		anchors.topMargin: bar.floatGap
		anchors.bottomMargin: bar.floatGap
		anchors.leftMargin: bar.floatSide
		anchors.rightMargin: bar.floatSide
		radius: root.barFloating ? 12 : 0
		border.width: root.barFloating ? 1 : 0
		border.color: Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, root.lightMode ? 0.12 : 0.07)
		z: -1
		color: root.barBg
	}
	Rectangle {   // workspace segment: square against the screen edge, rounded inner end
		visible: bar.segmented
		x: bar.vertical ? bar.segCross : bar.segBounds.lx
		y: bar.vertical ? bar.segBounds.lx : bar.segCross
		width: bar.vertical ? bar.segCrossSize : Math.max(0, bar.segBounds.lr - bar.segBounds.lx)
		height: bar.vertical ? Math.max(0, bar.segBounds.lr - bar.segBounds.lx) : bar.segCrossSize
		radius: bar.segRadius
		topLeftRadius: root.barFloating ? bar.segRadius : 0
		bottomLeftRadius: (root.barFloating || bar.vertical) ? bar.segRadius : 0
		topRightRadius: (root.barFloating || !bar.vertical) ? bar.segRadius : 0
		bottomRightRadius: bar.segRadius
		color: root.barBg
		border.width: 1
		border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, root.lightMode ? 0.38 : 0.26)
		antialiasing: true
		z: -1
	}
	Rectangle {   // music segment: its own pill, separated from workspaces
		visible: bar.segmented && bar.segBounds.hasMusic
		x: bar.vertical ? bar.segCross : bar.segBounds.m0
		y: bar.vertical ? bar.segBounds.m0 : bar.segCross
		width: bar.vertical ? bar.segCrossSize : Math.max(0, bar.segBounds.m1 - bar.segBounds.m0)
		height: bar.vertical ? Math.max(0, bar.segBounds.m1 - bar.segBounds.m0) : bar.segCrossSize
		radius: bar.segRadius
		color: root.barBg
		border.width: 1
		border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, root.lightMode ? 0.38 : 0.26)
		antialiasing: true
		z: -1
	}
	Rectangle {   // center segment: standalone pill
		visible: bar.segmented
		x: bar.vertical ? bar.segCross : bar.segBounds.c0
		y: bar.vertical ? bar.segBounds.c0 : bar.segCross
		width: bar.vertical ? bar.segCrossSize : Math.max(0, bar.segBounds.c1 - bar.segBounds.c0)
		height: bar.vertical ? Math.max(0, bar.segBounds.c1 - bar.segBounds.c0) : bar.segCrossSize
		radius: bar.segRadius
		color: root.barBg
		border.width: 1
		border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, root.lightMode ? 0.38 : 0.26)
		antialiasing: true
		z: -1
	}
	Rectangle {   // status segment: rounded inner end, square against the screen edge
		visible: bar.segmented
		x: bar.vertical ? bar.segCross : bar.segBounds.rx
		y: bar.vertical ? bar.segBounds.rx : bar.segCross
		width: bar.vertical ? bar.segCrossSize : Math.max(0, bar.segBounds.rr - bar.segBounds.rx)
		height: bar.vertical ? Math.max(0, bar.segBounds.rr - bar.segBounds.rx) : bar.segCrossSize
		radius: bar.segRadius
		topLeftRadius: bar.segRadius
		bottomLeftRadius: (root.barFloating || !bar.vertical) ? bar.segRadius : 0
		topRightRadius: (root.barFloating || bar.vertical) ? bar.segRadius : 0
		bottomRightRadius: root.barFloating ? bar.segRadius : 0
		color: root.barBg
		border.width: 1
		border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, root.lightMode ? 0.38 : 0.26)
		antialiasing: true
		z: -1
	}
	Rectangle {
		// faint accent line on the edge that faces the windows (default style)
		z: 5
		visible: bar.style === "default" && !root.barFloating && !bar.segmented
		readonly property color c: root.walColor13
		color: Qt.rgba(c.r, c.g, c.b, root.lightMode ? 0.40 : 0.28)
		width: bar.vertical ? 1 : bar.width
		height: bar.vertical ? bar.height : 1
		x: bar.barPosition === "left" ? bar.width - 1 : 0
		y: bar.barPosition === "top" ? bar.height - 1 : 0
	}
Item {
		id: barCavaBackdrop
		anchors.centerIn: parent
		width: bar.vertical ? parent.height : parent.width
		height: bar.vertical ? parent.width : parent.height
		rotation: bar.barPosition === "left" ? 90 : bar.barPosition === "right" ? -90 : bar.barPosition === "top" ? 180 : 0
		opacity: 0
		visible: opacity > 0
		Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
		Row {
			id: barCavaRow
			anchors.fill: parent
			anchors.leftMargin: 2
			anchors.rightMargin: 2
			spacing: 2
			Repeater {
				model: bar.bgBarCount * 2
				delegate: Rectangle {
					required property int index
					// mirrored: bass in the middle, treble towards both edges
					readonly property int src: index < bar.bgBarCount ? bar.bgBarCount - 1 - index : index - bar.bgBarCount
					readonly property real level: bar.bgVals[src] || 0
					width: (barCavaRow.width - (bar.bgBarCount * 2 - 1) * barCavaRow.spacing) / (bar.bgBarCount * 2)
					height: Math.max(2, level * barCavaRow.height)
					anchors.bottom: parent.bottom
					radius: Math.min(width / 2, 3)
					color: bar.bgColors[src] || root.walColor5
					opacity: 0.22 + level * 0.33
					antialiasing: true
					Behavior on height { NumberAnimation { duration: 70; easing.type: Easing.OutQuad } }
					Behavior on color { ColorAnimation { duration: 700 } }
				}
			}
		}
	}
	property color notchColor: root.card(0.88)
    	property color notchHoverColor: root.card(0.90)
    	property int notchRadius: 12
		property int notchHeight: bar.vertical ? 22 : bar.thickness - 2 * bar.floatGap
		readonly property int floatGap: root.barFloating ? 4 : 0
		readonly property int floatSide: root.barFloating ? 4 : 0
		property string mediaPlayer: "%any"
		// side-bar panels/popups use the notch centre along the bar
		function anchorOf(item) {
			return bar.vertical
				? item.mapToItem(null, 0, item.height / 2).y
				: item.mapToItem(null, item.width / 2, 0).x
		}
		// tell the music panel where the music component sits, so it opens right under it
		Binding {
			target: root
			property: "musicAnchorX"
			when: bar.style !== "i3"   // i3 style sets it from the music block itself (hover / right-click)
			value: !bar.vertical && bar.style !== "i3" && mediaNotch.visible && mediaNotch.width > 0
				? bar.floatSide + mediaNotch.x + mediaNotch.width / 2 : -1
		}
		// vertical bar: keep the music panel's vertical anchor on the music notch
		Binding {
			target: root
			property: "musicAnchorY"
			when: bar.vertical
			value: mediaNotch.visible && mediaNotch.width > 0
				? bar.floatGap + mediaNotch.y + mediaNotch.height / 2 : -1
		}
		// media keys for the bar: the player that is PLAYING wins; no next/prev → seek 10 s
		function mediaCtl() {
			return 'want="$1"; act="$2"; p=""; '
				+ 'for x in $(playerctl -l 2>/dev/null); do [ "$(playerctl -p "$x" status 2>/dev/null)" = Playing ] && { p=$x; break; }; done; '
				+ 'if [ -z "$p" ]; then case "$(playerctl -p "$want" status 2>/dev/null)" in Paused) p=$want ;; *) for x in $(playerctl -l 2>/dev/null); do [ "$(playerctl -p "$x" status 2>/dev/null)" = Paused ] && { p=$x; break; }; done ;; esac; fi; '
				+ '[ -z "$p" ] && p="$want"; [ -z "$p" ] && p=%any; '
				+ 'case $act in '
				+ 'next) playerctl -p "$p" next || playerctl -p "$p" position 10+ ;; '
				+ 'previous) playerctl -p "$p" previous || playerctl -p "$p" position 10- ;; '
				+ 'play-pause) if [ "$(playerctl -p "$p" status 2>/dev/null)" = Playing ]; then playerctl -p "$p" pause; else playerctl -p "$p" play; fi ;; '
				+ '*) playerctl -p "$p" "$act" ;; esac; rc=$?; '
				+ 'mkdir -p ~/.cache/quickshell; echo "$(date +%T) $act -> $p (rc=$rc)" >> ~/.cache/quickshell/media.log; '
				+ 'tail -n 200 ~/.cache/quickshell/media.log > ~/.cache/quickshell/media.log.tmp && mv ~/.cache/quickshell/media.log.tmp ~/.cache/quickshell/media.log'
		}

		property string _pendingTitle: ""
		property string mediaUrl: ""
		property string _pendingArtist: ""

    	property string mediaText: ""
    	property int cpuPct: 0
    	property int cpuTemp: 0
    	property int gpuPct: 0
    	property int gpuTemp: 0
    	property int vramUsed: 0
    	property int vramTotal: 0
    	property var sysCores: []
    	property var sysProcs: []
    	property bool sysMeterOpen: false
    	property string mediaArt: ""
    	property real musicAnchorX: 0
    	property real musicAnchorY: 0
    	property bool mediaNotchHover: false
    	property bool musicCardHover: false
    	property bool musicCardOpen: false
    	property string mediaClass: "stopped"
    	property real mediaPosition: 0
    	property real mediaLength: 0
    	property string volumeStr: "󰕾 0%"
    	property int volumePercent: 50
    	property bool volumeMuted: false
    	property bool wifiConnected: false
    	property string wifiSSID: ""
    	property int wifiStrength: 0
    	property bool btConnected: false
    	property string btDevices: ""
    	property int batteryPercent: 0
    	property bool batteryCharging: false
    	property string batteryClass: ""
    	property string batteryTime: ""
    	property var cavaValues: [0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1]
	// fixed rainbow palette for the bar's cava bars (independent of theme)
	readonly property var cavaBarColors: [
		"#ff5f6d", "#ff8a5b", "#ffb347", "#ffd84d",
		"#b8e986", "#4ade80", "#2dd4bf", "#38bdf8",
		"#60a5fa", "#818cf8", "#c084fc", "#f472b6"
	]

    	property real chargingPulse: 1.0
    	property real chargingFillAnim: 0.0
	property real batteryShimmer: 0.0
	property real batteryLowPulse: 1.0
	property real batteryScale: 1.0
    	property bool volumeAdjusting: false
    	property real pendingVolume: 0

	// ── Full-width cava backdrop (only while playing) ── qs-update:v2 ──
	property int bgBarCount: 48
	property var bgVals: []
	property var bgColors: []
	readonly property bool bgActive: bar.mediaClass === "playing"
	// notch-style layouts (not i3/xp) are the only ones that draw cava/charging anims
	readonly property bool notchMode: (bar.style !== "i3" && bar.style !== "xp") || bar.vertical

	function shuffleBgColors() {
		var pal = [root.walColor5, root.walColor13, root.walColor2, root.walColor4,
		           root.walColor6, root.walColor12, root.walPeach, root.walColor1]
		var c = []
		for (var i = 0; i < bgBarCount; i++) c.push(pal[Math.floor(Math.random() * pal.length)])
		bgColors = c
	}
	Component.onCompleted: {
		var v = []
		for (var i = 0; i < bgBarCount; i++) v.push(0)
		bgVals = v
		shuffleBgColors()
	}
	onMediaTextChanged: shuffleBgColors()
	Connections {
		target: root
		function onLightModeChanged() { bar.shuffleBgColors() }
	}
	Process {
		id: barBgCavaProc
		running: false
		command: ["cava", "-p", Quickshell.env("HOME") + "/.config/cava/config_barbg"]
		stdout: SplitParser {
			onRead: data => {
				var parts = data.trim().split(";")
				var vals = []
				for (var i = 0; i < bar.bgBarCount; i++) {
					var n = parseInt(parts[i])
					vals.push(isNaN(n) ? 0 : Math.min(1, n / 1000))
				}
				bar.bgVals = vals
			}
		}
	}

	SequentialAnimation {
		id: chargingPulseAnim
		running: bar.batteryCharging && bar.notchMode
        	loops: Animation.Infinite
		NumberAnimation { 
			target: bar; property: "chargingPulse"; 
			to: 0.3; 
			duration: 800; 
			easing.type: Easing.InOutSine 
		}
		NumberAnimation { 
			target: bar; property: "chargingPulse"; 
			to: 1; 
			duration: 800; 
			easing.type: Easing.InOutSine 
		}
	}
	SequentialAnimation {
		id: chargingFillAnimSeq
		running: bar.batteryCharging && bar.notchMode
        	loops: Animation.Infinite
		NumberAnimation { 
			target: bar; property: "chargingFillAnim"; 
			to: 1; 
			duration: 2000; 
			easing.type: Easing.InOutSine 
		}
		NumberAnimation { 
			target: bar; property: "chargingFillAnim"; 
			to: 0; 
			duration: 2000; 
			easing.type: Easing.InOutSine 
		}
	}
	// charging: a light band sweeps left→right inside the fill
	SequentialAnimation {
		id: batteryShimmerSeq
		running: bar.batteryCharging
		loops: Animation.Infinite
		NumberAnimation { target: bar; property: "batteryShimmer"; from: 0; to: 1; duration: 1200; easing.type: Easing.InOutSine }
		PauseAnimation { duration: 900 }
	}
	// low battery: slow red pulse instead of a static colour
	SequentialAnimation {
		id: batteryLowPulseSeq
		running: bar.batteryClass === "critical" && !bar.batteryCharging
		loops: Animation.Infinite
		NumberAnimation { target: bar; property: "batteryLowPulse"; to: 0.45; duration: 900; easing.type: Easing.InOutSine }
		NumberAnimation { target: bar; property: "batteryLowPulse"; to: 1; duration: 900; easing.type: Easing.InOutSine }
	}
	// a tiny pop each time the percentage ticks
	SequentialAnimation {
		id: batteryPopSeq
		NumberAnimation { target: bar; property: "batteryScale"; to: 1.12; duration: 110; easing.type: Easing.OutCubic }
		NumberAnimation { target: bar; property: "batteryScale"; to: 1; duration: 230; easing.type: Easing.OutBack }
	}
	Connections {
		target: bar
		function onBatteryPercentChanged() { batteryPopSeq.restart() }
	}

	Timer {
		interval: 1500
		running: true
		repeat: true
		triggeredOnStart: true
		onTriggered: { 
			if (!mediaProc.running) mediaProc.running = true 
		}
	}

	Process {
		id: cavaProc
		running: bar.mediaClass === "playing" && bar.notchMode
		command: ["cava", "-p", Quickshell.env("HOME") + "/.config/cava/config_raw"]
		stdout: SplitParser {
			onRead: data => {
				var parts = data.trim().split(";")
				var vals = []
				for (var i = 0; i < 12 && i < parts.length; i++) {
					vals.push(parseInt(parts[i]) / 255)
				}
				while (vals.length < 12) vals.push(0.1)
				bar.cavaValues = vals
			}
		}
	}

	Timer {
		interval: 80
		running: bar.mediaClass !== "playing" && bar.notchMode && ((bar.cavaValues[0] || 0) + (bar.cavaValues[4] || 0) + (bar.cavaValues[8] || 0)) > 0.03
		repeat: true
		onTriggered: {
			var newVals = []
			for (var i = 0; i < 12; i++) {
				newVals.push(bar.cavaValues[i] * 0.85)
			}
			bar.cavaValues = newVals
		}
	}

	Process {
	  id: mediaProc
	  command: [Quickshell.env("HOME") + "/.config/quickshell/assets/get-player.sh", "%any"]
	  stdout: SplitParser {
	      splitMarker: ""
	      onRead: data => {
	          var lines = data.split("\n")
	          for (var i = 0; i < lines.length; i++) {
	              var line = lines[i].trim()
	              var idx = line.indexOf(":")
	              if (idx < 0) continue
	              var key = line.substring(0, idx)
	              var val = line.substring(idx + 1)
	              switch (key) {
	                  case "player": bar.mediaPlayer = val; break
	                  case "status": bar.mediaClass = val.toLowerCase(); break
	                  case "pos":    bar.mediaPosition = parseInt(val) || 0; break
	                  case "len":    bar.mediaLength = parseInt(val) || 0; break
	                  case "url":    bar.mediaUrl = val; break
	                  case "title":  bar._pendingTitle = val; break
	                  case "arturl": bar.mediaArt = val; break
	                  case "artist":
	                      bar._pendingArtist = val
	                      var text = bar._pendingArtist
	                          ? bar._pendingArtist + " - " + bar._pendingTitle
	                          : bar._pendingTitle
	                      if (text.length > 35) text = text.substring(0, 32) + "..."
	                      bar.mediaText = text
	                      break
	              }
	          }
	      }
	  }
	}
	

	Timer {
		interval: 1000
		running: bar.mediaClass === "playing"
		repeat: true
		onTriggered: {
			if (bar.mediaPosition < bar.mediaLength) {
				bar.mediaPosition += 1
			}
		}
	}

	Timer {
		interval: 800
		running: true
		repeat: true
		triggeredOnStart: true
		onTriggered: { 
			if (!volumeProc.running) volumeProc.running = true 
		}
	}
	Process {
		id: volumeProc
		command: ["bash", "-c", "vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null); muted=$(echo \"$vol\" | grep -q MUTED && echo 1 || echo 0); pct=$(echo \"$vol\" | awk '{printf \"%.0f\", $2 * 100}'); echo \"$pct|$muted\""]
		stdout: SplitParser {
			onRead: data => {
				var parts = data.trim().split("|")
				bar.volumePercent = parseInt(parts[0]) || 0
				bar.volumeMuted = parts[1] === "1"
				if (bar.volumeMuted) {
					bar.volumeStr = "󰝟 mute"
				} else {
					var icon = bar.volumePercent > 50 ? "󰕾" : (bar.volumePercent > 0 ? "󰖀" : "󰕿")
					bar.volumeStr = icon + " " + bar.volumePercent + "%"
				}
			}
		}
	}

	Timer {
		id: volumeDebounce
		interval: 150
		repeat: false
		onTriggered: {
			volumeSetProc.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", bar.pendingVolume + "%"]
			volumeSetProc.running = true
		}
	}

	Process {
		id: volumeSetProc
		onExited: {
			bar.volumeAdjusting = false
			if (!volumeProc.running) volumeProc.running = true
		}
	}

	function adjustVolume(delta) {
		bar.volumeAdjusting = true
		bar.pendingVolume = Math.max(0, Math.min(100, bar.volumePercent + delta))
		bar.volumePercent = bar.pendingVolume
        	var icon = bar.volumePercent > 50 ? "󰕾" : (bar.volumePercent > 0 ? "󰖀" : "󰕿")
        	bar.volumeStr = icon + " " + bar.volumePercent + "%"
		volumeDebounce.restart()
	}

	Timer {
		interval: 5000
        	running: true
        	repeat: true
        	triggeredOnStart: true
        	onTriggered: { 
			if (!networkProc.running) networkProc.running = true 
		}
	}

	Process {
		id: networkProc
        	command: ["bash", "-c", "wifi=$(nmcli -t -f active,ssid,signal dev wifi 2>/dev/null | grep '^yes' | head -1); if [ -n \"$wifi\" ]; then ssid=$(echo \"$wifi\" | cut -d: -f2); sig=$(echo \"$wifi\" | cut -d: -f3); echo \"1|$ssid|$sig\"; else echo '0||0'; fi; bt=$(bluetoothctl devices Connected 2>/dev/null | sed -r 's/\\x1b\\[[0-9;]*m//g' | grep '^Device' | cut -d' ' -f3- | paste -sd, -); echo \"bt:$bt\""]
        	stdout: SplitParser {
			onRead: data => {
				var line = data.trim()
				if (line.startsWith("bt:")) {
					var names = line.slice(3)
					bar.btConnected = names.length > 0
					bar.btDevices = names.split(",").join(", ")
				} else {
					var parts = line.split("|")
					bar.wifiConnected = parts[0] === "1"
					bar.wifiSSID = parts.length > 1 ? parts[1] : ""
					bar.wifiStrength = parts.length > 2 ? parseInt(parts[2]) : 0
				}
			}
		}
	}

	Timer {
		interval: 30000
		running: true
        	repeat: true
        	triggeredOnStart: true
        	onTriggered: { 
			if (!batteryProc.running) batteryProc.running = true 
		}
	}

	Process {
		id: batteryProc
		command: ["bash", "-c", "cap=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1); status=$(cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -1); time=''; if command -v upower >/dev/null 2>&1; then if [ \"$status\" = \"Discharging\" ]; then time=$(upower -i $(upower -e | grep BAT) 2>/dev/null | grep 'time to empty' | awk '{print $4 $5}'); elif [ \"$status\" = \"Charging\" ]; then time=$(upower -i $(upower -e | grep BAT) 2>/dev/null | grep 'time to full' | awk '{print $4 $5}'); fi; fi; [ -z \"$cap\" ] && cap=0; echo \"$cap|$status|$time\""]
        	stdout: SplitParser {
			onRead: data => {
				var parts = data.trim().split("|")
               			bar.batteryPercent = parseInt(parts[0]) || 0
                		var status = parts.length > 1 ? parts[1] : ""
                		bar.batteryCharging = status === "Charging"
                		bar.batteryTime = parts.length > 2 ? parts[2] : ""
                		if (bar.batteryCharging) bar.batteryClass = "charging"
                		else if (bar.batteryPercent <= 10) bar.batteryClass = "critical"
                		else if (bar.batteryPercent <= 25) bar.batteryClass = "warning"
                		else bar.batteryClass = ""
			}
		}
	}

	Process {
		id: volumeToggleProc
        	command: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
		onExited: { 
			if (!volumeProc.running) volumeProc.running = true 
		}
	}

    	Process {
        	id: mediaPlayPauseProc
        	command: ["bash", "-c", bar.mediaCtl(), "media", bar.mediaPlayer, "play-pause"]
		onExited: { 
			if (!mediaProc.running) mediaProc.running = true 
		}
    	}

    	Process {
        	id: mediaNextProc
        	command: ["bash", "-c", bar.mediaCtl(), "media", bar.mediaPlayer, "next"]
		onExited: { 
			if (!mediaProc.running) mediaProc.running = true 
		}
    	}

    	Process {
        	id: mediaPrevProc
        	command: ["bash", "-c", bar.mediaCtl(), "media", bar.mediaPlayer, "previous"]
        	onExited: {
			if (!mediaProc.running) mediaProc.running = true 
		}
	}


 component Notch: Item {
    id: notchRoot
    property bool hovered: false
    property string tooltip: ""
    property real natWidth: 36                  // the notch's length along a horizontal bar
    property Component vert: null               // upright layout for a side bar (optional)
    property real vertPad: 0                    // extra vertical breathing room on a side bar
    default property alias content: contentItem.data
    readonly property bool hasVert: bar.vertical && vert !== null
    // side bar without its own layout: narrow notches stay upright, wide ones turn sideways
    readonly property bool rot: bar.vertical && !hasVert && natWidth > bar.thickness * 1.15
    // side bar: compact cells; stacked layouts are only as tall as their content (+ optional padding)
    readonly property real vertLen: vertLoader.item
        ? Math.max(bar.notchHeight, vertLoader.item.implicitHeight + notchRoot.vertPad * 2) : bar.notchHeight
    property bool sep: true                     // divider before this notch (not on the first one)
    property bool pill: false                   // Floating style: this notch gets its own box (music)
    onHoveredChanged: if (hovered) {
        if (bar.vertical) root.notchHoverY = bar.anchorOf(notchRoot)
        else root.notchHoverX = bar.anchorOf(notchRoot)
    }   // popalign4
    Rectangle {
        // Islands style: each component in its own rounded box
        visible: (bar.style === "islands" || (bar.style === "floating" && notchRoot.pill)) && notchRoot.width > 0
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        radius: 9
        color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.88)
        border.width: 1
        border.color: Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, root.lightMode ? 0.14 : 0.08)
    }
    // a notch with no length (e.g. media while nothing plays) takes no space either way
    width: bar.vertical ? (natWidth > 0 ? bar.thickness : 0) : natWidth
    height: bar.vertical ? (natWidth <= 0 ? 0 : (hasVert ? vertLen : (rot ? natWidth : bar.notchHeight))) : bar.notchHeight

    Rectangle {
        id: tooltipBg
        visible: notchRoot.hovered && notchRoot.tooltip !== "" && !bar.vertical
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 4
        width: tooltipText.implicitWidth + 16
        height: tooltipText.implicitHeight + 8
        radius: 6
        color: root.card(0.85)
        opacity: visible ? 1 : 0
        z: 1000
        Behavior on opacity {
            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
        }
        Text {
            id: tooltipText
            anchors.centerIn: parent
            text: notchRoot.tooltip
            color: root.walForeground
            font.pixelSize: 10
            font.family: "JetBrainsMono Nerd Font"
        }
    }

    Rectangle {
        // divider in the gap before this notch
        visible: notchRoot.sep && bar.style !== "minimal" && bar.style !== "islands" && notchRoot.width > 0 && notchRoot.height > 0
                 && (bar.vertical ? notchRoot.y : notchRoot.x) > bar.secGap + 0.5
        readonly property color c: root.walForeground
        color: Qt.rgba(c.r, c.g, c.b, bar.style === "i3" ? (root.lightMode ? 0.40 : 0.28) : (root.lightMode ? 0.28 : 0.16))
        width: bar.vertical ? Math.min(16, notchRoot.width * 0.5) : 1
        height: bar.vertical ? 1 : (bar.style === "i3" ? notchRoot.height - 6 : Math.min(12, notchRoot.height * 0.45))
        x: bar.vertical ? (notchRoot.width - width) / 2 : -Math.ceil(bar.secGap / 2)
        y: bar.vertical ? -Math.ceil(bar.secGap / 2) : (notchRoot.height - height) / 2
    }
    Rectangle {
        // soft hover highlight
        anchors.fill: parent
        anchors.margins: bar.style === "i3" ? 1 : 2
        radius: bar.style === "i3" ? 0 : 8
        color: root.hover(0.07)
        opacity: notchRoot.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }
    // horizontal content; on a side bar with `vert` it stays (invisible) only to take the clicks
    Item {
        id: contentItem
        anchors.centerIn: parent
        width: notchRoot.hasVert ? notchRoot.width : notchRoot.natWidth
        height: notchRoot.hasVert ? notchRoot.height : bar.notchHeight
        rotation: notchRoot.rot ? 90 : 0
        opacity: notchRoot.hasVert ? 0 : 1
        clip: notchRoot.hasVert
    }
    Loader {
        id: vertLoader
        anchors.centerIn: parent
        active: notchRoot.hasVert
        sourceComponent: notchRoot.vert
    }
}

	// ── phone-style battery: animated fill with the % rendered inside ──
	component BatteryIcon: Item {
		id: battIcon
		width: 32
		height: 15
		implicitWidth: width
		implicitHeight: height
		property real extraScale: 1.0
		scale: bar.batteryScale * extraScale
		readonly property color tint: bar.batteryClass === "charging" ? root.walColor2
			: bar.batteryClass === "critical" ? root.walColor1
			: bar.batteryClass === "warning" ? root.walColor4 : root.walColor13
		opacity: bar.batteryClass === "critical" && !bar.batteryCharging ? bar.batteryLowPulse : 1
		Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

		Rectangle {
			id: batteryBody
			anchors.left: parent.left
			anchors.verticalCenter: parent.verticalCenter
			width: 28
			height: 15
			radius: bar.batteryPercent >= 100 ? 3.5 : 3
			color: "transparent"
			border.width: bar.batteryPercent >= 100 ? 0 : 1.5
			border.color: Qt.rgba(battIcon.tint.r, battIcon.tint.g, battIcon.tint.b,
				bar.batteryCharging ? 0.4 : 1)
			antialiasing: true
			Behavior on border.width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
			Behavior on border.color { ColorAnimation { duration: 400; easing.type: Easing.OutCubic } }

			Rectangle {
				id: batteryFill
				anchors.left: parent.left
				anchors.leftMargin: bar.batteryPercent >= 100 ? 0 : 2
				anchors.verticalCenter: parent.verticalCenter
				width: {
					if (bar.batteryPercent >= 100) return parent.width
					var base = Math.max(0, (parent.width - 5) * bar.batteryPercent / 100)
					if (bar.batteryCharging) {
						var extra = (parent.width - 5 - base) * bar.chargingFillAnim * 0.3
						return base + extra
					}
					return base
				}
				height: bar.batteryPercent >= 100 ? parent.height : parent.height - 4
				radius: bar.batteryPercent >= 100 ? 3.5 : 1.5
				color: battIcon.tint
				antialiasing: true
				clip: true
				Behavior on width { NumberAnimation { duration: bar.batteryCharging ? 450 : 650; easing.type: Easing.OutCubic } }
				Behavior on height { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
				Behavior on radius { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
				Behavior on color { ColorAnimation { duration: 400; easing.type: Easing.OutCubic } }

				// charging shimmer band
				Rectangle {
					width: Math.max(7, batteryBody.width * 0.45)
					height: batteryFill.height
					radius: height / 2
					y: 0
					x: -width + bar.batteryShimmer * (batteryFill.width + width)
					color: Qt.rgba(1, 1, 1, 0.32)
					visible: bar.batteryCharging && bar.batteryPercent < 100
					antialiasing: true
				}
			}

			// pulsing border glow while charging
			Rectangle {
				anchors.fill: parent
				radius: batteryBody.radius
				color: "transparent"
				border.width: batteryBody.border.width
				border.color: battIcon.tint
				antialiasing: true
				visible: bar.batteryCharging && bar.batteryPercent < 100
				opacity: bar.chargingPulse
			}
		}

		// battery nub
		Rectangle {
			anchors.left: batteryBody.right
			anchors.leftMargin: 1.5
			anchors.verticalCenter: parent.verticalCenter
			width: 2.5
			height: 6
			radius: 1
			color: battIcon.tint
			visible: bar.batteryPercent < 100
			antialiasing: true
			Behavior on color { ColorAnimation { duration: 400; easing.type: Easing.OutCubic } }
		}

		// % inside: dark over the filled part, accent over the empty part
		Item {
			id: fillTextClip
			x: batteryBody.x
			y: batteryBody.y
			height: batteryBody.height
			width: Math.min(batteryBody.width, batteryFill.x + batteryFill.width)
			clip: true
			Text {
				x: (batteryBody.width - implicitWidth) / 2
				y: (batteryBody.height - implicitHeight) / 2
				text: bar.batteryPercent + "%"
				color: root.walBackground
				font.pixelSize: 8
				font.bold: true
				font.family: "JetBrainsMono Nerd Font"
			}
		}
		Item {
			id: emptyTextClip
			x: batteryBody.x + fillTextClip.width
			y: batteryBody.y
			height: batteryBody.height
			width: Math.max(0, batteryBody.width - fillTextClip.width)
			clip: true
			Text {
				x: (batteryBody.width - implicitWidth) / 2 - fillTextClip.width
				y: (batteryBody.height - implicitHeight) / 2
				text: bar.batteryPercent + "%"
				color: battIcon.tint
				font.pixelSize: 8
				font.bold: true
				font.family: "JetBrainsMono Nerd Font"
			}
		}
	}

	// ── volume dial: ring meter with the % inside ──
	component VolumeDial: Item {
		id: volDial
		width: 24
		height: 24
		implicitWidth: width
		implicitHeight: height
		readonly property bool muted: bar.volumeMuted
		readonly property int level: muted ? 0 : Math.max(0, Math.min(100, bar.volumePercent))
		readonly property color tint: muted ? root.walColor8 : root.walColor5

		// dim track
		Rectangle {
			anchors.fill: parent
			radius: width / 2
			color: "transparent"
			border.width: 2
			border.color: Qt.rgba(volDial.tint.r, volDial.tint.g, volDial.tint.b, 0.22)
			antialiasing: true
			Behavior on border.color { ColorAnimation { duration: 400; easing.type: Easing.OutCubic } }
		}

		// level arc
		Shape {
			anchors.fill: parent
			ShapePath {
				fillColor: "transparent"
				strokeColor: volDial.tint
				strokeWidth: 2
				capStyle: ShapePath.RoundCap
				Behavior on strokeColor { ColorAnimation { duration: 400; easing.type: Easing.OutCubic } }
				PathAngleArc {
					centerX: volDial.width / 2
					centerY: volDial.height / 2
					radiusX: volDial.width / 2 - 1
					radiusY: volDial.height / 2 - 1
					startAngle: -90
					sweepAngle: volDial.level >= 100 ? 359.99 : 360 * volDial.level / 100
					Behavior on sweepAngle { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
				}
			}
		}

		Text {
			anchors.centerIn: parent
			text: volDial.muted ? "–" : bar.volumePercent + "%"
			color: volDial.tint
			font.pixelSize: 7
			font.bold: true
			font.family: "JetBrainsMono Nerd Font"
			Behavior on color { ColorAnimation { duration: 400; easing.type: Easing.OutCubic } }
		}
	}
	// ════════ end XP taskbar ════════════════════════════════════════════════

	// ── i3status look (style "i3"): workspace buttons left, i3status text line right ──
	Item {
		id: i3Layout
		visible: bar.style === "i3" && !bar.vertical
		anchors.fill: parent
		anchors.topMargin: bar.floatGap
		anchors.bottomMargin: bar.floatGap
		anchors.leftMargin: bar.floatSide
		anchors.rightMargin: bar.floatSide
		readonly property string mono: "DejaVu Sans Mono"
		readonly property int fs: 12
		readonly property color good: "#00ff00"
		readonly property color degraded: "#ffff00"
		readonly property color bad: "#ff0000"
		readonly property color txt: "#ffffff"
		property string load: "0.00"
		property string disk: "?"
		property string disks: ""
		property string mem: "?"
		property string clock: ""

		HoverHandler { onHoveredChanged: hovered ? root.barPeekNow() : root.barLeave() }
		// right-click on empty bar space → bar menu (so you can switch style back)
		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.RightButton
			onClicked: root.barMenuVisible = !root.barMenuVisible
		}

		Timer {
			interval: 1000; running: i3Layout.visible; repeat: true; triggeredOnStart: true
			onTriggered: i3Layout.clock = Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss")
		}
		Timer {
			interval: 5000; running: i3Layout.visible || memStatNotch.visible; repeat: true; triggeredOnStart: true
			onTriggered: if (!i3SysProc.running) i3SysProc.running = true
		}
		Process {
			id: i3SysProc
			command: ["sh", "-c", "read a b c r < /proc/loadavg; echo $a; "
				+ "df -P -x vfat 2>/dev/null | awk 'NR>1 && $1 ~ \"^/dev/\" && !s[$1]++ {u+=$3; f+=$4} END {printf \"%d%%\\n\", u*100/(u+f)}'; "
				+ "free -b | awk '/^Mem:/{printf \"%d%%\\n\", ($2-$7)*100/$2}'" + "; df -B1 -P -x vfat 2>/dev/null | awk 'NR>1 && $1 ~ /^\\/dev\\// && !seen[$1]++ { n = split($6, a, \"/\"); nm = ($6 == \"/\") ? \"/\" : a[n]; printf \"%s %.0f/%.0fG  \", nm, $3/1073741824, $2/1073741824 } END { print \"\" }'"]
			stdout: StdioCollector {
				onStreamFinished: {
					var l = this.text.trim().split("\n")
					if (l.length >= 3) { i3Layout.load = l[0]; i3Layout.disk = l[1]; i3Layout.mem = l[2]; i3Layout.disks = l.length > 3 ? l[3].trim() : '' }
				}
			}
		}

		// ── workspaces: always 1-10 (+ any higher ones that exist); empty ones dimmed ──
		Row {
			id: i3Left
			x: 0
			height: parent.height
			spacing: 0
			I3Block {
				sep: false
				visible: false   // launcher icon hidden — use the keybind
				label: "󱄅"
				fontFamily: "JetBrainsMono Nerd Font"
				onLeftClick: root.toggleLauncherTab(0)
				onRightClick: root.toggleLauncherTab(1)
			}
		Row {
			id: i3Ws
			anchors.verticalCenter: parent.verticalCenter
			spacing: 1
			Repeater {
				model: {
					var byId = {}
					var v = Hyprland.workspaces.values
					for (var i = 0; i < v.length; i++) if (v[i].id > 0) byId[v[i].id] = v[i]
					var a = []
					for (var n = 1; n <= 10; n++) a.push({ id: n, ws: byId[n] || null })
					for (var k in byId) if (byId[k].id > 10) a.push({ id: byId[k].id, ws: byId[k] })
					a.sort(function(x, y) { return x.id - y.id })
					return a
				}
				delegate: Rectangle {
					id: i3wsBtn
					required property var modelData
					readonly property var ws: modelData.ws
					readonly property bool focusedWs: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id === modelData.id : false
					readonly property bool urgentWs: ws ? ws.urgent === true : false
					readonly property bool activeWs: ws ? ws.active === true : false
					readonly property bool emptyWs: !modelData.ws && !focusedWs
					height: i3Layout.height - 2
					width: Math.max(height, i3wsLabel.implicitWidth + 6)
					color: urgentWs ? "#900000" : focusedWs ? "#285577" : activeWs ? "#5f676a" : "#222222"
					border.width: 1
					border.color: urgentWs ? "#2f343a" : focusedWs ? "#4c7899" : "#333333"
					Text {
						id: i3wsLabel
						anchors.centerIn: parent
						text: String(i3wsBtn.modelData.id)
						color: i3wsBtn.focusedWs || i3wsBtn.urgentWs || i3wsBtn.activeWs ? "#ffffff" : i3wsBtn.emptyWs ? "#555555" : "#888888"
						font.family: "JetBrainsMono Nerd Font"
						font.pixelSize: i3Layout.fs
					}
					MouseArea {
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						acceptedButtons: Qt.LeftButton | Qt.RightButton
						onClicked: function(mouse) {
							if (mouse.button === Qt.RightButton) root.toggleWorkspaceOverview()
							else Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + i3wsBtn.modelData.id + " })"])
						}
						onWheel: function(wheel) {
							root.wsScroll(wheel.angleDelta.y > 0 ? -1 : 1)
						}
					}
				}
			}
		}

		}

		// ── status line ──
		Row {
			id: i3Status
			anchors.right: parent.right
			anchors.rightMargin: 4
			anchors.verticalCenter: parent.verticalCenter
			height: parent.height
			spacing: 0

			I3Block {
				visible: bar.mediaText !== ""
				sep: false
				label: (bar.mediaClass === "playing" ? "♪ " : "❚❚ ") + (bar.mediaText.length > 40 ? bar.mediaText.substring(0, 39) + "…" : bar.mediaText)
				onHoveredChanged: {   // i3MediaHook
					bar.mediaNotchHover = hovered
					if (hovered) { bar.musicAnchorX = mapToItem(null, width / 2, 0).x; root.musicAnchorX = bar.musicAnchorX }
					if ((bar.mediaNotchHover || bar.musicCardHover) && bar.mediaText !== "") { musicCardCloseTimer.stop(); bar.musicCardOpen = true }
					else musicCardCloseTimer.restart()
				}
				onLeftClick: if (!mediaPlayPauseProc.running) mediaPlayPauseProc.running = true
				onRightClick: { root.musicAnchorX = root.i3PopCenter; root.toggleMusic() }   // open right under this block
				onMiddleClick: if (!mediaNextProc.running) mediaNextProc.running = true
				onScrolled: function(up) {
					if (up) { if (!mediaNextProc.running) mediaNextProc.running = true }
					else if (!mediaPrevProc.running) mediaPrevProc.running = true
				}
			}
			I3Block {
				sep: bar.mediaText !== ""
				label: root.pomoActive ? "POMO " + root.pomoText : "POMO"
				tint: root.pomoActive ? (root.pomoRunning ? i3Layout.good : i3Layout.degraded) : "#888888"
				onLeftClick: root.togglePomodoro()
				onRightClick: root.pomoStartPause()
				onMiddleClick: root.pomoReset()
				onScrolled: function(up) { if (!root.pomoRunning) root.pomoAdjust(root.pomoPhase, up ? 1 : -1) }
			}
			I3Block {
				visible: root.jarvisEnabled
				label: "JARVIS"
				tint: !root.jarvisOnline ? "#888888" : root.jarvisCritical ? i3Layout.bad : i3Layout.good
				onLeftClick: root.toggleJarvis()
				onRightClick: root.toggleJarvisTimeline()
				onMiddleClick: root.jarvisOpenDashboard()
			}
			I3Block {   // REC: red + time = screen recording · grey = idle
				label: root.recording ? "REC " + root.recElapsedText : "REC"
				tint: root.recording ? i3Layout.bad : "#888888"
				onLeftClick: root.recording ? root.stopRecording() : root.toggleRecordMenu()
			}
			I3Block {
				visible: !root.ethConnected
				label: bar.wifiConnected ? "W: on" : "W: off"
				tint: bar.wifiConnected ? i3Layout.good : i3Layout.bad
				onLeftClick: root.toggleWifi()
				onRightClick: root.toggleBluetooth()
			}
			I3Block {
				visible: bar.btConnected
				label: bar.btConnected ? "BT: on" : "BT: off"
				tint: bar.btConnected ? i3Layout.good : "#888888"
				onLeftClick: root.toggleBluetooth()
			}
			I3Block {
				visible: root.ethConnected
				label: root.ethConnected ? "E: on" : "E: off"
				tint: root.ethConnected ? i3Layout.good : i3Layout.bad
				onLeftClick: root.toggleWifi()
			}
			I3Block {   // live internet speed (netmon) — click for per-app / per-site usage
				onLeftClick: root.toggleNetPanel()
				label: "NET ↓" + root.fmtRate((root.netLive || {}).down) + " ↑" + root.fmtRate((root.netLive || {}).up)
			}
			I3Block { onLeftClick: root.toggleDiskPanel(); label: "DISK " + i3Layout.disk }   // all drives together
			I3Block {
				onLeftClick: bar.sysMeterOpen = !bar.sysMeterOpen
				label: "CPU " + bar.cpuPct + "%"   // colour = temperature (white / yellow ≥72° / red ≥85°)
				tint: bar.cpuTemp >= 85 ? i3Layout.bad : bar.cpuTemp >= 72 ? i3Layout.degraded : i3Layout.txt
			}
			I3Block { onLeftClick: root.toggleMemPanel(); label: "MEM " + i3Layout.mem }
			I3Block {
				label: bar.volumeMuted ? "VOL mute" : "VOL " + bar.volumePercent + "%"
				tint: bar.volumeMuted ? i3Layout.degraded : i3Layout.txt
				onLeftClick: root.toggleEq()
				onRightClick: if (!volumeToggleProc.running) volumeToggleProc.running = true
				onScrolled: function(up) { bar.adjustVolume(up ? 5 : -5) }
			}
			I3Block {
				label: bar.batteryPercent >= 99 ? "FULL" : (bar.batteryCharging ? "CHR " : "BAT ") + bar.batteryPercent + "%"
				tint: bar.batteryCharging ? i3Layout.good
					: bar.batteryClass === "critical" || bar.batteryPercent <= 10 ? i3Layout.bad
					: bar.batteryClass === "warning" || bar.batteryPercent <= 25 ? i3Layout.degraded : i3Layout.txt
				onLeftClick: root.toggleScreenTime()
				onRightClick: root.toggleHeadphonePanel()
			}
			I3Block {
				label: i3Layout.clock
				onLeftClick: root.toggleCalendar()
				onRightClick: root.toggleClockPanel()
			}
			// tray
			Row {
				visible: SystemTray.items.values.length > 0
				anchors.verticalCenter: parent.verticalCenter
				leftPadding: 8
				rightPadding: 4
				spacing: 4
				Repeater {
					model: SystemTray.items
					delegate: Item {
						id: i3tray
						required property var modelData
						width: 16; height: 16
						anchors.verticalCenter: parent ? parent.verticalCenter : undefined
						Image {
							anchors.fill: parent
							source: i3tray.modelData.icon
							sourceSize.width: 32; sourceSize.height: 32
							smooth: true
						}
						MouseArea {
							anchors.fill: parent
							acceptedButtons: Qt.LeftButton | Qt.RightButton
							cursorShape: Qt.PointingHandCursor
							onClicked: function(mouse) {
								var m = i3tray.modelData
								if (mouse.button === Qt.LeftButton && !m.onlyMenu) { m.activate(); return }
								if (m.hasMenu) {
									var p = i3tray.mapToItem(null, 0, i3tray.height)
									m.display(bar, p.x, p.y)
								}
							}
						}
					}
				}
			}
			I3Block {
				label: "NOTE"
				tint: root.notesVisible ? "#ffff00" : "#ffffff"
				onLeftClick: root.toggleNotes()
			}
			I3Block {
				label: "CLIP"
				onLeftClick: root.toggleClipboard()
				onRightClick: root.toggleNotes()
			}
			I3Block {
				label: "DASH"
				onLeftClick: root.toggleDashboard()
				onRightClick: root.toggleNotifCenter()
			}
			I3Block {
				label: "≡"
				onLeftClick: root.barMenuVisible = !root.barMenuVisible
				onRightClick: root.nextTheme()
			}
		}
	}

	component I3Block: Item {
		id: blk
		HoverHandler { id: blkHH }
		property string label: ""
		property color tint: "#ffffff"
		signal leftClick()
		signal rightClick()
		signal middleClick()
		signal scrolled(bool up)
		property bool sep: true
		property alias hovered: blkHH.hovered
		property string fontFamily: "DejaVu Sans Mono"
		width: visible ? blkText.implicitWidth + 10 : 0
		height: parent ? parent.height : 20
		Rectangle {
			// i3bar separator
			visible: blk.sep
			x: 0
			width: 1
			height: parent.height - 8
			anchors.verticalCenter: parent.verticalCenter
			color: "#666666"
		}
		Text {
			id: blkText
			anchors.centerIn: parent
			text: blk.label
			color: blk.tint
			font.family: blk.fontFamily
			font.pixelSize: 12
		}
		MouseArea {
			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor
			acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
			onClicked: function(mouse) {
				root.i3PopCenter = bar.anchorOf(blk)   // i3align
				if (mouse.button === Qt.RightButton) blk.rightClick()
				else if (mouse.button === Qt.MiddleButton) blk.middleClick()
				else blk.leftClick()
			}
			onWheel: function(wheel) { blk.scrolled(wheel.angleDelta.y > 0) }
		}
	}
	// ── end i3status look ──

		// system meter (qs-update: sys-meter) ───────────────
		readonly property string metricsScript: Quickshell.env("HOME") + "/.config/quickshell/assets/metrics.py"
		Timer { interval: bar.sysMeterOpen ? 1000 : 4000; running: true; repeat: true; triggeredOnStart: true
			onTriggered: if (!metricsProc.running) metricsProc.running = true }
		Process {
			id: metricsProc
			command: bar.sysMeterOpen
				? ["python3", bar.metricsScript, "detail"]
				: ["python3", bar.metricsScript]
			stdout: StdioCollector {
				onStreamFinished: {
					try {
						var o = JSON.parse(this.text)
						bar.cpuPct = o.cpu_pct; bar.cpuTemp = o.cpu_temp
						bar.gpuPct = o.gpu_pct; bar.gpuTemp = o.gpu_temp
						bar.vramUsed = o.vram_used || 0; bar.vramTotal = o.vram_total || 0
						bar.sysCores = o.cores || []; bar.sysProcs = o.procs || []
					} catch (e) {}
				}
			}
		}
		PopupWindow {
			id: sysMeter
			anchor.window: bar
			anchor.rect: bar.vertical
				? Qt.rect(bar.barPosition === "left" ? bar.width + 8 : -(implicitWidth + 8),
					Math.max(8, Math.min(bar.height - implicitHeight - 8, Math.round(root.i3PopCenter - implicitHeight / 2))), 1, 1)
				: Qt.rect(Math.round(root.i3PopCenter - 150), bar.barPosition === "top" ? bar.height + 8 : -(implicitHeight + 8), 1, 1)
			implicitWidth: 300
			implicitHeight: 320
			visible: bar.sysMeterOpen
			color: "transparent"
			HoverHandler { id: smHH }
			Connections { target: smHH; function onHoveredChanged() { if (!smHH.hovered && bar.sysMeterOpen) smClose.restart() } }
			Timer { id: smClose; interval: 400; onTriggered: if (!smHH.hovered) bar.sysMeterOpen = false }
			function col(t) { return t >= 85 ? "#f38ba8" : t >= 72 ? "#f9e2af" : "#a6e3a1" }

			Rectangle {
				anchors.fill: parent
				radius: 18
				color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.98)
				border.width: 1
				border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.40)
				Column {
					anchors.fill: parent
					anchors.margins: 16
					spacing: 12
					Text { text: "System"; color: root.walColor5; font.pixelSize: 14; font.bold: true; font.family: "JetBrainsMono Nerd Font" }

					// CPU + GPU stat rows
					Repeater {
						model: [{ ic: "", nm: "CPU", t: bar.cpuTemp, p: bar.cpuPct },
								{ ic: "󰒢", nm: "GPU", t: bar.gpuTemp, p: bar.gpuPct }]
						delegate: Item {
							required property var modelData
							width: parent.width; height: 34
							Text { id: ic; anchors.verticalCenter: parent.verticalCenter; text: modelData.ic + "  " + modelData.nm
								color: root.walForeground; font.pixelSize: 12; font.family: "JetBrainsMono Nerd Font"; width: 60 }
							Text { anchors.verticalCenter: parent.verticalCenter; anchors.right: parent.right
								text: modelData.t + "°C  ·  " + modelData.p + "%"
								color: sysMeter.col(modelData.t); font.pixelSize: 12; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
							Rectangle { anchors.left: ic.right; anchors.leftMargin: 8; anchors.right: parent.right; anchors.rightMargin: 96
								anchors.verticalCenter: parent.verticalCenter; height: 6; radius: 3; color: root.card(0.5)
								Rectangle { width: parent.width * Math.min(1, modelData.p / 100); height: parent.height; radius: 3; color: root.walColor2 } }
						}
					}
					Text { text: "VRAM  " + bar.vramUsed + " / " + bar.vramTotal + " MiB"
						color: root.walColor8; font.pixelSize: 10; font.family: "JetBrainsMono Nerd Font" }

					// per-core bars
					Row {
						spacing: 3
						Repeater { model: bar.sysCores
							delegate: Rectangle { required property var modelData; width: 14; height: 34; radius: 3
								color: root.card(0.4); anchors.bottom: parent ? parent.bottom : undefined
								Rectangle { anchors.bottom: parent.bottom; width: parent.width; radius: 3
									height: Math.max(2, parent.height * Math.min(1, modelData / 100))
									color: modelData >= 80 ? "#f38ba8" : modelData >= 50 ? "#f9e2af" : root.walColor13 } } }
					}

					// top processes
					Column {
						width: parent.width; spacing: 3
						Repeater { model: bar.sysProcs.slice(0, 5)
							delegate: Item { required property var modelData; width: parent.width; height: 15
								Text { anchors.left: parent.left; text: modelData.name; color: root.walForeground
									font.pixelSize: 10; font.family: "JetBrainsMono Nerd Font"; elide: Text.ElideRight; width: parent.width - 48 }
								Text { anchors.right: parent.right; text: Math.round(modelData.cpu) + "%"; color: root.walColor8
									font.pixelSize: 10; font.family: "JetBrainsMono Nerd Font" } } }
					}
				}
			}
		}
		// end system meter ───────────────

		// any shell panel opening closes the bar's own little popups (cpu meter, extras)
		// (and the other way round: opening one of those closes the shell panels) — only one thing open at a time
		readonly property string openPanels: root.popupFlags.filter(function(f) { return !!root[f] }).join(",")
		onOpenPanelsChanged: if (openPanels !== "") { bar.sysMeterOpen = false; bar.extrasOpen = false }
		function closeShellPanels() { root.popupFlags.forEach(function(f) { if (root[f]) root[f] = false }) }
		onSysMeterOpenChanged: if (sysMeterOpen) { bar.extrasOpen = false; bar.closeShellPanels(); if (!metricsProc.running) metricsProc.running = true }
		onExtrasOpenChanged: if (extrasOpen) { bar.sysMeterOpen = false; bar.closeShellPanels() }

		// ── extras popup: right-click the clipboard icon (non-i3 styles get what the i3 blocks show) ──
		property bool extrasOpen: false
		property real extrasX: 0
		property real extrasY: 0
		function extrasAction(k) {
			if (k === "cpu") { root.i3PopCenter = bar.vertical ? bar.extrasY : bar.extrasX; bar.extrasOpen = false; bar.sysMeterOpen = true }
			else if (k === "mem") { bar.extrasOpen = false; root.toggleMemPanel() }
			else if (k === "disk") { bar.extrasOpen = false; root.toggleDiskPanel() }
		}
		Timer {   // memory / disk numbers come from the i3 status helper — refresh them while the popup is open
			interval: 5000; running: bar.extrasOpen; repeat: true; triggeredOnStart: true
			onTriggered: if (!i3SysProc.running) i3SysProc.running = true
		}
		PopupWindow {
			id: extrasPop
			anchor.window: bar
			anchor.rect: bar.vertical
				? Qt.rect(bar.barPosition === "left" ? bar.width + 8 : -(implicitWidth + 8),
					Math.max(8, Math.min(bar.height - implicitHeight - 8, Math.round(bar.extrasY - implicitHeight / 2))), 1, 1)
				: Qt.rect(Math.round(bar.extrasX - 130), bar.barPosition === "top" ? bar.height + 8 : -(implicitHeight + 8), 1, 1)
			implicitWidth: 260
			implicitHeight: exCol.implicitHeight + 24
			visible: bar.extrasOpen
			color: "transparent"
			HoverHandler { id: exHH }
			Connections { target: exHH; function onHoveredChanged() { if (!exHH.hovered && bar.extrasOpen) exClose.restart(); else exClose.stop() } }
			Timer { id: exClose; interval: 500; onTriggered: if (!exHH.hovered) bar.extrasOpen = false }
			Rectangle {
				anchors.fill: parent
				radius: 16
				color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.98)
				border.width: 1
				border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.40)
				Column {
					id: exCol
					anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
					spacing: 2
					Repeater {
						model: {
							var t = bar.cpuTemp
							return [
								{ k: "cpu", ic: "󰻠", nm: "CPU", v: bar.cpuPct + "%  ·  " + t + "°C", c: t >= 85 ? "#f38ba8" : t >= 72 ? "#f9e2af" : "#a6e3a1" },
								{ k: "mem", ic: "󰍛", nm: "Memory", v: i3Layout.mem + " used", c: root.walForeground },
								{ k: "disk", ic: "󰋊", nm: "Disk", v: i3Layout.disk + " used", c: root.walForeground }
							]
						}
						delegate: Rectangle {
							required property var modelData
							width: exCol.width
							height: 30
							radius: 8
							color: rowMA.containsMouse ? root.hover(0.08) : "transparent"
							Text { anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
								text: modelData.ic + "  " + modelData.nm; color: root.walForeground
								font.pixelSize: 12; font.family: "JetBrainsMono Nerd Font" }
							Text { anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
								text: modelData.v; color: modelData.c
								font.pixelSize: 12; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
							MouseArea { id: rowMA; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
								onClicked: bar.extrasAction(modelData.k) }
						}
					}
				}
			}
		}
		// end extras popup ───────────────

		Connections {
			target: mediaMA
			function onContainsMouseChanged() {
				bar.mediaNotchHover = mediaMA.containsMouse
				if (mediaMA.containsMouse) {
					bar.musicAnchorX = mediaNotch.mapToItem(null, mediaNotch.width / 2, 0).x
					bar.musicAnchorY = mediaNotch.mapToItem(null, 0, mediaNotch.height / 2).y
				}
				if ((bar.mediaNotchHover || bar.musicCardHover) && bar.mediaText !== "") { musicCardCloseTimer.stop(); bar.musicCardOpen = true }
				else musicCardCloseTimer.restart()
			}
		}
		Timer { id: musicCardCloseTimer; interval: 220; onTriggered: if (!bar.mediaNotchHover && !bar.musicCardHover) bar.musicCardOpen = false }
		PopupWindow {
			id: musicCard
			anchor.window: bar
			anchor.rect: bar.vertical
				? Qt.rect(bar.barPosition === "left" ? bar.width + 8 : -(implicitWidth + 8),
					Math.max(8, Math.min(bar.height - implicitHeight - 8, Math.round(bar.musicAnchorY - implicitHeight / 2))), 1, 1)
				: Qt.rect(Math.round(bar.musicAnchorX - 180), bar.barPosition === "top" ? bar.height + 8 : -136, 1, 1)
			implicitWidth: 360
			implicitHeight: 128
			visible: bar.musicCardOpen && bar.mediaText !== "" && !root.musicVisible
			color: "transparent"
			function fmt(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2) }
			HoverHandler {
				onHoveredChanged: {
					bar.musicCardHover = hovered
					if ((bar.mediaNotchHover || bar.musicCardHover) && bar.mediaText !== "") { musicCardCloseTimer.stop(); bar.musicCardOpen = true }
					else musicCardCloseTimer.restart()
				}
			}
			Rectangle {
				anchors.fill: parent
				radius: 20
				color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.98)
				border.width: 1
				border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.40)
				Row {
					anchors.fill: parent
					anchors.margins: 16
					spacing: 14
					Rectangle {
						width: 96; height: 96; radius: 14; clip: true
						anchors.verticalCenter: parent.verticalCenter
						color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.18)
						Image {
							id: artImg
							anchors.fill: parent
							source: bar.mediaArt
							fillMode: Image.PreserveAspectCrop
							asynchronous: true; cache: true
							visible: bar.mediaArt !== "" && status === Image.Ready
						}
						Text {
							anchors.centerIn: parent
							visible: !artImg.visible
							text: "󰎈"
							color: root.walColor5
							font.pixelSize: 34
							font.family: "JetBrainsMono Nerd Font"
						}
					}
					Column {
						anchors.verticalCenter: parent.verticalCenter
						width: parent.width - 96 - 14
						spacing: 7
						Text {
							width: parent.width
							text: bar._pendingTitle !== "" ? bar._pendingTitle : "Nothing playing"
							elide: Text.ElideRight
							color: root.walForeground; font.pixelSize: 14; font.bold: true
							font.family: "JetBrainsMono Nerd Font"
						}
						Text {
							width: parent.width
							text: bar._pendingArtist
							elide: Text.ElideRight
							color: root.walColor8; font.pixelSize: 11
							font.family: "JetBrainsMono Nerd Font"
							visible: bar._pendingArtist !== ""
						}
						Item {
							width: parent.width; height: 20
							Rectangle {
								id: pTrack
								width: parent.width; height: 4; radius: 2
								anchors.top: parent.top
								color: root.card(0.5)
								Rectangle {
									width: bar.mediaLength > 0 ? parent.width * (bar.mediaPosition / bar.mediaLength) : 0
									height: parent.height; radius: 2
									color: root.walColor2
									Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.Linear } }
								}
							}
							Text {
								anchors.left: parent.left; anchors.top: pTrack.bottom; anchors.topMargin: 4
								text: musicCard.fmt(bar.mediaPosition); color: root.walColor8; font.pixelSize: 9
								font.family: "JetBrainsMono Nerd Font"
							}
							Text {
								anchors.right: parent.right; anchors.top: pTrack.bottom; anchors.topMargin: 4
								text: musicCard.fmt(bar.mediaLength); color: root.walColor8; font.pixelSize: 9
								font.family: "JetBrainsMono Nerd Font"
							}
						}
						Row {
							anchors.horizontalCenter: parent.horizontalCenter
							spacing: 18
							Item {
								width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter
								Text { anchors.centerIn: parent; text: "󰒮"; color: prevMa.containsMouse ? root.walColor5 : root.walForeground
									font.pixelSize: 18; font.family: "JetBrainsMono Nerd Font" }
								MouseArea { id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
									onClicked: if (!mediaPrevProc.running) mediaPrevProc.running = true }
							}
							Rectangle {
								width: 32; height: 32; radius: 16
								anchors.verticalCenter: parent.verticalCenter
								color: playMa.containsMouse ? root.hover(0.30) : root.hover(0.20)
								Text { anchors.centerIn: parent; text: bar.mediaClass === "playing" ? "󰏤" : "󰐊"
									color: root.walColor5; font.pixelSize: 16; font.family: "JetBrainsMono Nerd Font" }
								MouseArea { id: playMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
									onClicked: if (!mediaPlayPauseProc.running) mediaPlayPauseProc.running = true }
							}
							Item {
								width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter
								Text { anchors.centerIn: parent; text: "󰒭"; color: nextMa.containsMouse ? root.walColor5 : root.walForeground
									font.pixelSize: 18; font.family: "JetBrainsMono Nerd Font" }
								MouseArea { id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
									onClicked: if (!mediaNextProc.running) mediaNextProc.running = true }
							}
						}
					}
				}
			}
		}
	Item {
		anchors.fill: parent
		anchors.topMargin: bar.floatGap
		anchors.bottomMargin: bar.floatGap
		anchors.leftMargin: bar.floatSide
		anchors.rightMargin: bar.floatSide
		visible: (bar.style !== "i3" && bar.style !== "xp") || bar.vertical
		HoverHandler {
			// auto-hide: keep the bar out while the pointer is on it
			onHoveredChanged: hovered ? root.barPeekNow() : root.barLeave()
		}
		
		// Floating style: one box behind each side of the bar
		Rectangle {
			visible: bar.style === "floating" && !bar.vertical && leftSection.width > 0
			x: leftSection.x - 8
			y: 2
			width: leftSection.width * leftSection.scale + 16
			height: parent.height - 4
			radius: 10
			color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.88)
			border.width: 1
			border.color: Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, root.lightMode ? 0.14 : 0.08)
		}
		Rectangle {
			visible: bar.style === "floating" && !bar.vertical && rightSection.width > 0
			x: rightSection.x + rightSection.width * (1 - rightSection.scale) - 8
			y: 2
			width: rightSection.width * rightSection.scale + 16
			height: parent.height - 4
			radius: 10
			color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.88)
			border.width: 1
			border.color: Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, root.lightMode ? 0.14 : 0.08)
		}
		Rectangle {
			visible: bar.style === "floating" && !bar.vertical && centerSection.width > 0
			x: centerSection.x + centerSection.width * (1 - centerSection.scale) / 2 - 8
			y: 2
			width: centerSection.width * centerSection.scale + 16
			height: parent.height - 4
			radius: 10
			color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.88)
			border.width: 1
			border.color: Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, root.lightMode ? 0.14 : 0.08)
		}
		Grid {
			id: leftSection
			x: bar.vertical ? (parent.width - width) / 2 : bar.endInset
			y: bar.vertical ? bar.endInset : (parent.height - height) / 2
			columns: bar.vertical ? 1 : 999
			flow: bar.vertical ? Grid.TopToBottom : Grid.LeftToRight
			horizontalItemAlignment: Grid.AlignHCenter
			verticalItemAlignment: Grid.AlignVCenter
			scale: bar.sectionScale
			transformOrigin: bar.vertical ? Item.Top : Item.Left
			spacing: bar.secGap
Notch {
    id: workspacesNotch
    // always 1-5, plus the focused one and any occupied workspace above that, sorted numerically
    readonly property var wsIds: {
        var ids = {}
        for (var n = 1; n <= 5; n++) ids[n] = true
        var f = Hyprland.focusedWorkspace
        if (f && f.id > 0) ids[f.id] = true
        var v = Hyprland.workspaces.values
        for (var i = 0; i < v.length; i++) if (v[i].id > 0) ids[v[i].id] = true
        var a = []
        for (var k in ids) a.push(parseInt(k))
        a.sort(function(x, y) { return x - y })
        return a
    }
    // workspace label: 1-5 as I-V, then VI, VII ... (digits beyond X)
    function wsLabel(n) {
        if (n < 1 || n > 10) return String(n)
        var r = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
        return r[n - 1]
    }
    natWidth: wsIds.length > 0 ? wsContainer.width + 1 : 0
    vert: Component {
        Column {
            spacing: 3
            Repeater {
                model: workspacesNotch.wsIds
                Rectangle {
                    id: vws
                    required property var modelData
                    readonly property int wsId: modelData
                    readonly property bool isActive: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id === wsId : false
                    readonly property bool hasWindows: {
                        var vals = Hyprland.workspaces.values
                        for (var i = 0; i < vals.length; i++) if (vals[i].id === wsId) return true
                        return false
                    }
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 18
                    height: 18
                    radius: 9
                    color: vwsMa.containsMouse ? Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.3) : "transparent"
                    Behavior on color { ColorAnimation { duration: 200 } }
                    Text {
                        anchors.centerIn: parent
                        text: workspacesNotch.wsLabel(vws.wsId)
                        color: vws.isActive ? root.walColor13 : vws.hasWindows ? root.walForeground
                            : Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, 0.35)
                        font.pixelSize: 10
                        font.bold: true
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: vwsMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: function(mouse) {
                            if (mouse.button === Qt.RightButton) root.toggleWorkspaceOverview()
                            else Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + vws.wsId + " })"])
                        }
                        onWheel: function(wheel) {
                            root.wsScroll(wheel.angleDelta.y > 0 ? -1 : 1)
                        }
                    }
                }
            }
        }
    }
    Behavior on natWidth {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
    }
    Item {
        anchors.fill: parent
        Item {
            id: wsContainer
            anchors.centerIn: parent
            width: wsRow.implicitWidth
            height: 18

            Row {
                id: wsRow
                anchors.centerIn: parent
                spacing: 2

                Repeater {
                    id: wsRepeater
                    model: workspacesNotch.wsIds

                    Item {
                        id: wsDelegate
                        required property var modelData
                        readonly property int wsId: modelData
                        readonly property bool isActive: Hyprland.focusedWorkspace
                            ? Hyprland.focusedWorkspace.id === wsId
                            : false
                        readonly property bool hasWindows: {
                            var found = false
                            var vals = Hyprland.workspaces.values
                            for (var i = 0; i < vals.length; i++) {
                                if (vals[i].id === wsId) { found = true; break }
                            }
                            return found
                        }

                        width: Math.max(wsText.implicitWidth + 8, 18)
                        height: 18
                        z: 1

                        Rectangle {
                            anchors.fill: parent
                            radius: 9
                            color: wsMa.containsMouse && !wsDelegate.isActive
                                ? Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.3)
                                : "transparent"
                            antialiasing: true
                            Behavior on color {
                                ColorAnimation { duration: 200; easing.type: Easing.OutCubic }
                            }
                        }

                        Text {
                            id: wsText
                            anchors.centerIn: parent
                            text: workspacesNotch.wsLabel(wsDelegate.wsId)
                            color: wsDelegate.isActive
                                ? root.walColor13
                                : wsDelegate.hasWindows
                                    ? root.walForeground
                                    : Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, 0.35)
                            font.pixelSize: 12
                            font.bold: true
                            font.family: "JetBrainsMono Nerd Font"
                            Behavior on color {
                                ColorAnimation { duration: 200; easing.type: Easing.OutCubic }
                            }
                        }

						MouseArea {
						  id: wsMa
						  anchors.fill: parent
						  hoverEnabled: true
						  cursorShape: Qt.PointingHandCursor
						  acceptedButtons: Qt.LeftButton | Qt.RightButton
						 onClicked: function(mouse) {
						     if (mouse.button === Qt.RightButton) root.toggleWorkspaceOverview()
						     else Quickshell.execDetached([
						      "hyprctl", "dispatch",
						      "hl.dsp.focus({ workspace = " + wsDelegate.wsId + " })"
						  ])
						 }
							onWheel: function(wheel) {
							  root.wsScroll(wheel.angleDelta.y > 0 ? -1 : 1)
							}
						}
                    }
                }
            }
        }
    }
}
		}
		Notch {
			id: mediaNotch
			x: bar.vertical ? (parent.width - width) / 2
				: leftSection.x + leftSection.width * leftSection.scale
					+ (bar.segmented ? 2 * bar.segPad + bar.segGap - bar.mediaPad : bar.secGap + 4)
			y: bar.vertical ? bar.mediaY - height * (1 - bar.sectionScale) / 2 : 0
			sep: false
			pill: true
			vertPad: 6
			scale: bar.sectionScale
            		natWidth: bar.mediaText !== "" ? mediaContent.width + bar.pad + 14 : 0
			vert: Component {
				Column {
					spacing: 3
					Text {
						anchors.horizontalCenter: parent.horizontalCenter
						text: "󰎈"
						color: root.walColor5
						font.pixelSize: 15
						font.family: "JetBrainsMono Nerd Font"
						scale: bar.mediaClass === "playing" ? 1 + ((bar.cavaValues[0] || 0) + (bar.cavaValues[1] || 0)) * 0.12 : 1
						Behavior on scale { NumberAnimation { duration: 90 } }
					}
					Text {
						anchors.horizontalCenter: parent.horizontalCenter
						text: bar.mediaClass === "playing" ? "󰏤" : "󰐊"
						color: root.walColor8
						font.pixelSize: 10
						font.family: "JetBrainsMono Nerd Font"
					}
				}
			}
            		visible: bar.mediaText !== "" && bar.mediaFits
            		hovered: mediaMA.containsMouse
            		tooltip: bar.mediaText
			Behavior on natWidth { 
				NumberAnimation { 
					duration: 350; 
					easing.type: Easing.OutCubic 
				} 
			}
			Item {
				anchors.fill: parent
				Column {
					id: mediaContent
					anchors.centerIn: parent
					spacing: 2
					Row {
						anchors.horizontalCenter: parent.horizontalCenter
						spacing: 10
						Item {
							width: cavaRow.implicitWidth
							height: 14
							anchors.verticalCenter: parent.verticalCenter
							Row {
								id: cavaRow
								anchors.centerIn: parent
								spacing: 2
								Repeater {
									model: 12
									Rectangle {
										width: 2.5
										height: Math.max(3, bar.cavaValues[index] * 14)
										radius: 1.25
										anchors.verticalCenter: parent.verticalCenter
										color: bar.cavaBarColors[index % bar.cavaBarColors.length]
										antialiasing: true
										Behavior on height { 
											NumberAnimation { 
												duration: 60; 
												easing.type: Easing.OutQuad 
											} 
										}
									}
								}
							}
						}
					Text {
					  id: mediaLabel
					  anchors.verticalCenter: parent.verticalCenter
					  text: bar.mediaText
					  color: root.walColor13
					  font.pixelSize: 10
					  font.bold: true
					  font.family: "JetBrainsMono Nerd Font"
					  opacity: 1.0
					  Behavior on opacity {
					      NumberAnimation {
					          duration: 300;
					          easing.type: Easing.OutCubic
					      }
					  }
					}
									}
					Rectangle {
						width: 200
						height: 3
						radius: 1.5
						color: root.card(0.4)
						visible: bar.mediaLength > 0
						Rectangle {
							width: bar.mediaLength > 0 ? parent.width * (bar.mediaPosition / bar.mediaLength) : 0
							height: parent.height
							radius: 1.5
							color: root.walColor2
							Behavior on width {
								NumberAnimation {
									duration: 200
									easing.type: Easing.Linear
								}
							}
						}
					}

					}
				}
								MouseArea {
				id: mediaMA
                		anchors.fill: parent
                		hoverEnabled: true
                		cursorShape: Qt.PointingHandCursor
                		acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                		onClicked: function(mouse) {
					if (mouse.button === Qt.RightButton)
                        		root.toggleMusic()
                    			else if (mouse.button === Qt.MiddleButton) {
						if (!mediaNextProc.running) mediaNextProc.running = true
					} else {
						if (!mediaPlayPauseProc.running) mediaPlayPauseProc.running = true
					}
				}
				onWheel: function(wheel) {
					if (wheel.angleDelta.y > 0) {
						if (!mediaNextProc.running) mediaNextProc.running = true
					} else {
						if (!mediaPrevProc.running) mediaPrevProc.running = true
					}
				}
			}
			}

		// ── center: launcher icon + clock/date ──
		Grid {
			id: centerSection
			x: (parent.width - width) / 2
			y: bar.vertical ? bar.centerSectionY : (parent.height - height) / 2
			columns: bar.vertical ? 1 : 999
			flow: bar.vertical ? Grid.TopToBottom : Grid.LeftToRight
			horizontalItemAlignment: Grid.AlignHCenter
			verticalItemAlignment: Grid.AlignVCenter
			scale: bar.sectionScale
			transformOrigin: bar.vertical ? Item.Top : Item.Center
			spacing: bar.secGap
			Notch {
				natWidth: bar.iconW
				hovered: appsMA.containsMouse
				tooltip: "Apps / Wallpapers"
				Item {
					anchors.fill: parent
					Text {
						anchors.centerIn: parent
						text: "󱄅"
                        			color: root.walColor13
                        			font.pixelSize: 16
                        			font.family: "JetBrainsMono Nerd Font"
					}
				}
				MouseArea {
					id: appsMA
                    			anchors.fill: parent
                    			hoverEnabled: true
                    			cursorShape: Qt.PointingHandCursor
                    			acceptedButtons: Qt.LeftButton | Qt.RightButton
                    			onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton) {
							root.toggleLauncherTab(1)
						} else {
							root.toggleLauncherTab(0)
						}
					}
				}
			}
			Notch {
			  natWidth: clockRow.implicitWidth + (bar.segmented ? 2 * bar.pad : bar.pad)
			 vert: Component {
				 Column {
					 spacing: 0
					 Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(bar.nowTime, "hh"); color: root.walColor5; font.pixelSize: 15; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
					 Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(bar.nowTime, "mm"); color: root.walColor5; font.pixelSize: 15; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
					 Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(bar.nowTime, "AP"); color: Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, 0.7); font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
					 Item { width: 1; height: 4 }
					 Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 16; height: 1; color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.35) }
					 Item { width: 1; height: 4 }
					 Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(bar.nowTime, "d"); color: root.walForeground; font.pixelSize: 11; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
					 Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(bar.nowTime, "MMM"); color: Qt.rgba(root.walForeground.r, root.walForeground.g, root.walForeground.b, 0.7); font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
				 }
			 }
			  hovered: clockMA.containsMouse
			  tooltip: Qt.formatDateTime(new Date(), "dddd, MMMM d, yyyy")
			  Item {
			      anchors.fill: parent
			      Row {
			          id: clockRow
			          anchors.centerIn: parent
			          spacing: 8
			          Text {
			              id: clockLabel
			              anchors.verticalCenter: parent.verticalCenter
			              text: Qt.formatDateTime(new Date(), "hh:mm AP")
			              color: root.walColor5
			              font.pixelSize: 11
			              font.bold: true
			              font.family: "JetBrainsMono Nerd Font"
			          }
			          Rectangle {
			              width: 1
			              height: 14
			              anchors.verticalCenter: parent.verticalCenter
			              color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.3)
			          }
			          Text {
			              id: dateLabel
			              anchors.verticalCenter: parent.verticalCenter
			              text: Qt.formatDateTime(new Date(), "MMM d, ddd")
			              color: root.walColor5
						font.pixelSize: 11
						font.bold: true
						font.family: "JetBrainsMono Nerd Font"
			          }
			      }
			  }
			  MouseArea {
			      id: clockMA
			      anchors.fill: parent
			      hoverEnabled: true
			      cursorShape: Qt.PointingHandCursor
			      acceptedButtons: Qt.LeftButton | Qt.RightButton
			      onClicked: function(mouse) {
			          if (mouse.button === Qt.RightButton) {
			              root.toggleClockPanel()
			          } else {
			              root.toggleCalendar()
			          }
			      }
			  }
			  Timer {
			      interval: 1000
			      running: true
			      repeat: true
			      triggeredOnStart: true
			      onTriggered: {
			          clockLabel.text = Qt.formatDateTime(new Date(), "hh:mm AP")
			          dateLabel.text  = Qt.formatDateTime(new Date(), "MMM d, ddd")
			      }
			  }
			}
		}

		Grid {
			id: rightSection
			x: bar.vertical ? (parent.width - width) / 2 : parent.width - width - bar.endInset
			y: bar.vertical ? parent.height - height - bar.endInset : (parent.height - height) / 2
			columns: bar.vertical ? 1 : 999
			flow: bar.vertical ? Grid.TopToBottom : Grid.LeftToRight
			horizontalItemAlignment: Grid.AlignHCenter
			verticalItemAlignment: Grid.AlignVCenter
			scale: bar.sectionScale
			transformOrigin: bar.vertical ? Item.Bottom : Item.Right
			spacing: bar.secGap
			Notch {
				natWidth: batteryIcon.width + bar.pad
				vert: Component {
					BatteryIcon { extraScale: 0.8 }
				}
				hovered: batteryMA.containsMouse
				tooltip: {
					var t = bar.batteryPercent + "%"
					if (bar.batteryCharging) t += " (Charging)"
					if (bar.batteryTime) t += " - " + bar.batteryTime
					t += " · click: screen time · right-click: headphone"

					return t
				}
				BatteryIcon {
					id: batteryIcon
					anchors.centerIn: parent
				}
				MouseArea {
					id: batteryMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: function(mouse) {
						root.i3PopCenter = bar.anchorOf(batteryMA)
						if (mouse.button === Qt.RightButton) root.toggleHeadphonePanel()
						else root.toggleScreenTime()
					}
				}
			}
			Notch {
				natWidth: volumeDial.width + bar.pad
				vert: Component {
					VolumeDial {}
				}
				hovered: volumeMA.containsMouse
				tooltip: (bar.volumeMuted ? "Muted" : (bar.volumePercent + "%")) + (root.eqEnabled ? " · EQ " + root.eqPreset : "") + " · right-click: equalizer"
				VolumeDial {
					id: volumeDial
					anchors.centerIn: parent
				}
				MouseArea {
					id: volumeMA
                    			anchors.fill: parent
                    			hoverEnabled: true
                    			cursorShape: Qt.PointingHandCursor
                    			acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton) { if (!volumeToggleProc.running) volumeToggleProc.running = true }
						else root.toggleEq()
					}
					onWheel: function(wheel) {
						var delta = wheel.angleDelta.y > 0 ? 5 : -5
						bar.adjustVolume(delta)
					}
				}
			}
			Notch {
				natWidth: networkRow.width + bar.pad
				vert: Component {
					Column {
						spacing: 1
						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							text: root.ethConnected ? "󰈀" : !bar.wifiConnected ? "󰤭" : bar.wifiStrength > 75 ? "󰤨" : bar.wifiStrength > 50 ? "󰤥" : bar.wifiStrength > 25 ? "󰤢" : "󰤟"
							color: root.ethConnected || bar.wifiConnected ? root.walColor2 : root.walColor8
							font.pixelSize: 14
							font.family: "JetBrainsMono Nerd Font"
						}
						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							text: bar.btConnected ? "󰂱" : "󰂲"
							color: bar.btConnected ? root.walColor5 : root.walColor8
							font.pixelSize: 13
							font.family: "JetBrainsMono Nerd Font"
						}
					}
				}
				hovered: networkMA.containsMouse
				tooltip: {
					var t = ""
					if (bar.wifiConnected) t += bar.wifiSSID + " (" + bar.wifiStrength + "%)"
					else t += "Not connected"
					t += "\nBluetooth: " + (bar.btConnected ? bar.btDevices : "Off")
					return t
				}
				Item {
					anchors.fill: parent
					Row {
						id: networkRow
						anchors.centerIn: parent
						spacing: 8
						Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.ethConnected
        text: "󰈀"
        color: root.walColor2
        font.pixelSize: 14
        font.family: "JetBrainsMono Nerd Font"
    }
						Text {
							anchors.verticalCenter: parent.verticalCenter
							text: {
								if (!bar.wifiConnected) return "󰤭"
                                				if (bar.wifiStrength > 75) return "󰤨"
                                				if (bar.wifiStrength > 50) return "󰤥"
                                				if (bar.wifiStrength > 25) return "󰤢"
                                				return "󰤟"
							}
							color: bar.wifiConnected ? root.walColor2 : root.walColor8
                            				font.pixelSize: 14
                            				font.family: "JetBrainsMono Nerd Font"
							Behavior on color { 
								ColorAnimation { 
									duration: 300; 
									easing.type: Easing.OutCubic 
								} 
							}
						}
						Text {
							anchors.verticalCenter: parent.verticalCenter
							text: bar.btConnected ? "󰂱" : "󰂲"
                            				color: bar.btConnected ? root.walColor5 : root.walColor8
                            				font.pixelSize: 13
                            				font.family: "JetBrainsMono Nerd Font"
							Behavior on color { 
								ColorAnimation { 
									duration: 300; 
									easing.type: Easing.OutCubic 
								} 
							}
						}
					}
				}
				MouseArea {
					id: networkMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
					onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton)
						root.toggleBluetooth()
						else if (mouse.button === Qt.MiddleButton)
						root.toggleNetPanel()
						else
						root.toggleWifi()
					}
				}
			}
			Notch {   // CPU % — colour = temperature
				id: cpuStatNotch
				visible: bar.style !== "minimal"
				natWidth: visible ? cpuIcon.implicitWidth + Math.round(bar.pad * 0.6) : 0
				readonly property color tint: bar.cpuTemp >= 85 ? root.walColor1 : bar.cpuTemp >= 72 ? root.walColor4 : root.walColor13
				vert: Component {
					Text { text: "󰻠"; color: cpuStatNotch.tint; font.pixelSize: 14; font.family: "JetBrainsMono Nerd Font" }
				}
				hovered: cpuStatNotchMA.containsMouse
				tooltip: "CPU " + bar.cpuPct + "% · " + bar.cpuTemp + "°C · click: system meter"
				Item {
					anchors.fill: parent
					Text {
						id: cpuIcon
						anchors.centerIn: parent
						text: "󰻠"
						color: cpuStatNotch.tint
						font.pixelSize: 14
						font.family: "JetBrainsMono Nerd Font"
					}
				}
				MouseArea {
					id: cpuStatNotchMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: { root.i3PopCenter = bar.anchorOf(cpuStatNotch); bar.sysMeterOpen = !bar.sysMeterOpen }
				}
			}
			Notch {   // memory used
				id: memStatNotch
				visible: bar.style !== "minimal"
				natWidth: visible ? memIcon.implicitWidth + Math.round(bar.pad * 0.6) : 0
				vert: Component {
					Text { text: "󰍛"; color: root.walColor5; font.pixelSize: 14; font.family: "JetBrainsMono Nerd Font" }
				}
				hovered: memStatNotchMA.containsMouse
				tooltip: "Memory " + i3Layout.mem + " · Disk " + i3Layout.disk + " · click: memory · right-click: drives"
				Item {
					anchors.fill: parent
					Text {
						id: memIcon
						anchors.centerIn: parent
						text: "󰍛"
						color: root.walColor5
						font.pixelSize: 14
						font.family: "JetBrainsMono Nerd Font"
					}
				}
				MouseArea {
					id: memStatNotchMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: function(mouse) {
						root.i3PopCenter = bar.anchorOf(memStatNotch)
						if (mouse.button === Qt.RightButton) root.toggleDiskPanel(); else root.toggleMemPanel()
					}
				}
			}
			Notch {
				id: trayNotch
				visible: trayRow.implicitWidth > 0
				natWidth: visible ? trayRow.implicitWidth + (bar.vertical ? 0 : bar.pad) : 0
				hovered: false
				Behavior on natWidth {
					NumberAnimation {
						duration: 200
						easing.type: Easing.OutCubic
					}
				}

				property var stableTrayItems: []
				property int _lastCount: 0

				Connections {
					target: SystemTray.items
					function onValuesChanged() {
						traySnapshotTimer.restart()
					}
				}
				Timer {
					id: traySnapshotTimer
					interval: 1500
					repeat: false
					onTriggered: {
						  trayNotch.stableTrayItems = SystemTray.items.values.filter(function(item) {
        return item && item.id && item.id !== ""
    })
					}
				}
				Component.onCompleted: {
					trayNotch.stableTrayItems = SystemTray.items.values.slice()
				}

				Process {
					id: trayCleanupProc
					command: ["bash", "-c",
						"sleep 1 && " +
						"for name in $(qdbus 2>/dev/null | grep -E 'spotify|Spotify'); do " +
						"  qdbus $name / org.freedesktop.Application.Quit 2>/dev/null || true; " +
						"done"
					]
				}

				QsMenuAnchor {
					id: trayMenu
					anchor.window: bar
					anchor.rect: bar.vertical
						? Qt.rect(bar.barPosition === "left" ? bar.width : 0, trayMenu.menuY, 1, 1)
						: Qt.rect(trayMenu.menuX, bar.barPosition === "top" ? bar.height : 0, 1, 1)
					property real menuX: 0
					property real menuY: 0
					onClosed: {
						traySnapshotTimer.restart()
						trayCleanupProc.running = true
					}
				}

				Item {
					anchors.fill: parent
					Row {
						id: trayRow
						anchors.centerIn: parent
						spacing: 2

						Repeater {
							model: trayNotch.stableTrayItems

							delegate: Item {
								id: trayDelegate
								required property SystemTrayItem modelData
								width: 18
								height: 18
								anchors.verticalCenter: parent ? parent.verticalCenter : undefined

								property string iconSrc: {
									var icon = trayDelegate.modelData?.icon ?? ""
									if (typeof icon !== "string") return ""
									if (icon.includes("?path=")) {
										var parts = icon.split("?path=")
										if (parts.length !== 2) return icon
										var name = parts[0]
										var path = parts[1]
										var file = name.substring(name.lastIndexOf("/") + 1)
										return "file://" + path + "/" + file
									}
									return icon
								}

								Rectangle {
									anchors.fill: parent
									radius: 4
									color: trayItemMa.containsMouse
										? Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.2)
										: "transparent"
									Behavior on color {
										ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
									}
								}

								Image {
									rotation: trayNotch.rot ? -90 : 0
									anchors.centerIn: parent
									width: 14; height: 14
									source: trayDelegate.iconSrc
									fillMode: Image.PreserveAspectFit
									smooth: true; asynchronous: true; cache: true
									visible: status !== Image.Error
								}

								Text {
									anchors.centerIn: parent
									visible: trayDelegate.children[1].status === Image.Error
									text: "󰀻"
									color: root.walColor8
									font.pixelSize: 12
									font.family: "JetBrainsMono Nerd Font"
								}

								MouseArea {
									id: trayItemMa
									anchors.fill: parent
									hoverEnabled: true
									cursorShape: Qt.PointingHandCursor
									acceptedButtons: Qt.LeftButton | Qt.RightButton

									onClicked: function(mouse) {
										if (!trayDelegate.modelData) return
										if (mouse.button === Qt.LeftButton
												&& !trayDelegate.modelData.onlyMenu) {
											trayDelegate.modelData.activate()
											return
										}
										if (trayDelegate.modelData.hasMenu) {
											var mapped = trayItemMa.mapToItem(null, 0, 0)
											trayMenu.menu = trayDelegate.modelData.menu
											trayMenu.menuX = mapped.x + trayItemMa.width / 2
											trayMenu.menuY = mapped.y + trayItemMa.height / 2
											trayMenu.open()
										}
									}

									onWheel: function(wheel) {
										if (trayDelegate.modelData)
											trayDelegate.modelData.activate()
									}
								}
							}
						}
					}
				}
			}
			Notch {
				id: pomoNotch
				natWidth: pomoRow.implicitWidth + bar.pad
				vert: Component {
					Column {
						spacing: 1
						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							text: ""
							color: root.pomoActive || root.pomoVisible ? root.pomoColor : root.walColor13
							font.pixelSize: 14
							font.family: "JetBrainsMono Nerd Font"
						}
						Text { visible: root.pomoActive; anchors.horizontalCenter: parent.horizontalCenter; text: root.pomoText.split(":")[0]; color: root.pomoColor; font.pixelSize: 10; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
						Text { visible: root.pomoActive; anchors.horizontalCenter: parent.horizontalCenter; text: root.pomoText.split(":")[1] || ""; color: root.pomoColor; opacity: 0.7; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
						Rectangle {
							visible: root.pomoActive
							anchors.horizontalCenter: parent.horizontalCenter
							width: 3; height: 18; radius: 1.5
							color: root.card(0.4)
							Rectangle { anchors.bottom: parent.bottom; width: parent.width; radius: 1.5; height: parent.height * Math.max(0, 1 - root.pomoProgress); color: root.pomoColor }
						}
					}
				}
				hovered: pomoMA.containsMouse
				visible: !bar.enjoy
				tooltip: root.pomoActive
					? (root.pomoRunning ? "Pomodoro running" : "Pomodoro paused") + " · right-click start/pause"
					: "Pomodoro · right-click to start"
				Behavior on natWidth { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
				Item {
					anchors.fill: parent
					Row {
						id: pomoRow
						anchors.centerIn: parent
						spacing: 6
						Text {
							anchors.verticalCenter: parent.verticalCenter
							text: ""
							color: root.pomoActive || root.pomoVisible ? root.pomoColor : root.walColor13
							font.pixelSize: 14
							font.family: "JetBrainsMono Nerd Font"
							SequentialAnimation on rotation {
								running: root.pomoRunning && root.pomoRemaining <= 10
								loops: Animation.Infinite
								NumberAnimation { to: -12; duration: 60 }
								NumberAnimation { to: 12; duration: 120 }
								NumberAnimation { to: 0; duration: 60 }
							}
						}
						Text {
							visible: root.pomoActive
							anchors.verticalCenter: parent.verticalCenter
							text: root.pomoText
							color: root.pomoColor
							opacity: root.pomoRunning ? 1 : 0.6
							font.pixelSize: 11
							font.bold: true
							font.family: "JetBrainsMono Nerd Font"
						}
					}
					// burning fuse
					Rectangle {
						visible: root.pomoActive
						anchors.bottom: parent.bottom
						anchors.bottomMargin: 4
						anchors.horizontalCenter: parent.horizontalCenter
						width: pomoRow.implicitWidth
						height: 2
						radius: 1
						color: root.card(0.4)
						Rectangle {
							width: parent.width * Math.max(0, 1 - root.pomoProgress)
							height: parent.height
							radius: 1
							color: root.pomoColor
						}
					}
				}
				MouseArea {
					id: pomoMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
					onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton) root.pomoStartPause()
						else if (mouse.button === Qt.MiddleButton) root.pomoReset()
						else root.togglePomodoro()
					}
					onWheel: function(wheel) {
						if (!root.pomoRunning) root.pomoAdjust(root.pomoPhase, wheel.angleDelta.y > 0 ? 1 : -1)
					}
				}
			}
			Notch {
				id: jarvisNotch
				natWidth: jarvisRow.implicitWidth + bar.pad
				vert: Component {
					Column {
						spacing: 1
						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							text: "󰚩"
							color: !root.jarvisOnline ? root.walColor8 : (root.jarvisCritical ? root.walColor1 : (root.jarvisVisible ? root.walColor6 : root.walColor13))
							opacity: root.jarvisOnline ? 1 : 0.55
							font.pixelSize: 14
							font.family: "JetBrainsMono Nerd Font"
						}
						Rectangle {
							visible: root.jarvisOnline && root.jarvisBadge > 0
							anchors.horizontalCenter: parent.horizontalCenter
							width: 16; height: 14; radius: 7
							color: root.jarvisCritical ? root.walColor1 : root.walPeach
							Text { anchors.centerIn: parent; text: root.jarvisBadge > 9 ? "9+" : root.jarvisBadge; color: root.walBackground; font.pixelSize: 8; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
						}
					}
				}
				hovered: jarvisMA.containsMouse
				visible: root.jarvisEnabled && (!bar.enjoy)
				tooltip: !root.jarvisOnline ? "Jarvis offline" + (root.jarvisError !== "" ? " · " + root.jarvisError : "")
					: (root.jarvisBadge > 0 ? root.jarvisBadge + " need" + (root.jarvisBadge === 1 ? "s" : "") + " attention" : "Jarvis · all clear")
					  + " · right-click timeline · middle-click dashboard"
				Behavior on natWidth { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
				Item {
					anchors.fill: parent
					Row {
						id: jarvisRow
						anchors.centerIn: parent
						spacing: 5
						Text {
							anchors.verticalCenter: parent.verticalCenter
							text: "󰚩"
							color: !root.jarvisOnline ? root.walColor8
								: (root.jarvisCritical ? root.walColor1 : (root.jarvisVisible ? root.walColor6 : root.walColor13))
							opacity: root.jarvisOnline ? 1 : 0.55
							font.pixelSize: 14
							font.family: "JetBrainsMono Nerd Font"
							SequentialAnimation on opacity {
								running: root.jarvisCritical
								loops: Animation.Infinite
								NumberAnimation { to: 0.35; duration: 600 }
								NumberAnimation { to: 1; duration: 600 }
							}
						}
						Rectangle {
							visible: root.jarvisOnline && root.jarvisBadge > 0
							anchors.verticalCenter: parent.verticalCenter
							width: Math.max(16, badgeText.implicitWidth + 8)
							height: 16
							radius: 8
							color: root.jarvisCritical ? root.walColor1 : root.walPeach
							Text {
								id: badgeText
								anchors.centerIn: parent
								text: root.jarvisBadge > 9 ? "9+" : root.jarvisBadge
								color: root.walBackground
								font.pixelSize: 9
								font.bold: true
								font.family: "JetBrainsMono Nerd Font"
							}
						}
					}
				}
				MouseArea {
					id: jarvisMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
					onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton) root.toggleJarvisTimeline()
						else if (mouse.button === Qt.MiddleButton) root.jarvisOpenDashboard()
						else root.toggleJarvis()
					}
				}
			}
			Notch {
				id: recNotch
				natWidth: recRow.implicitWidth + bar.pad
				vert: Component {
					Column {
						spacing: 1
						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							text: "󰑋"
							color: root.recording ? root.walColor1 : root.walColor13
							font.pixelSize: 14
							font.family: "JetBrainsMono Nerd Font"
						}
						Text { visible: root.recording; anchors.horizontalCenter: parent.horizontalCenter; text: root.recElapsedText.split(":")[0]; color: root.walColor1; font.pixelSize: 9; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
						Text { visible: root.recording; anchors.horizontalCenter: parent.horizontalCenter; text: root.recElapsedText.split(":")[1] || ""; color: root.walColor1; opacity: 0.7; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
					}
				}
				hovered: recMA.containsMouse
				visible: !bar.enjoy || root.recording
				tooltip: root.recording ? "Recording — click to stop" : "Screen recorder"
				Behavior on natWidth { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
				Item {
					anchors.fill: parent
					Row {
						id: recRow
						anchors.centerIn: parent
						spacing: 6
						Rectangle {
							visible: root.recording
							width: 8; height: 8; radius: 4
							anchors.verticalCenter: parent.verticalCenter
							color: root.walColor1
							SequentialAnimation on opacity {
								running: root.recording
								loops: Animation.Infinite
								NumberAnimation { to: 0.25; duration: 600; easing.type: Easing.InOutSine }
								NumberAnimation { to: 1.0; duration: 600; easing.type: Easing.InOutSine }
							}
						}
						Text {
							anchors.verticalCenter: parent.verticalCenter
							text: root.recording ? root.recElapsedText : "󰑋"
							color: root.recording ? root.walColor1 : (root.recordMenuVisible ? root.walColor1 : root.walColor13)
							font.pixelSize: root.recording ? 11 : 15
							font.bold: root.recording
							font.family: "JetBrainsMono Nerd Font"
						}
					}
				}
				MouseArea {
					id: recMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: function(mouse) {
						if (root.recording && mouse.button === Qt.LeftButton) root.stopRecording()
						else { var cx = bar.anchorOf(recNotch); root.notchHoverX = cx; root.notchHoverY = cx; root.i3PopCenter = cx; root.toggleRecordMenu() }
					}
				}
			}
			Notch {
				natWidth: bar.iconBtnW
				hovered: stickyMA.containsMouse
				tooltip: root.notesVisible ? "Hide sticky notes" : "Sticky notes"
				Item {
					anchors.fill: parent
					Text {
						anchors.centerIn: parent
						text: "󰎚"
						color: root.notesVisible ? root.walColor4 : root.walColor13
						font.pixelSize: 15
						font.family: "JetBrainsMono Nerd Font"
					}
				}
				MouseArea {
					id: stickyMA
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: root.toggleNotes()
				}
			}
			Notch {
				natWidth: bar.iconBtnW
      				hovered: clipMA.containsMouse
      				tooltip: "Clipboard · right-click: system"
				Item {
					anchors.fill: parent
					Text {
						anchors.centerIn: parent
              				text: "󰅍"
              				color: root.walColor13
              				font.pixelSize: 15
              				font.family: "JetBrainsMono Nerd Font"
					}
				}
				MouseArea {
					id: clipMA
          				anchors.fill: parent
          				hoverEnabled: true
          				cursorShape: Qt.PointingHandCursor
          				acceptedButtons: Qt.LeftButton | Qt.RightButton
					onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton) {   // right-click: system extras (same things the i3 style shows)
							bar.sysMeterOpen = false
							bar.extrasX = clipMA.mapToItem(null, clipMA.width / 2, 0).x
							bar.extrasY = clipMA.mapToItem(null, 0, clipMA.height / 2).y
							bar.extrasOpen = !bar.extrasOpen
						} else root.toggleClipboard()
					}
				}
			}
		Notch {
			natWidth: bar.iconBtnW
			hovered: barMenuMA.containsMouse
			tooltip: "Bar & theme  ·  right-click: next theme"
			Item {
				anchors.fill: parent
				Text {
					anchors.centerIn: parent
					text: "󰏘"
					color: root.barMenuVisible ? root.walColor5 : root.walColor13
					font.pixelSize: 15
					font.family: "JetBrainsMono Nerd Font"
				}
			}
			MouseArea {
				id: barMenuMA
				anchors.fill: parent
				hoverEnabled: true
				cursorShape: Qt.PointingHandCursor
				acceptedButtons: Qt.LeftButton | Qt.RightButton
				onClicked: function(mouse) {
					if (mouse.button === Qt.RightButton) root.nextTheme()
					else {
						root.i3PopCenter = bar.anchorOf(barMenuMA)   // open the menu beside this icon
						root.barMenuVisible = !root.barMenuVisible
					}
				}
			}
		}
		Notch {
			natWidth: bar.iconBtnW
			hovered: dashMA.containsMouse
			tooltip: "Dashboard"
			Item {
				anchors.fill: parent
				Text {
					anchors.centerIn: parent
					text: "󰕮"
					color: root.walColor13
					font.pixelSize: 15
					font.family: "JetBrainsMono Nerd Font"
				}
			}
			MouseArea {
				id: dashMA
				anchors.fill: parent
				hoverEnabled: true
				cursorShape: Qt.PointingHandCursor
				acceptedButtons: Qt.LeftButton | Qt.RightButton
				onClicked: function(mouse) {
					if (mouse.button === Qt.RightButton)
					root.toggleNotifCenter()
					else
					root.toggleDashboard()
				}
			}
		}
	}
}
}
