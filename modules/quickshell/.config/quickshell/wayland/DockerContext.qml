import Quickshell
import Quickshell.Io
import QtQuick

// Where docker commands run, this machine or the 9950X. Click to switch. Only
// there on machines that can use both.
Row {
	id: root

	required property var theme
	property string context: "default"
	readonly property bool remote: context === "ws" // as in byte4work-docker-context

	visible: false
	spacing: 6

	Text {
		text: "󰡨"
		color: root.remote ? root.theme.colAccent : root.theme.colMuted
		font { family: root.theme.fontFamily; pixelSize: root.theme.iconSize }
		anchors.verticalCenter: parent.verticalCenter
	}
	BarLabel {
		theme: root.theme
		text: root.remote ? "ws" : "local"
		anchors.verticalCenter: parent.verticalCenter
	}

	Process {
		running: true
		command: ["byte4work-docker-context", "available"]
		onExited: exitCode => root.visible = exitCode === 0
	}
	FileView {
		path: (Quickshell.env("DOCKER_CONFIG") || Quickshell.env("HOME") + "/.docker") + "/config.json"
		watchChanges: true
		printErrors: false // docker makes it when it first has something to keep
		onFileChanged: reload()
		// Without the key it is the default one
		onLoaded: root.context = JSON.parse(text()).currentContext || "default"
	}

	TapHandler { onTapped: Quickshell.execDetached(["byte4work-docker-context", "toggle"]) }
	HoverHandler { id: hover }
	HoverPopup {
		visible: hover.hovered
		theme: root.theme
		target: root
		BarLabel {
			theme: root.theme
			text: root.remote ? "Docker runs on the 9950X" : "Docker runs on this machine"
			font { bold: false; pixelSize: root.theme.captionSize }
		}
	}
}
