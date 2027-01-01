import Quickshell.Services.Pipewire
import QtQuick

// Output volume: scroll to change it, click for devices and programs, middle
// click to mute.
Item {
	id: root

	required property var theme
	required property AudioNodes nodes
	readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
	readonly property bool muted: audio?.muted ?? false
	readonly property real step: 0.05

	visible: audio !== null
	implicitWidth: stat.implicitWidth
	implicitHeight: stat.implicitHeight

	Stat {
		id: stat
		theme: root.theme
		icon: root.muted ? "󰝟" : percent < 34 ? "󰕿" : percent < 67 ? "󰖀" : "󰕾"
		percent: Math.round((root.audio?.volume ?? 0) * 100)
		opacity: root.muted ? 0.5 : 1
		details: panel.visible ? null : deviceName
	}
	Component {
		id: deviceName
		BarLabel {
			theme: root.theme
			text: (Pipewire.defaultAudioSink?.description ?? "") + (root.muted ? " (muted)" : "")
		}
	}
	AudioPanel {
		id: panel
		theme: root.theme
		target: root
		audio: root.nodes
	}

	// No TapHandler: it misses clicks while the panel is open
	MouseArea {
		anchors.fill: parent
		acceptedButtons: Qt.LeftButton | Qt.MiddleButton
		onClicked: mouse => {
			if (mouse.button === Qt.MiddleButton) root.audio.muted = !root.audio.muted
			else panel.visible = !panel.visible
		}
	}
	WheelHandler {
		acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
		onWheel: event => {
			const change = event.angleDelta.y / 120 * root.step
			root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + change))
		}
	}
}
