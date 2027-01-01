import Quickshell
import QtQuick

// The notifications of one program: the newest on a stack of the others, or all.
Column {
	id: root

	required property var theme
	required property Notifications notifications
	required property string name
	required property date now
	property bool expanded: false
	readonly property bool stacked: !expanded && own.length > 1
	readonly property var own: notifications.groups.find(group => group.name === name)?.notifications ?? []

	spacing: 6

	Connections {
		target: root.notifications
		function onCenterOpenChanged() {
			if (root.notifications.centerOpen) root.expanded = false
		}
	}

	Item {
		width: parent.width
		height: 20
		BarLabel {
			id: program
			theme: root.theme
			textFormat: Text.PlainText
			text: root.name
			color: root.theme.colMuted
			font.pixelSize: root.theme.smallSize
			width: Math.min(implicitWidth, 200)
			elide: Text.ElideRight
			anchors.verticalCenter: parent.verticalCenter
		}
		Rectangle {
			visible: root.own.length > 1
			anchors { left: program.right; leftMargin: 8; verticalCenter: parent.verticalCenter }
			width: Math.max(height, count.implicitWidth + 12)
			height: 18
			radius: 9
			color: Qt.alpha(root.theme.colAccent, 0.2)
			BarLabel {
				id: count
				theme: root.theme
				text: root.own.length
				color: root.theme.colAccent
				font.pixelSize: root.theme.captionSize
				anchors.centerIn: parent
			}
		}
		Row {
			spacing: 14
			anchors { right: parent.right; verticalCenter: parent.verticalCenter }
			BarLabel {
				visible: root.own.length > 1
				theme: root.theme
				text: root.expanded ? "Show less" : "Show all"
				color: more.containsMouse ? root.theme.colAccent : root.theme.colMuted
				font { bold: false; pixelSize: root.theme.captionSize }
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
				font { bold: false; pixelSize: root.theme.captionSize }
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
		Item {
			id: entry
			required property var modelData
			// Edges of the cards below, two at most
			readonly property int below: root.stacked ? Math.min(root.own.length - 1, 2) : 0
			readonly property int edge: 7
			width: root.width
			height: card.height + below * edge

			Repeater {
				model: entry.below
				Rectangle {
					required property int index
					readonly property int depth: entry.below - index // the lowest first
					x: 10 * depth
					y: entry.edge * depth
					width: entry.width - 2 * x
					height: card.height
					radius: card.radius
					color: Qt.tint(root.theme.colBg, Qt.alpha(root.theme.colFg, 0.18 - 0.05 * depth))
					border { width: 1; color: root.theme.colDim }
				}
			}
			NotificationCard {
				id: card
				width: entry.width
				height: implicitHeight
				theme: root.theme
				notifications: root.notifications
				notification: entry.modelData
				now: root.now
				showApp: false
				maxLines: 8
				onStack: root.stacked
				onStackOpened: root.expanded = true
			}
		}
	}
}
