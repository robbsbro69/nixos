import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

// WellbeingOverlay.qml — the look-away break prompt.
// Non-focus-stealing card at the top of the focused screen; shown only while a
// wellbeing break is running. Controller lives in Wellbeing.qml.
PanelWindow {
	id: ov
	property var controller: null
	readonly property var wb: controller
	screen: Quickshell.screens.length > 0 ? (root.focusedScreen ?? Quickshell.screens[0]) : undefined
	visible: wb ? wb.onBreak : false
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "quickshell-wellbeing"
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
	anchors { top: true }
	margins { top: 16 + root.barInsetTop }
	implicitWidth: 388
	implicitHeight: card.implicitHeight + 16
	color: "transparent"

	Rectangle {
		id: card
		anchors.centerIn: parent
		width: parent.width - 8
		implicitHeight: col.implicitHeight + 28
		radius: 18
		color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.96)
		border.width: 1
		border.color: Qt.rgba(root.walColor2.r, root.walColor2.g, root.walColor2.b, 0.55)
		// swallow clicks on the card so they don't fall through
		MouseArea { anchors.fill: parent }

		ColumnLayout {
			id: col
			anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
			spacing: 10

			RowLayout {
				Layout.fillWidth: true
				spacing: 8
				Text {
					text: "󰈈"
					color: root.walColor2
					font.pixelSize: 20
					font.family: "JetBrainsMono Nerd Font"
				}
				Text {
					Layout.fillWidth: true
					text: "Eye break"
					color: root.walColor2
					font.pixelSize: 14
					font.bold: true
					font.family: "JetBrainsMono Nerd Font"
				}
				Text {
					text: ov.wb ? ov.wb.fmt(ov.wb.remainingMs) : ""
					color: root.walForeground
					font.pixelSize: 26
					font.bold: true
					font.family: "JetBrainsMono Nerd Font"
				}
			}

			Text {
				Layout.fillWidth: true
				text: "Look away from the screen for " + (ov.wb ? ov.wb.fmtSecs(ov.wb.breakSec) : "30s") + "."
				color: root.walColor8
				font.pixelSize: 11
				font.family: "JetBrainsMono Nerd Font"
				wrapMode: Text.WordWrap
			}

			Rectangle {
				Layout.fillWidth: true
				Layout.preferredHeight: 6
				radius: 3
				color: root.card(0.4)
				Rectangle {
					width: parent.width * (ov.wb ? ov.wb.phaseProgress : 0)
					height: parent.height
					radius: 3
					color: root.walColor2
					Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
				}
			}

			Rectangle {
				Layout.fillWidth: true
				Layout.preferredHeight: 30
				radius: 10
				color: doneMa.containsMouse ? root.hover(0.5) : root.card(0.35)
				Text {
					anchors.centerIn: parent
					text: "Done"
					color: root.walForeground
					font.pixelSize: 10
					font.bold: true
					font.family: "JetBrainsMono Nerd Font"
				}
				MouseArea {
					id: doneMa
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: if (ov.wb) ov.wb.finishBreak()
				}
			}
		}
	}
}
