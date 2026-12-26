import QtQuick
import QtQuick.Layouts

// WbStep.qml — compact − value + stepper for the Wellbeing card.
Rectangle {
	id: stp
	property string label
	property int value
	property string display: value + "m"
	property color accent
	signal step(int d)
	Layout.fillWidth: true
	Layout.preferredHeight: 46
	radius: 10
	color: root.card(0.35)
	Column {
		anchors.centerIn: parent
		spacing: 2
		Text {
			anchors.horizontalCenter: parent.horizontalCenter
			text: stp.label
			color: root.walColor8
			font.pixelSize: 9
			font.family: "JetBrainsMono Nerd Font"
		}
		Row {
			anchors.horizontalCenter: parent.horizontalCenter
			spacing: 8
			Text {
				text: "󰍴"
				color: minusMa.containsMouse ? stp.accent : root.walColor8
				font.pixelSize: 13
				font.family: "JetBrainsMono Nerd Font"
				MouseArea {
					id: minusMa
					anchors.fill: parent
					anchors.margins: -6
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: stp.step(-1)
				}
			}
			Text {
				text: stp.display
				color: stp.accent
				font.pixelSize: 13
				font.bold: true
				font.family: "JetBrainsMono Nerd Font"
			}
			Text {
				text: "󰐕"
				color: plusMa.containsMouse ? stp.accent : root.walColor8
				font.pixelSize: 13
				font.family: "JetBrainsMono Nerd Font"
				MouseArea {
					id: plusMa
					anchors.fill: parent
					anchors.margins: -6
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: stp.step(1)
				}
			}
		}
	}
}
