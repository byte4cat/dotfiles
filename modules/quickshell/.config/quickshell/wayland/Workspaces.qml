import QtQuick

// Workspaces 1 to 10: the focused one is underlined, those with windows are
// bright, empty ones dim.
Row {
	id: root

	required property var theme
	required property var desktop

	Repeater {
		model: 10

		Item {
			id: cell
			required property int index
			readonly property int number: index + 1
			readonly property bool focused: root.desktop.isFocused(number)

			width: 24
			height: root.height

			Text {
				anchors.centerIn: parent
				text: cell.number
				color: root.desktop.isUrgent(cell.number) ? root.theme.colCritical
					: cell.focused ? root.theme.colAccent
					: root.desktop.isOccupied(cell.number) ? root.theme.colFg : root.theme.colDim
				font { family: root.theme.fontFamily; pixelSize: root.theme.fontSize; bold: true }
			}
			Rectangle {
				visible: cell.focused
				width: 18
				height: 3
				radius: root.theme.radiusSmall / 4
				color: root.theme.colAccent
				anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
			}
			MouseArea {
				anchors.fill: parent
				onClicked: root.desktop.focusWorkspace(cell.number)
			}
		}
	}
}
