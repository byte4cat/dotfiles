import QtQuick

// Horizontal bar of coloured parts: { fraction, color }.
Rectangle {
	id: root

	required property var theme
	required property var parts

	width: parent.width
	height: 8
	radius: theme.radiusSmall
	color: theme.colDim
	clip: true

	Row {
		Repeater {
			model: root.parts
			Rectangle {
				required property var modelData
				width: root.width * modelData.fraction
				height: root.height
				radius: root.radius
				color: modelData.color
			}
		}
	}
}
