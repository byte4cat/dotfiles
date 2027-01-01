import QtQuick

// One label with its value. A colour adds the dot of a legend.
Item {
	id: root

	required property var theme
	required property string label
	required property string value
	property color dot: "transparent"

	width: parent.width
	height: 20

	Rectangle {
		id: marker
		visible: root.dot.a > 0
		width: 8
		height: 8
		radius: 4
		color: root.dot
		anchors.verticalCenter: parent.verticalCenter
	}
	BarLabel {
		theme: root.theme
		text: root.label
		color: root.theme.colMuted
		font { bold: false; pixelSize: root.theme.smallSize }
		elide: Text.ElideRight
		anchors { left: parent.left; leftMargin: marker.visible ? 16 : 0; right: number.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
	}
	BarLabel {
		id: number
		theme: root.theme
		text: root.value
		font { bold: false; pixelSize: root.theme.smallSize }
		anchors { right: parent.right; verticalCenter: parent.verticalCenter }
	}
}
