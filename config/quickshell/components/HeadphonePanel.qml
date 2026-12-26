import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

// HeadphonePanel.qml — battery endurance + condition for paired Bluetooth devices.
// Data: config/scripts/headphone-battery-report.py --json, fed by the 2-min
// systemd sampler. Title row is a dropdown over every device with a battery.
// Opened by right-clicking the bar's battery notch (or `qs ipc call headphone toggle`).

PanelWindow {
	id: hp
	screen: Quickshell.screens.length > 0 ? (root.focusedScreen ?? Quickshell.screens[0]) : undefined
	visible: true
	exclusionMode: ExclusionMode.Ignore
	anchors {
		top: root.barVertical ? true : root.barPosition === "top"
		bottom: root.barVertical ? false : root.barPosition !== "top"
		left: root.barVertical ? root.barPosition === "left" : false
		right: root.barVertical ? root.barPosition === "right" : true
	}
	margins {
		top: root.barVertical ? root.popTop(implicitHeight, screen) : (root.headphonePanelVisible ? root.barGapV : -(implicitHeight + 20))
		bottom: root.barVertical ? 0 : (root.headphonePanelVisible ? root.barGapV : -(implicitHeight + 20))
		left: root.barVertical && root.barPosition === "left" ? (root.headphonePanelVisible ? root.sideOpenX() : root.sideClosedX(implicitWidth)) : 0
		right: root.barVertical && root.barPosition === "right" ? (root.headphonePanelVisible ? root.sideOpenX() : root.sideClosedX(implicitWidth)) : (typeof root.popRightAt === "function" ? root.popRightAt(popC, implicitWidth, screen) : root.popRight(implicitWidth, screen)) + root.barInsetRight
	}
	property real popC: -1
	Connections { target: root; function onHeadphonePanelVisibleChanged() { if (root.headphonePanelVisible) { hp.popC = root.popAnchor() ?? -1; hp.refresh() } else { hp.menuOpen = false } } }
	Behavior on margins.left { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
	Behavior on margins.right { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
	implicitWidth: 380
	implicitHeight: card.implicitHeight
	color: "transparent"
	focusable: true
	WlrLayershell.keyboardFocus: root.headphonePanelVisible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
	Behavior on margins.bottom { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
	Behavior on margins.top { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

	readonly property string script: root.homePath + "/.config/scripts/headphone-battery-report.py"
	property var d: null
	property string devId: ""          // "" = let the report pick the active device
	property bool menuOpen: false
	readonly property var now: (d && d.now) ? d.now : ({})
	readonly property var health: (d && d.health) ? d.health : ({})
	readonly property bool isInput: !!(d && d.kind === "input")
	readonly property int batt: (now.battery === null || now.battery === undefined) ? -1 : now.battery

	function refresh() { if (!repProc.running) repProc.running = true }
	function select(id) { hp.devId = id; devFile.setText(id); hp.menuOpen = false; hp.refresh() }
	function pad(n) { return n < 10 ? "0" + n : "" + n }
	function fmtH(h) {
		if (h === null || h === undefined || isNaN(h)) return "?"
		var s = Math.round(h * 3600)
		var hh = Math.floor(s / 3600), mm = Math.round((s % 3600) / 60)
		if (mm === 60) { hh += 1; mm = 0 }
		return hh > 0 ? hh + "h " + pad(mm) + "m" : mm + "m"
	}
	function fmtMin(m) { return fmtH((m || 0) / 60) }
	function rate(v) { return (v === null || v === undefined) ? "?" : (Math.round(v * 10) / 10).toFixed(1) }
	function pct(v) { return (v === null || v === undefined) ? "?" : Math.round(v) + "%" }
	function fuel(b) { return b < 0 ? root.walColor8 : b <= 20 ? root.walColor1 : b <= 35 ? root.walPeach : root.walColor2 }
	function devIcon(icon) {
		if (!icon) return "󰂯"
		if (icon.indexOf("audio") === 0) return "󰋋"
		if (icon.indexOf("input-mouse") === 0) return "󰍽"
		if (icon.indexOf("input-keyboard") === 0) return "󰌌"
		return "󰂯"
	}
	// dropdown: connected devices with a battery, plus whatever is currently shown
	function menuDevices() {
		if (!d || !d.devices) return []
		var out = []
		for (var i = 0; i < d.devices.length; i++) {
			var v = d.devices[i]
			var keep = (v.connected && v.battery !== null) || v.id === d.device_id
			if (keep) out.push(v)
		}
		return out
	}
	function statusText() {
		if (!d) return "reading…"
		if (!now.connected) return "off · last " + (batt >= 0 ? batt + "%" : "?")
		if (hp.isInput) return "● connected"
		return (now.playing ? "● playing" : "○ idle") + (now.profile ? " · " + now.profile : "")
	}
	function stats() {
		var r = (d && d.rates) ? d.rates : {}
		var e = (d && d.est) ? d.est : {}
		if (hp.isInput) return [
			{ l: "burn · connected", v: hp.rate(r.on) + " %/h" },
			{ l: "session", v: now.connected ? hp.fmtMin(now.session_min) : "—" },
			{ l: "today connected", v: hp.fmtMin(now.today_on_min) },
			{ l: "full charge", v: e.full_h ? "~" + hp.fmtH(e.full_h) : "?" }
		]
		return [
			{ l: "burn · playing", v: hp.rate(r.play) + " %/h" },
			{ l: "burn · idle", v: hp.rate(r.idle) + " %/h" },
			{ l: "session", v: now.connected ? hp.fmtMin(now.session_min) : "—" },
			{ l: "today playing", v: hp.fmtMin(now.today_play_min) },
			{ l: "full charge", v: e.full_h ? "~" + hp.fmtH(e.full_h) : "?" },
			{ l: "active mix", v: (r.active_share !== null && r.active_share !== undefined) ? Math.round(r.active_share * 100) + "%" : "?" }
		]
	}

	FileView {
		id: devFile
		path: root.homePath + "/.local/state/headphone-battery/selected"
		onLoaded: { var t = text().trim(); if (t !== "") hp.devId = t }
	}

	Process {
		id: repProc
		command: ["python3", hp.script, "--json"].concat(hp.devId ? ["--device", hp.devId] : [])
		stdout: StdioCollector { onStreamFinished: { try { hp.d = JSON.parse(this.text) } catch (e) { console.warn("headphone-battery: " + e) } } }
	}
	Timer { interval: 30000; repeat: true; running: root.headphonePanelVisible; onTriggered: hp.refresh() }

	Item {
		anchors.fill: parent
		focus: root.headphonePanelVisible
		Keys.onPressed: function(event) {
			if (event.key === Qt.Key_Escape) {
				if (hp.menuOpen) hp.menuOpen = false
				else root.headphonePanelVisible = false
				event.accepted = true
			}
		}

		Rectangle {
			id: card
			width: parent.width
			anchors.bottom: parent.bottom
			implicitHeight: col.implicitHeight + 28
			radius: 18
			color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.95)
			border.width: 1
			border.color: Qt.rgba(root.walColor2.r, root.walColor2.g, root.walColor2.b, 0.4)

			ColumnLayout {
				id: col
				anchors { top: parent.top; left: parent.left; right: parent.right; margins: 14 }
				spacing: 8

				// ── header / device dropdown ──
				Rectangle {
					Layout.fillWidth: true
					Layout.preferredHeight: 26
					radius: 8
					color: hp.menuOpen ? root.hover(0.06) : "transparent"
					RowLayout {
						anchors.fill: parent
						anchors.leftMargin: 4; anchors.rightMargin: 4
						spacing: 8
						Text {
							textFormat: Text.PlainText
							text: hp.devIcon(hp.currentIcon())
							color: root.walColor2; font.pixelSize: 18; font.family: "JetBrainsMono Nerd Font"
						}
						Text {
							textFormat: Text.PlainText
							text: hp.d ? hp.d.device : "Headphone"
							color: root.walColor5; font.pixelSize: 15; font.bold: true; font.family: "JetBrainsMono Nerd Font"
							Layout.fillWidth: true; elide: Text.ElideRight
						}
						Text {
							textFormat: Text.PlainText
							text: hp.batt >= 0 ? hp.batt + "%" : "—"
							color: hp.fuel(hp.batt); font.pixelSize: 15; font.bold: true; font.family: "JetBrainsMono Nerd Font"
						}
						Text {
							textFormat: Text.PlainText
							text: hp.menuOpen ? "▴" : "▾"
							color: root.walColor8; font.pixelSize: 11; font.family: "JetBrainsMono Nerd Font"
						}
					}
					MouseArea {
						anchors.fill: parent
						hoverEnabled: true
						cursorShape: Qt.PointingHandCursor
						onClicked: hp.menuOpen = !hp.menuOpen
					}
				}
				// dropdown list
				ColumnLayout {
					Layout.fillWidth: true
					visible: hp.menuOpen
					spacing: 2
					Repeater {
						model: hp.menuDevices()
						delegate: Rectangle {
							required property var modelData
							Layout.fillWidth: true
							Layout.preferredHeight: 28
							radius: 7
							color: modelData.id === (hp.d ? hp.d.device_id : "") ? root.card(0.45)
								: (mdMa.containsMouse ? root.hover(0.05) : "transparent")
							RowLayout {
								anchors.fill: parent
								anchors.leftMargin: 8; anchors.rightMargin: 8
								spacing: 8
								Text { textFormat: Text.PlainText; text: hp.devIcon(modelData.icon); color: root.walColor2; font.pixelSize: 13; font.family: "JetBrainsMono Nerd Font" }
								Text { textFormat: Text.PlainText; text: modelData.name; color: root.walForeground; font.pixelSize: 10; font.family: "JetBrainsMono Nerd Font"; Layout.fillWidth: true; elide: Text.ElideRight }
								Text { textFormat: Text.PlainText; text: modelData.battery !== null ? modelData.battery + "%" : "—"
									color: modelData.battery !== null && modelData.battery <= 20 ? root.walColor1 : root.walColor8
									font.pixelSize: 10; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
								Text { textFormat: Text.PlainText
									text: !modelData.connected ? "off" : (modelData.state === "play" ? "playing" : (modelData.kind === "input" ? "on" : "idle"))
									color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; Layout.preferredWidth: 40; horizontalAlignment: Text.AlignRight }
							}
							MouseArea { id: mdMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hp.select(modelData.id) }
						}
					}
				}

				Text { textFormat: Text.PlainText; text: hp.statusText(); color: root.walColor8; font.pixelSize: 10; font.family: "JetBrainsMono Nerd Font"; Layout.leftMargin: 2 }

				// ── charge bar + remaining ──
				Rectangle {
					Layout.fillWidth: true; Layout.preferredHeight: 10; radius: 5; color: root.card(0.5)
					Rectangle {
						width: parent.width * Math.max(0, Math.min(1, hp.batt / 100)); height: parent.height; radius: 5
						color: hp.fuel(hp.batt)
					}
				}
				Text {
					textFormat: Text.PlainText
					text: !hp.now.connected ? "—"
						: (hp.now.est_left_h ? "~" + hp.fmtH(hp.now.est_left_h) + " left at " + hp.rate(hp.now.rate) + " %/h"
							: "measuring burn rate…")
					color: root.walForeground; font.pixelSize: 11; font.family: "JetBrainsMono Nerd Font"
					Layout.leftMargin: 2
				}

				// ── stat grid ──
				GridLayout {
					Layout.fillWidth: true; Layout.topMargin: 4
					columns: 2; columnSpacing: 16; rowSpacing: 7
					Repeater {
						model: hp.stats()
						delegate: RowLayout {
							required property var modelData
							Layout.fillWidth: true
							spacing: 6
							Text { textFormat: Text.PlainText; text: modelData.l; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; Layout.fillWidth: true }
							Text { textFormat: Text.PlainText; text: modelData.v; color: root.walForeground; font.pixelSize: 10; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
						}
					}
				}

				// ── health ──
				Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; Layout.topMargin: 4; color: root.card(0.6) }
				Text { textFormat: Text.PlainText; text: "BATTERY CONDITION"; color: root.walColor8; font.pixelSize: 8; font.bold: true; font.letterSpacing: 1.2; font.family: "JetBrainsMono Nerd Font"; Layout.leftMargin: 4 }
				RowLayout {
					Layout.fillWidth: true
					spacing: 8
					Rectangle {
						Layout.fillWidth: true; Layout.preferredHeight: 8; radius: 4; color: root.card(0.5)
						Rectangle {
							width: parent.width * Math.max(0, Math.min(1, (hp.health.pct || 0) / 100)); height: parent.height; radius: 4
							color: (hp.health.pct || 0) >= 85 ? root.walColor2 : (hp.health.pct || 0) >= 60 ? root.walPeach : root.walColor1
						}
					}
					Text {
						textFormat: Text.PlainText
						text: hp.health.h ? ("~" + hp.fmtH(hp.health.h)
							+ (hp.d && hp.d.spec_h ? " · " + hp.pct(hp.health.pct) + " of " + hp.d.spec_h + "h" : " per charge")) : "not measured yet"
						color: root.walForeground; font.pixelSize: 10; font.bold: true; font.family: "JetBrainsMono Nerd Font"
					}
				}
				Text {
					textFormat: Text.PlainText
					visible: hp.health.slope_h_per_cycle !== null && hp.health.slope_h_per_cycle !== undefined
					text: "trend " + (hp.health.slope_h_per_cycle >= 0 ? "+" : "−") + (Math.round(Math.abs(hp.health.slope_h_per_cycle) * 30 * 10) / 10) + " h/month over " + (hp.health.n_cycles || 0) + " cycles"
					color: (hp.health.slope_h_per_cycle || 0) < 0 ? root.walPeach : root.walColor8
					font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; Layout.leftMargin: 4
				}
				Text {
					textFormat: Text.PlainText
					visible: hp.d && hp.health && hp.health.h && (hp.health.n_full || 0) === 0
					text: "no full 100→off cycle yet — these are projections"
					color: root.walColor8; opacity: 0.8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; Layout.leftMargin: 4
				}

				// ── cycles ──
				Text { textFormat: Text.PlainText; visible: hp.recent().length > 0; text: "DISCHARGE CYCLES"; color: root.walColor8; font.pixelSize: 8; font.bold: true; font.letterSpacing: 1.2; font.family: "JetBrainsMono Nerd Font"; Layout.topMargin: 4; Layout.leftMargin: 4 }
				Repeater {
					model: hp.recent()
					delegate: Rectangle {
						required property var modelData
						Layout.fillWidth: true; Layout.preferredHeight: 26; radius: 7
						color: root.card(0.25)
						RowLayout {
							anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 6
							Text { textFormat: Text.PlainText; text: modelData.start + " → " + modelData.end; color: root.walForeground; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; Layout.fillWidth: true; elide: Text.ElideRight }
							Text { textFormat: Text.PlainText; text: modelData.from_b + "→" + modelData.to_b; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
							Text { textFormat: Text.PlainText; text: hp.fmtH(modelData.play_h) + (hp.isInput ? " on" : " play"); color: root.walForeground; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
							Text { textFormat: Text.PlainText; text: "~" + hp.fmtH(modelData.est_h); color: modelData.full ? root.walColor2 : root.walPeach; font.pixelSize: 9; font.bold: true; font.family: "JetBrainsMono Nerd Font"; Layout.preferredWidth: 64; horizontalAlignment: Text.AlignRight }
						}
					}
				}

				// ── footer ──
				Rectangle {
					Layout.fillWidth: true; Layout.preferredHeight: 22; radius: 8; color: root.card(0.3); Layout.topMargin: 2
					Text {
						textFormat: Text.PlainText
						anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
						verticalAlignment: Text.AlignVCenter
						text: hp.d && hp.d.rows ? (hp.d.rows + " samples · since " + hp.d.first_seen) : "no samples yet — sampler runs every 2 min"
						color: root.walColor8; opacity: 0.8
						font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; elide: Text.ElideRight
					}
				}
			}
		}
	}

	function recent() {
		var c = (d && d.cycles) ? d.cycles : []
		return c.slice(Math.max(0, c.length - 6)).reverse()
	}
	function currentIcon() {
		if (!d || !d.devices) return "󰋋"
		for (var i = 0; i < d.devices.length; i++)
			if (d.devices[i].id === d.device_id) return devIcon(d.devices[i].icon)
		return "󰋋"
	}

	Connections { target: root; function onHeadphonePanelVisibleChanged() { if (root.headphonePanelVisible) hpFocus.start() } }
	Timer { id: hpFocus; interval: 50; onTriggered: { hp.WlrLayershell.keyboardFocus = WlrKeyboardFocus.Exclusive; hpRelease.start() } }
	Timer { id: hpRelease; interval: 100; onTriggered: hp.WlrLayershell.keyboardFocus = WlrKeyboardFocus.OnDemand }
}
