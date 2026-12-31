import Quickshell.Hyprland
import QtQuick

// Workspaces 1 to 10: the focused one is underlined, those with windows are
// bright, empty ones dim.
Row {
	id: root

	required property var theme

	Repeater {
		model: 10

		Item {
			id: cell
			required property int index
			readonly property int number: index + 1
			readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === number) ?? null
			readonly property bool focused: Hyprland.focusedWorkspace?.id === number
			readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0

			width: 24
			height: root.height

			Text {
				anchors.centerIn: parent
				text: cell.number
				color: cell.workspace?.urgent ? root.theme.colCritical
					: cell.focused ? root.theme.colAccent
					: cell.occupied ? root.theme.colFg : root.theme.colDim
				font { family: root.theme.fontFamily; pixelSize: root.theme.fontSize; bold: true }
			}
			Rectangle {
				visible: cell.focused
				width: 18
				height: 3
				radius: 1
				color: root.theme.colAccent
				anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
			}
			MouseArea {
				anchors.fill: parent
				onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + cell.number + " })")
			}
		}
	}
}
