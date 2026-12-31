import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

// What the bar needs from Hyprland. SwayDesktop offers the same.
Scope {
	id: root

	// Hyprland.activeToplevel stays empty until the focus changes once, this does not
	readonly property var activeWindow: ToplevelManager.activeToplevel
	readonly property var hyprWindow: activeWindow === null ? null
		: Hyprland.toplevels.values.find(t => t.wayland === activeWindow) ?? null
	// Empty on a workspace without windows
	readonly property string windowState: !hyprWindow?.workspace?.active ? ""
		: hyprWindow.workspace.hasFullscreen ? "Fullscreen"
		: hyprWindow.lastIpcObject.floating ? "Floating" : "Tiled"
	// Prints "x, y"
	readonly property var pointerCommand: ["hyprctl", "cursorpos"]

	function isFocused(number: int): bool {
		return Hyprland.focusedWorkspace?.id === number
	}
	function isOccupied(number: int): bool {
		return (find(number)?.toplevels.values.length ?? 0) > 0
	}
	function isUrgent(number: int): bool {
		return find(number)?.urgent ?? false
	}
	function focusWorkspace(number: int): void {
		Hyprland.dispatch("hl.dsp.focus({ workspace = " + number + " })")
	}

	function find(number: int): var {
		return Hyprland.workspaces.values.find(w => w.id === number) ?? null
	}

	// Hyprland does not announce the floating state with the window itself
	Connections {
		target: Hyprland
		function onRawEvent(event) {
			if (["changefloatingmode", "activewindowv2"].includes(event.name)) Hyprland.refreshToplevels()
		}
	}
}
