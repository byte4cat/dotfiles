import Quickshell
import QtQuick

// Round button with an icon that starts a program; hovering tells what it does.
Rectangle {
	id: root

	required property var theme
	required property string icon
	required property string hint
	property var command: []
	signal used()

	width: 30
	height: 30
	radius: 15
	color: area.containsMouse ? Qt.alpha(theme.colAccent, 0.2) : "transparent"

	Text {
		text: root.icon
		color: area.containsMouse ? root.theme.colAccent : root.theme.colMuted
		font { family: root.theme.fontFamily; pixelSize: root.theme.buttonIconSize }
		anchors.centerIn: parent
	}
	MouseArea {
		id: area
		anchors.fill: parent
		hoverEnabled: true
		onClicked: {
			root.used()
			start.start()
		}
	}
	// After the window is gone, so it is not on the screenshot
	Timer {
		id: start
		interval: 400
		onTriggered: if (root.command.length > 0) Quickshell.execDetached(root.command)
	}
	HoverPopup {
		visible: area.containsMouse
		theme: root.theme
		target: root
		BarLabel { theme: root.theme; text: root.hint; font { bold: false; pixelSize: root.theme.captionSize } }
	}
}
