import Quickshell
import QtQuick

// There during a call and while recording. Click: record the call, or open the
// window to pause and stop. The red dot blinks when the call is gone: paused until
// it is back.
Item {
	id: root

	required property var theme
	required property Recorder recorder

	visible: recorder.recording || recorder.call !== null
	implicitWidth: row.width
	implicitHeight: 24

	Row {
		id: row
		spacing: 6
		anchors.verticalCenter: parent.verticalCenter
		Text {
			visible: !root.recorder.recording || (root.recorder.paused && !root.recorder.waiting)
			text: root.recorder.paused ? "󰏤" : "󰻂"
			color: area.containsMouse ? root.theme.colAccent : root.theme.colMuted
			font { family: root.theme.fontFamily; pixelSize: root.theme.fontSize + 2 }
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
		onClicked: {
			if (root.recorder.recording) controls.visible = !controls.visible
			else root.recorder.start()
		}
	}

	HoverPopup {
		visible: area.containsMouse && !root.recorder.recording
		theme: root.theme
		target: root
		BarLabel { theme: root.theme; text: "Record " + root.recorder.callTitle; font { bold: false; pixelSize: 12 } }
	}
	Connections {
		target: root.recorder
		function onRecordingChanged() { if (!root.recorder.recording) controls.visible = false }
	}
	HoverPopup {
		id: controls
		theme: root.theme
		target: root
		grabFocus: true
		anchor.edges: Edges.Bottom | Edges.Right
		anchor.gravity: Edges.Bottom | Edges.Left

		Column {
			spacing: 12
			BarLabel {
				theme: root.theme
				textFormat: Text.PlainText
				text: root.recorder.title
				width: buttons.width
				elide: Text.ElideRight
			}
			BarLabel {
				visible: root.recorder.waiting
				theme: root.theme
				text: "Call ended, saving soon"
				color: root.theme.colMuted
				font { bold: false; pixelSize: 12 }
			}
			Row {
				id: buttons
				spacing: 8
				// There is no way back, so it takes a second click
				TextButton {
					id: discardButton
					property bool asked: false
					theme: root.theme
					text: asked ? "Confirm?" : "Discard"
					tint: asked ? root.theme.colCritical : root.theme.colMuted
					onUsed: {
						if (!asked) {
							asked = true
							return
						}
						controls.visible = false
						root.recorder.discard()
					}
					Timer {
						interval: 4000
						running: discardButton.asked
						onTriggered: discardButton.asked = false
					}
				}
				TextButton {
					theme: root.theme
					text: root.recorder.paused ? "Resume" : "Pause"
					onUsed: root.recorder.togglePause()
				}
				TextButton {
					theme: root.theme
					text: "Stop"
					tint: root.theme.colCritical
					onUsed: {
						controls.visible = false
						root.recorder.stop()
					}
				}
			}
		}
	}
}
