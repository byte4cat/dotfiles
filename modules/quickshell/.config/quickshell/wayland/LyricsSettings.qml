import Quickshell
import Quickshell.Io
import QtQuick

// How the lyrics are shown, picked in their menu and kept across restarts.
Scope {
	readonly property var modes: [
		{ value: "one", label: "1 line" },
		{ value: "two", label: "2 lines" },
		{ value: "off", label: "Off" }
	]
	property alias mode: stored.mode

	FileView {
		path: Quickshell.statePath("lyrics.json")
		blockLoading: true
		printErrors: false // does not exist until something is picked
		onAdapterUpdated: writeAdapter()

		JsonAdapter {
			id: stored
			property string mode: "two"
		}
	}
}
