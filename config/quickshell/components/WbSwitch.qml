import QtQuick

// WbSwitch.qml — small pill toggle used in the Wellbeing card.
Rectangle {
	id: sw
	property bool checked: false
	signal toggled()
	implicitWidth: 34
	implicitHeight: 18
	radius: 9
	color: sw.checked ? Qt.rgba(root.walColor2.r, root.walColor2.g, root.walColor2.b, 0.55) : root.card(0.5)
	Behavior on color { ColorAnimation { duration: 150 } }
	Rectangle {
		width: 14
		height: 14
		radius: 7
		anchors.verticalCenter: parent.verticalCenter
		x: sw.checked ? parent.width - width - 2 : 2
		color: sw.checked ? root.walForeground : root.walColor8
		Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
	}
	MouseArea {
		anchors.fill: parent
		cursorShape: Qt.PointingHandCursor
		onClicked: sw.toggled()
	}
}
