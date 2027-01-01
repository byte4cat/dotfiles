import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

// The input method stays in sight, as its icon tells the language being typed.
// The icons of other programs are in a window below the arrow.
Row {
	id: root

	required property var theme
	readonly property int iconSize: 20
	readonly property int columns: 6

	readonly property string inputMethodId: "Fcitx"

	readonly property var items: [...SystemTray.items.values]
	readonly property var shownItems: items.filter(item => item.id === inputMethodId)
	readonly property var hiddenItems: items.filter(item => item.id !== inputMethodId)

	visible: items.length > 0
	spacing: 6

	Repeater {
		model: ScriptModel { values: root.shownItems }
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
