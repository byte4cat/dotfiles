import Quickshell
import QtQuick

// Menu of the lyrics. A click outside closes it.
HoverPopup {
	id: root

	required property LyricsSettings settings

	grabFocus: true
	anchor.edges: Edges.Bottom
	anchor.gravity: Edges.Bottom

	component Choice: Rectangle {
		id: choice
		required property var modelData
		property bool picked
		signal chosen()

		width: 150
		height: 26
		radius: root.theme.radiusSmall
		color: hover.hovered ? Qt.alpha(root.theme.colAccent, 0.18) : "transparent"

		BarLabel {
			x: 8
			theme: root.theme
			text: "✓"
			visible: choice.picked
			color: root.theme.colAccent
			anchors.verticalCenter: parent.verticalCenter
		}
		BarLabel {
			x: 30
			theme: root.theme
			text: choice.modelData.label
			color: choice.picked ? root.theme.colAccent : root.theme.colFg
			font.bold: false
			anchors.verticalCenter: parent.verticalCenter
		}
		HoverHandler { id: hover }
		TapHandler {
			onTapped: {
				choice.chosen()
				root.visible = false
			}
		}
	}

	Column {
		Repeater {
			model: root.settings.modes
			Choice {
				picked: root.settings.mode === modelData.value
				onChosen: root.settings.mode = modelData.value
			}
		}
	}
}
