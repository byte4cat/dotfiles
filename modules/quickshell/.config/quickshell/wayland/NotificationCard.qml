import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import QtQuick

// One notification. Click: open what it is about, or the stack it is on top of;
// middle click or the cross: dismiss.
Rectangle {
	id: root

	required property var theme
	required property Notifications notifications
	required property Notification notification
	required property date now
	property bool showApp: true
	property int maxLines: 4
	property bool onStack: false
	property real backgroundOpacity: 1
	signal stackOpened()
	readonly property bool hovered: hover.hovered
	readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
	readonly property string picture: {
		if (!notification) return ""
		if (notification.image !== "") return notification.image
		return notification.appIcon === "" ? "" : Quickshell.iconPath(notification.appIcon, true)
	}
	readonly property var buttons: notification?.actions.filter(action => action.identifier !== "default" && action.text !== "") ?? []

	implicitHeight: content.height + 22
	radius: theme.radiusPopup
	color: Qt.alpha(hovered ? Qt.tint(theme.colBg, Qt.alpha(theme.colFg, 0.05)) : theme.colBg, backgroundOpacity)
	border { width: 1; color: critical ? theme.colCritical : theme.colDim }

	HoverHandler { id: hover }
	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.LeftButton | Qt.MiddleButton
		onClicked: mouse => {
			if (mouse.button === Qt.MiddleButton) root.notification.dismiss()
			else if (root.onStack) root.stackOpened()
			else root.notifications.activate(root.notification)
		}
	}

	ClippingRectangle {
		id: icon
		visible: root.picture !== ""
		x: 12
		y: 12
		width: visible ? 36 : 0
		height: 36
		radius: root.theme.radiusButton
		color: "transparent"
		Image {
			anchors.fill: parent
			source: root.picture
			sourceSize { width: 72; height: 72 }
			fillMode: Image.PreserveAspectFit
			asynchronous: true
		}
	}

	Column {
		id: content
		anchors { left: icon.right; right: parent.right; top: parent.top; leftMargin: icon.visible ? 12 : 0; rightMargin: 12; topMargin: 11 }
		spacing: 3

		Item {
			width: parent.width
			height: 18
			BarLabel {
				theme: root.theme
				textFormat: Text.PlainText
				text: root.notification?.summary ?? ""
				font.pixelSize: root.theme.fontSize
				color: root.critical ? root.theme.colCritical : root.theme.colFg
				elide: Text.ElideRight
				anchors { left: parent.left; right: side.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
			}
			BarLabel {
				id: side
				theme: root.theme
				textFormat: Text.PlainText
				readonly property string app: root.showApp ? (root.notification?.appName ?? "") + " · " : ""
				text: root.hovered ? "󰅖" : app + (root.notification ? root.notifications.age(root.notification, root.now) : "")
				color: close.containsMouse ? root.theme.colCritical : root.theme.colMuted
				font { bold: false; pixelSize: root.hovered ? root.theme.iconSize : root.theme.captionSize }
				elide: Text.ElideRight
				width: Math.min(implicitWidth, 130)
				anchors { right: parent.right; verticalCenter: parent.verticalCenter }
				MouseArea {
					id: close
					enabled: root.hovered
					anchors { fill: parent; margins: -6 }
					hoverEnabled: true
					onClicked: root.notification.dismiss()
				}
			}
		}
		BarLabel {
			visible: text !== ""
			theme: root.theme
			// Images in the text could load anything from anywhere
			text: (root.notification?.body ?? "").replace(/<img[^>]*>/gi, "").replace(/\n/g, "<br>").trim()
			textFormat: Text.StyledText
			linkColor: root.theme.colAccent
			onLinkActivated: link => Qt.openUrlExternally(link)
			font { bold: false; pixelSize: root.theme.smallSize }
			opacity: 0.8
			width: parent.width
			wrapMode: Text.Wrap
			maximumLineCount: root.maxLines
			elide: Text.ElideRight
		}
		Row {
			visible: root.buttons.length > 0
			topPadding: 6
			spacing: 8
			Repeater {
				model: root.buttons
				Rectangle {
					id: button
					required property NotificationAction modelData
					width: Math.min(label.implicitWidth + 24, 150)
					height: 26
					radius: root.theme.radiusButton
					color: Qt.alpha(root.theme.colAccent, area.containsMouse ? 0.32 : 0.16)
					BarLabel {
						id: label
						theme: root.theme
						textFormat: Text.PlainText
						text: button.modelData.text
						font.pixelSize: root.theme.captionSize
						width: Math.min(implicitWidth, button.width - 12)
						elide: Text.ElideRight
						anchors.centerIn: parent
					}
					MouseArea {
						id: area
						anchors.fill: parent
						hoverEnabled: true
						onClicked: button.modelData.invoke()
					}
				}
			}
		}
	}
}
