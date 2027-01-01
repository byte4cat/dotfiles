import QtQuick

// Name on the left, the main number on the right.
Item {
	id: root

	required property var theme
	required property string title
	required property string value

	width: parent.width
	height: number.height

	BarLabel {
		theme: root.theme
		text: root.title
		anchors.baseline: number.baseline
	}
	BarLabel {
		id: number
		theme: root.theme
		text: root.value
		color: root.theme.colAccent
		font.pixelSize: root.theme.numberSize
		anchors.right: parent.right
	}
}
