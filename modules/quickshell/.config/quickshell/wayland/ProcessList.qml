import QtQuick

// Programs with the highest use, each with a bar relative to the first one. The
// height does not depend on the content: a popup that grows is drawn stretched.
Column {
	id: root

	required property var theme
	required property string title
	required property var programs // { name, value }, highest first
	required property var format // value => text

	readonly property int rowHeight: 22
	readonly property int rows: 5

	width: parent.width

	BarLabel {
		theme: root.theme
		text: root.title
		font.pixelSize: root.theme.smallSize
		bottomPadding: 4
	}
	Column {
		width: parent.width
		height: root.rows * root.rowHeight
		Repeater {
			model: root.programs
			Item {
				id: entry
				required property var modelData
				width: root.width
				height: root.rowHeight
				Rectangle {
					width: parent.width * entry.modelData.value / root.programs[0].value
					height: 18
					radius: root.theme.radiusSmall
					color: Qt.alpha(root.theme.colAccent, 0.18)
					anchors.verticalCenter: parent.verticalCenter
				}
				PopupRow {
					theme: root.theme
					label: entry.modelData.name
					value: root.format(entry.modelData.value)
					anchors { left: parent.left; right: parent.right; margins: 6; verticalCenter: parent.verticalCenter }
				}
			}
		}
	}
}
