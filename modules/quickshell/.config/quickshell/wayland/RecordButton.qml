import Quickshell
import QtQuick

// Click: window to record, or to pause and stop, with the latest meetings. Lit
// during a call that is not recorded. The red dot blinks when the call is gone:
// paused until it is back.
Item {
	id: root

	required property var theme
	required property Recorder recorder
	property bool opening: false // the list is on its way

	implicitWidth: row.width
	implicitHeight: 24

	Row {
		id: row
		spacing: 6
		anchors.verticalCenter: parent.verticalCenter
		Text {
			visible: !root.recorder.recording || (root.recorder.paused && !root.recorder.waiting)
			text: root.recorder.paused ? "󰏤" : "󰻂"
			color: area.containsMouse || (!root.recorder.recording && root.recorder.call !== null) ? root.theme.colAccent : root.theme.colMuted
			font { family: root.theme.fontFamily; pixelSize: root.theme.iconSize }
			anchors.verticalCenter: parent.verticalCenter
		}
		Rectangle {
			id: dot
			property bool lit: true
			visible: root.recorder.recording && (!root.recorder.paused || root.recorder.waiting)
			opacity: lit || !root.recorder.waiting ? 1 : 0.15
			width: 9
			height: 9
			radius: 4.5
			color: root.theme.colCritical
			anchors.verticalCenter: parent.verticalCenter
			// Steps, no fading: that would keep the GPU busy
			Timer {
				interval: 600
				running: root.recorder.waiting
				repeat: true
				onTriggered: dot.lit = !dot.lit
			}
		}
		BarLabel {
			visible: root.recorder.recording
			theme: root.theme
			text: root.recorder.timeText()
			color: root.recorder.paused ? root.theme.colMuted : root.theme.colFg
			anchors.verticalCenter: parent.verticalCenter
		}
	}
	MouseArea {
		id: area
		anchors { fill: parent; margins: -5 }
		hoverEnabled: true
		// Opens once the list is there, so that it does not grow
		onClicked: {
			if (panel.visible) panel.visible = false
			else {
				root.opening = true
				meetingList.load()
			}
		}
	}

	MeetingList {
		id: meetingList
		shown: panel.visible
		onLoaded: {
			if (root.opening) panel.visible = true
			root.opening = false
		}
	}
	HoverPopup {
		visible: area.containsMouse && !panel.visible && !root.recorder.recording
		theme: root.theme
		target: root
		BarLabel { theme: root.theme; text: "Meetings"; font { bold: false; pixelSize: root.theme.captionSize } }
	}
	Connections {
		target: root.recorder
		function onRecordingChanged() { panel.visible = false }
	}
	HoverPopup {
		id: panel
		theme: root.theme
		target: root
		grabFocus: true
		anchor.edges: Edges.Bottom | Edges.Right
		anchor.gravity: Edges.Bottom | Edges.Left

		MeetingsPanel {
			theme: root.theme
			recorder: root.recorder
			list: meetingList
			onDone: panel.visible = false
		}
	}
}
