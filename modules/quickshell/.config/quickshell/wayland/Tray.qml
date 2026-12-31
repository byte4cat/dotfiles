import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

// Icons of programs. Those that do not fit are in a window below the arrow.
Row {
	id: root

	required property var theme
	required property real room // width it may take
	readonly property int iconSize: 20
	readonly property int columns: 6

	readonly property var items: [...SystemTray.items.values]
	readonly property int slots: Math.max(1, Math.floor((room + spacing) / (iconSize + spacing)))
	readonly property int shown: items.length <= slots ? items.length : slots - 1 // one is for the arrow
	readonly property var hiddenItems: items.slice(shown)

	visible: items.length > 0
	spacing: 6

	Repeater {
		model: ScriptModel { values: root.items.slice(0, root.shown) }
		TrayIcon {
			required property SystemTrayItem modelData
			item: modelData
		}
	}
	Text {
		id: arrow
		visible: root.hiddenItems.length > 0
		width: root.iconSize
		height: root.iconSize
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
		text: "󰅀"
		// A program behind it may want to be noticed
		color: arrowArea.containsMouse || others.visible || root.hiddenItems.some(item => item.status === Status.NeedsAttention)
			? root.theme.colAccent : root.theme.colMuted
		font { family: root.theme.fontFamily; pixelSize: root.theme.fontSize + 4 }

		MouseArea {
			id: arrowArea
			anchors.fill: parent
			hoverEnabled: true
			onClicked: others.visible = !others.visible
		}
	}

	onHiddenItemsChanged: if (hiddenItems.length === 0) others.visible = false

	HoverPopup {
		id: others
		theme: root.theme
		target: arrow
		grabFocus: true

		Grid {
			columns: Math.min(root.columns, root.hiddenItems.length)
			spacing: 12
			Repeater {
				model: ScriptModel { values: root.hiddenItems }
				TrayIcon {
					required property SystemTrayItem modelData
					item: modelData
					onActivated: others.visible = false
				}
			}
		}
	}
}
