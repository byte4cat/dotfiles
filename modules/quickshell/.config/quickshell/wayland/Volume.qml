import Quickshell.Services.Pipewire
import QtQuick

// Output volume: scroll to change it, click to mute.
Stat {
	id: root

	readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
	readonly property bool muted: audio?.muted ?? false
	readonly property real step: 0.05

	visible: audio !== null
	icon: muted ? "󰝟" : percent < 34 ? "󰕿" : percent < 67 ? "󰖀" : "󰕾"
	percent: Math.round((audio?.volume ?? 0) * 100)
	opacity: muted ? 0.5 : 1
	details: BarLabel {
		theme: root.theme
		text: (Pipewire.defaultAudioSink?.description ?? "") + (root.muted ? " (muted)" : "")
	}

	PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

	TapHandler { onTapped: root.audio.muted = !root.audio.muted }
	WheelHandler {
		acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
		onWheel: event => {
			const change = event.angleDelta.y / 120 * root.step
			root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + change))
		}
	}
}
