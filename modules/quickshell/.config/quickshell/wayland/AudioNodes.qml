import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Audio devices, and the programs that play or record.
Scope {
	id: root

	readonly property var nodes: Pipewire.nodes.values.filter(node => node.audio)
	readonly property var streams: nodes.filter(node => node.isStream)
	readonly property var outputs: nodes.filter(node => !node.isStream && node.isSink)
	readonly property var inputs: nodes.filter(node => !node.isStream && !node.isSink)
	// A program may play several streams, e.g. one for every tab
	readonly property var players: [...new Set(streams.filter(node => node.type === PwNodeType.AudioOutStream).map(nameOf))].sort()
	readonly property var listeners: [...new Set(streams.filter(usesMicrophone).map(nameOf))].sort()

	PwObjectTracker { objects: root.nodes }

	function appOf(node: PwNode): string { return node.properties["application.name"] ?? "" }
	function nameOf(node: PwNode): string { return displayName(appOf(node) || node.name) }
	// Names that say nothing to people, or carry too much
	function displayName(app: string): string {
		const name = app.match(/^PipeWire ALSA \[(.+)\]$/)?.[1] ?? app
		if (name.startsWith("ZOOM")) return "Zoom"
		if (name.startsWith("voxtype")) return "voxtype" // one program for every kind of CPU
		if (/^\d+\.\d+\.\d+$/.test(name)) return "Claude Code" // its program file is named by version
		return ({ "ringrtc": "Signal", "Chromium input": "Chromium" })[name] ?? name
	}
	function streamsOf(player: string): var {
		return streams.filter(node => node.type === PwNodeType.AudioOutStream && nameOf(node) === player)
	}
	// Level meters and recordings of the speakers are also input streams.
	// voxtype shows by itself when it listens.
	function usesMicrophone(node: PwNode): bool {
		return node.type === PwNodeType.AudioInStream && node.properties["stream.monitor"] !== "true"
			&& node.properties["stream.capture.sink"] !== "true" && nameOf(node) !== "voxtype"
	}
}
