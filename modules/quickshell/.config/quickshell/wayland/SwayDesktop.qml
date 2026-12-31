import Quickshell
import Quickshell.I3
import Quickshell.Io
import QtQuick

// What the bar needs from Sway. HyprlandDesktop offers the same.
Scope {
	id: root

	// Empty on a workspace without windows
	property string windowState: ""
	property var occupied: [] // workspace numbers
	// Sway does not tell where the pointer is
	readonly property var pointerCommand: []

	function isFocused(number: int): bool {
		return I3.focusedWorkspace?.number === number
	}
	function isOccupied(number: int): bool {
		return occupied.includes(number)
	}
	function isUrgent(number: int): bool {
		return I3.workspaces.values.find(w => w.number === number)?.urgent ?? false
	}
	function focusWorkspace(number: int): void {
		I3.dispatch("workspace number " + number)
	}

	function childrenOf(node: var): var {
		return [...(node.nodes ?? []), ...(node.floating_nodes ?? [])]
	}

	// Along the last focused child: "focused" is on no window while a menu has the keyboard
	function stateOfFocused(tree: var): string {
		let node = tree
		let floating = false
		let fullscreen = false
		while (true) {
			const next = childrenOf(node).find(child => child.id === node.focus[0])
			if (!next) break
			node = next
			if (node.type === "floating_con") floating = true
			if (["con", "floating_con"].includes(node.type) && node.fullscreen_mode > 0) fullscreen = true
		}
		if (!["con", "floating_con"].includes(node.type)) return ""
		return fullscreen ? "Fullscreen" : floating ? "Floating" : "Tiled"
	}

	function readTree(tree: var): void {
		windowState = stateOfFocused(tree)
		const workspaces = [].concat(...tree.nodes.map(output => output.nodes))
		occupied = workspaces.filter(workspace => childrenOf(workspace).length > 0).map(workspace => workspace.num)
	}

	I3IpcListener {
		subscriptions: ["window", "workspace"]
		onIpcEvent: event => {
			// Titles change all the time and do not matter here
			if (event.type !== "window" || !["title", "mark", "urgent"].includes(JSON.parse(event.data).change)) settle.restart()
		}
	}
	// One change sends several events
	Timer {
		id: settle
		interval: 30
		onTriggered: treeProcess.running = true
	}
	Process {
		id: treeProcess
		running: true
		command: ["swaymsg", "-t", "get_tree", "--raw"]
		stdout: StdioCollector { onStreamFinished: root.readTree(JSON.parse(text)) }
	}
}
