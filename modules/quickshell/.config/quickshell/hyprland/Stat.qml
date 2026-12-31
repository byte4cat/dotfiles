import QtQuick

// Icon and percentage. Stays quiet until the value needs attention; hovering
// shows the details.
Row {
	id: root

	required property var theme
	required property string icon
	required property int percent
	property int warnPercent: 101
	property int criticalPercent: 101
	property Component details: null
	readonly property alias hovered: hover.hovered

	readonly property color valueColor: percent >= criticalPercent ? theme.colCritical
		: percent >= warnPercent ? theme.colWarning : theme.colFg

	spacing: 6

	Text {
		text: root.icon
		color: root.percent >= root.warnPercent ? root.valueColor : root.theme.colMuted
		font { family: root.theme.fontFamily; pixelSize: root.theme.fontSize + 2 }
		anchors.verticalCenter: parent.verticalCenter
	}
	Text {
		// Room for two digits, so the bar does not move with every change
		width: Math.max(implicitWidth, digits.width)
		horizontalAlignment: Text.AlignRight
		text: root.percent + "%"
		color: root.valueColor
		font: digits.font
		anchors.verticalCenter: parent.verticalCenter
	}
	TextMetrics {
		id: digits
		text: "00%"
		font { family: root.theme.fontFamily; pixelSize: root.theme.fontSize; bold: true }
	}

	HoverHandler { id: hover }
	HoverPopup {
		visible: hover.hovered && root.details !== null
		theme: root.theme
		target: root
		content: root.details
	}
}
