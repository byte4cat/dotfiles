import Quickshell
import QtQuick

// Window below an item of the bar. The content only exists while it is shown.
PopupWindow {
	id: root

	required property var theme
	required property Item target
	default required property Component content

	anchor.item: target
	anchor.edges: Edges.Bottom | Edges.Left
	anchor.gravity: Edges.Bottom | Edges.Right
	anchor.margins.top: 8
	implicitWidth: Math.max(1, loader.implicitWidth + 28)
	implicitHeight: Math.max(1, loader.implicitHeight + 24)
	color: "transparent"

	Rectangle {
		anchors.fill: parent
		color: root.theme.colBg
		border { width: 1; color: root.theme.colDim }
		radius: root.theme.radiusPopup

		Loader {
			id: loader
			anchors.centerIn: parent
			active: root.visible
			sourceComponent: root.content
		}
	}
}
