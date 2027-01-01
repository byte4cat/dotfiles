import Quickshell
import Quickshell.Wayland
import QtQuick

// All notifications, by program. A click outside or Escape closes it.
PanelWindow {
	id: root

	required property var theme
	required property Notifications notifications
	required property date now
	required property Recorder recorder
	property real opened: notifications.centerOpen ? 1 : 0

	Behavior on opened { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

	visible: opened > 0
	// The whole screen, to notice the click outside
	anchors { top: true; right: true; bottom: true; left: true }
	color: "transparent"
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: notifications.centerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	MouseArea {
		anchors.fill: parent
		onClicked: root.notifications.centerOpen = false
	}

	Rectangle {
		id: panel
		focus: true
		Keys.onEscapePressed: root.notifications.centerOpen = false

		width: 420
		anchors { top: parent.top; bottom: parent.bottom; topMargin: 8; bottomMargin: 8 }
		x: parent.width - (width + 8) * root.opened
		opacity: root.opened
		radius: root.theme.radiusPanel
		color: root.theme.colBg
		border { width: 1; color: root.theme.colDim }

		// Keeps clicks on the panel from closing it
		MouseArea { anchors.fill: parent }

		Item {
			id: header
			anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
			height: 30
			BarLabel {
				theme: root.theme
				text: "Notifications"
				font.pixelSize: root.theme.titleSize
				anchors.verticalCenter: parent.verticalCenter
			}
			Row {
				spacing: 6
				anchors { right: parent.right; verticalCenter: parent.verticalCenter }
				IconButton {
					visible: !root.recorder.recording
					theme: root.theme
					icon: "󰍬"
					hint: "Record meeting"
					onUsed: {
						root.notifications.centerOpen = false
						root.recorder.start()
					}
				}
				IconButton { theme: root.theme; icon: "󰹑"; hint: "Capture screen"; command: ["byte4work-wl-screenshot", "full", "edit"]; onUsed: root.notifications.centerOpen = false }
				IconButton { theme: root.theme; icon: "󰩭"; hint: "Capture region"; command: ["byte4work-wl-screenshot", "region", "edit"]; onUsed: root.notifications.centerOpen = false }
				IconButton { theme: root.theme; icon: "󰐥"; hint: "Power menu"; command: ["byte4work-walker-power-menu"]; onUsed: root.notifications.centerOpen = false }
			}
		}

		Item {
			id: tools
			anchors { left: header.left; right: header.right; top: header.bottom; topMargin: 10 }
			height: 28
			Row {
				spacing: 10
				anchors.verticalCenter: parent.verticalCenter
				Rectangle {
					width: 36
					height: 20
					radius: 10
					color: root.notifications.quiet ? root.theme.colAccent : root.theme.colDim
					Rectangle {
						width: 14
						height: 14
						radius: 7
						color: root.theme.colBg
						y: 3
						x: root.notifications.quiet ? 19 : 3
						Behavior on x { NumberAnimation { duration: 120 } }
					}
					MouseArea {
						anchors.fill: parent
						onClicked: root.notifications.quiet = !root.notifications.quiet
					}
				}
				BarLabel {
					theme: root.theme
					text: "Do not disturb"
					font { bold: false; pixelSize: root.theme.smallSize }
					anchors.verticalCenter: parent.verticalCenter
				}
			}
			BarLabel {
				visible: root.notifications.all.length > 0
				theme: root.theme
				text: "Clear all"
				font.pixelSize: root.theme.smallSize
				color: clear.containsMouse ? root.theme.colAccent : root.theme.colMuted
				anchors { right: parent.right; verticalCenter: parent.verticalCenter }
				MouseArea {
					id: clear
					anchors { fill: parent; margins: -6 }
					hoverEnabled: true
					onClicked: root.notifications.clear(root.notifications.all)
				}
			}
		}

		BarLabel {
			visible: root.notifications.all.length === 0
			theme: root.theme
			text: "No notifications"
			color: root.theme.colMuted
			font.bold: false
			anchors.centerIn: parent
		}

		Flickable {
			anchors { left: header.left; right: header.right; top: tools.bottom; bottom: parent.bottom; topMargin: 12; bottomMargin: 12 }
			contentHeight: groups.height
			clip: true
			boundsBehavior: Flickable.StopAtBounds
			Column {
				id: groups
				width: parent.width
				spacing: 16
				Repeater {
					model: ScriptModel { values: root.notifications.groups; objectProp: "name" }
					NotificationGroup {
						required property var modelData
						width: groups.width
						theme: root.theme
						notifications: root.notifications
						name: modelData.name
						now: root.now
					}
				}
			}
		}
	}
}
