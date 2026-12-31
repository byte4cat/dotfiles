import QtQuick

Rectangle {
	id: root

	required property var theme
	required property string text
	property color tint: theme.colAccent
	signal used()

	width: 116
	height: 30
	radius: 6
	color: Qt.alpha(tint, area.containsMouse ? 0.32 : 0.16)

	BarLabel {
		theme: root.theme
		text: root.text
		font.pixelSize: 13
		anchors.centerIn: parent
	}
	MouseArea {
		id: area
		anchors.fill: parent
		hoverEnabled: true
		onClicked: root.used()
	}
}
