import QtQuick

// Drag, click or scroll to change a volume.
Item {
	id: root

	required property var theme
	required property real value // 0 to 1, more when a program amplifies
	property bool muted: false
	readonly property int knobSize: 12
	readonly property real step: 0.05
	readonly property real shown: Math.max(0, Math.min(1, value))
	readonly property color valueColor: muted ? theme.colMuted : theme.colAccent
	signal moved(value: real)

	height: 20

	UsageBar {
		theme: root.theme
		height: 4
		anchors.verticalCenter: parent.verticalCenter
		parts: [{ fraction: (knob.x + knob.width / 2) / Math.max(1, root.width), color: root.valueColor }]
	}
	Rectangle {
		id: knob
		x: root.shown * (root.width - width)
		width: root.knobSize
		height: root.knobSize
		radius: width / 2
		color: root.valueColor
		anchors.verticalCenter: parent.verticalCenter
	}
	MouseArea {
		anchors.fill: parent
		onPressed: mouse => move(mouse.x)
		onPositionChanged: mouse => move(mouse.x)
		function move(x: real): void {
			root.moved(Math.max(0, Math.min(1, (x - root.knobSize / 2) / (root.width - root.knobSize))))
		}
	}
	WheelHandler {
		acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
		onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + event.angleDelta.y / 120 * root.step)))
	}
}
