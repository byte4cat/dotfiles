import QtQuick

// Start or control a recording, and the latest meetings below.
Column {
	id: root

	required property var theme
	required property Recorder recorder
	required property MeetingList list
	signal done()

	readonly property int rowHeight: 44
	readonly property bool recording: recorder.recording

	width: 364
	spacing: 12

	// Not recording
	Item {
		visible: !root.recording
		width: parent.width
		height: recordButton.height
		BarLabel {
			theme: root.theme
			textFormat: Text.PlainText
			text: root.recorder.callTitle || "Meetings"
			elide: Text.ElideRight
			anchors { left: parent.left; right: recordButton.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
		}
		TextButton {
			id: recordButton
			theme: root.theme
			text: "Record"
			tint: root.theme.colCritical
			anchors.right: parent.right
			onUsed: {
				root.done()
				root.recorder.start()
			}
		}
	}

	// Recording
	BarLabel {
		visible: root.recording
		theme: root.theme
		textFormat: Text.PlainText
		text: root.recorder.title
		width: parent.width
		elide: Text.ElideRight
	}
	BarLabel {
		visible: root.recorder.waiting
		theme: root.theme
		text: "Call ended, saving soon"
		color: root.theme.colMuted
		font { bold: false; pixelSize: root.theme.captionSize }
	}
	Row {
		visible: root.recording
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
				root.done()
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
				root.done()
				root.recorder.stop()
			}
		}
	}

	Rectangle {
		width: parent.width
		height: 1
		color: root.theme.colDim
	}
	BarLabel {
		visible: root.list.meetings.length === 0
		theme: root.theme
		text: "No recordings yet"
		color: root.theme.colMuted
		font { bold: false; pixelSize: root.theme.smallSize }
	}
	Column {
		visible: root.list.meetings.length > 0
		width: parent.width
		Repeater {
			model: root.list.meetings
			Item {
				id: entry
				required property var modelData
				width: root.width
				height: root.rowHeight

				Column {
					spacing: 2
					anchors { left: parent.left; right: summary.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
					BarLabel {
						theme: root.theme
						textFormat: Text.PlainText
						text: root.list.name(entry.modelData)
						color: folderArea.containsMouse ? root.theme.colAccent : root.theme.colFg
						font.pixelSize: root.theme.smallSize
						width: parent.width
						elide: Text.ElideRight
					}
					BarLabel {
						theme: root.theme
						text: root.list.when(entry.modelData, new Date())
						color: root.theme.colMuted
						font { bold: false; pixelSize: root.theme.captionSize }
					}
				}
				MouseArea {
					id: folderArea
					anchors { left: parent.left; right: summary.left; top: parent.top; bottom: parent.bottom }
					hoverEnabled: true
					onClicked: {
						root.done()
						root.list.openFolder(entry.modelData)
					}
				}
				Item {
					id: summary
					readonly property string availability: entry.modelData.summary
					width: 116
					height: 30
					anchors { right: parent.right; verticalCenter: parent.verticalCenter }
					TextButton {
						visible: summary.availability === "possible" || summary.availability === "ready"
						theme: root.theme
						text: summary.availability === "ready" ? "Summary" : "Summarize"
						tint: summary.availability === "ready" ? root.theme.colAccent : root.theme.colMuted
						onUsed: {
							if (summary.availability === "possible") {
								root.list.summarize(entry.modelData)
								return
							}
							root.done()
							root.list.openSummary(entry.modelData)
						}
					}
					BarLabel {
						visible: summary.availability === "running"
						theme: root.theme
						text: "Summarizing…"
						color: root.theme.colMuted
						font { bold: false; pixelSize: root.theme.smallSize }
						anchors.centerIn: parent
					}
				}
			}
		}
	}
	BarLabel {
		visible: root.list.meetings.length > 0
		theme: root.theme
		text: "Open recordings folder"
		color: allArea.containsMouse ? root.theme.colAccent : root.theme.colMuted
		font { bold: false; pixelSize: root.theme.captionSize }
		MouseArea {
			id: allArea
			anchors { fill: parent; margins: -4 }
			hoverEnabled: true
			onClicked: {
				root.done()
				root.list.openAll()
			}
		}
	}
}
