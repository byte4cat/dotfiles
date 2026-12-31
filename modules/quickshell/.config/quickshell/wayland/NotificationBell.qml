import QtQuick

// Unread notifications. Click: open the center; right click: do not disturb.
Item {
	id: root

	required property var theme
	required property Notifications notifications
	readonly property int count: notifications.unread.length

	implicitWidth: row.width
	implicitHeight: 24

	Row {
		id: row
		spacing: 5
		anchors.verticalCenter: parent.verticalCenter
		Text {
			text: root.notifications.quiet ? "󰂛" : "󰂚"
			color: area.containsMouse || root.count > 0 ? root.theme.colAccent : root.theme.colMuted
			font { family: root.theme.fontFamily; pixelSize: root.theme.fontSize + 2 }
			anchors.verticalCenter: parent.verticalCenter
		}
		BarLabel {
			visible: root.count > 0
			theme: root.theme
			text: root.count > 99 ? "99+" : root.count
			color: root.theme.colAccent
			anchors.verticalCenter: parent.verticalCenter
		}
	}
	MouseArea {
		id: area
		anchors { fill: parent; margins: -5 }
		hoverEnabled: true
		acceptedButtons: Qt.LeftButton | Qt.RightButton
		onClicked: mouse => {
			if (mouse.button === Qt.RightButton) root.notifications.quiet = !root.notifications.quiet
			else root.notifications.toggleCenter()
		}
	}
}
