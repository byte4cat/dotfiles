import Quickshell
import Quickshell.Wayland
import QtQuick

// The newest notifications, for a few seconds in the corner below the bar.
PanelWindow {
	id: root

	required property var theme
	required property Notifications notifications
	required property date now

	visible: notifications.toasts.length > 0
	anchors { top: true; right: true }
	margins { top: 8; right: 8 }
	exclusionMode: ExclusionMode.Normal
	implicitWidth: 380
	implicitHeight: Math.max(1, list.height)
	color: "transparent"
	WlrLayershell.layer: WlrLayer.Overlay
	mask: Region { item: list }

	Column {
		id: list
		width: parent.width
		spacing: 8

		Repeater {
			model: ScriptModel { values: root.notifications.toasts }
			NotificationCard {
				id: card
				required property var modelData
				readonly property real seconds: root.notifications.secondsShown(modelData)
				width: list.width
				theme: root.theme
				notifications: root.notifications
				notification: modelData
				now: root.now
				// The window behind shines through, less so while it is read
				backgroundOpacity: hovered ? 0.95 : 0.8

				opacity: 0
				Component.onCompleted: opacity = 1
				Behavior on opacity { NumberAnimation { duration: 180 } }

				// Reading one keeps it
				Timer {
					interval: card.seconds * 1000
					running: card.seconds > 0 && !card.hovered
					onTriggered: root.notifications.hideToast(card.modelData)
				}
			}
		}
	}
}
