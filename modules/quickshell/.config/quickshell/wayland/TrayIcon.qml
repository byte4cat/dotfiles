import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

// Icon of a program. Left click: what the program does with it. Right click: its menu.
MouseArea {
	id: root

	required property SystemTrayItem item
	signal activated()

	implicitWidth: 20
	implicitHeight: 20
	acceptedButtons: Qt.LeftButton | Qt.RightButton
	onClicked: mouse => {
		if (mouse.button === Qt.RightButton && item.hasMenu) {
			menuAnchor.open()
		} else {
			item.activate()
			root.activated()
		}
	}

	Image {
		anchors.fill: parent
		source: root.item.icon
		fillMode: Image.PreserveAspectFit
	}

	QsMenuAnchor {
		id: menuAnchor
		menu: root.item.menu

		anchor.window: root.QsWindow.window
		anchor.onAnchoring: {
			const window = root.QsWindow.window
			menuAnchor.anchor.rect = window.contentItem.mapFromItem(root, 0, root.height, root.width, root.height)
		}
	}
}
