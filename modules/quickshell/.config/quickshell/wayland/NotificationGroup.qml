import Quickshell
import QtQuick

// The notifications of one program: the newest, and the others on request.
Column {
	id: root

	required property var theme
	required property Notifications notifications
	required property string name
	required property date now
	property bool expanded: false
	readonly property var own: notifications.groups.find(group => group.name === name)?.notifications ?? []

	spacing: 6

	Item {
		width: parent.width
		height: 20
		BarLabel {
			theme: root.theme
			textFormat: Text.PlainText
			text: root.name
			color: root.theme.colMuted
			font.pixelSize: 13
			width: Math.min(implicitWidth, 200)
			elide: Text.ElideRight
			anchors.verticalCenter: parent.verticalCenter
		}
		Row {
			spacing: 14
			anchors { right: parent.right; verticalCenter: parent.verticalCenter }
			BarLabel {
				visible: root.own.length > 1
				theme: root.theme
				text: root.expanded ? "Show less" : "+" + (root.own.length - 1) + " more"
				color: more.containsMouse ? root.theme.colAccent : root.theme.colMuted
				font { bold: false; pixelSize: 12 }
				MouseArea {
					id: more
					anchors { fill: parent; margins: -5 }
					hoverEnabled: true
					onClicked: root.expanded = !root.expanded
				}
			}
			BarLabel {
				theme: root.theme
				text: "Clear"
				color: clear.containsMouse ? root.theme.colAccent : root.theme.colMuted
				font { bold: false; pixelSize: 12 }
				MouseArea {
					id: clear
					anchors { fill: parent; margins: -5 }
					hoverEnabled: true
					onClicked: root.notifications.clear(root.own)
				}
			}
		}
	}
	Repeater {
		model: ScriptModel { values: root.expanded ? root.own : root.own.slice(0, 1) }
		NotificationCard {
			required property var modelData
			width: root.width
			theme: root.theme
			notifications: root.notifications
			notification: modelData
			now: root.now
			showApp: false
			maxLines: 8
		}
	}
}
