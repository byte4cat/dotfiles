import Quickshell
import Quickshell.Io
import QtQuick

// The latest saved meetings and their summaries, see byte4work-meeting-list.
Scope {
	id: root

	property bool shown: false // someone looks at it
	property var meetings: []
	signal loaded()

	function load(): void { listProcess.running = true }
	function openFolder(meeting: var): void { Quickshell.execDetached(["xdg-open", meeting.dir]) }
	function openAll(): void { Quickshell.execDetached(["xdg-open", meetings[0].dir.replace(/\/[^\/]*$/, "")]) }
	function openSummary(meeting: var): void { Quickshell.execDetached(["xdg-open", meeting.dir + "/summary.md"]) }
	// Tells with notifications how it goes
	function summarize(meeting: var): void {
		Quickshell.execDetached(["byte4work-meeting-saved", "--summarize", meeting.dir])
		meetings = meetings.map(other => other.dir === meeting.dir ? Object.assign({}, other, { summary: "running" }) : other)
		refreshTimer.restart()
	}

	// The time of the day in the title is only there to name the folder
	function name(meeting: var): string { return meeting.title.replace(/ \d{4}$/, "") }
	function when(meeting: var, now: date): string {
		const start = new Date(meeting.started_at)
		const midnight = new Date(now.getFullYear(), now.getMonth(), now.getDate())
		const yesterday = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 1)
		const locale = Qt.locale("en_US")
		const day = start >= midnight ? "Today" : start >= yesterday ? "Yesterday" : start.toLocaleString(locale, "MMM d")
		const minutes = Math.round(meeting.duration_secs / 60)
		return day + " " + start.toLocaleString(locale, "HH:mm") + " · " + (minutes < 1 ? "under 1 min" : minutes + " min")
	}

	Process {
		id: listProcess
		command: ["byte4work-meeting-list"]
		stdout: StdioCollector {
			onStreamFinished: {
				const latest = JSON.parse(text || "[]")
				// A popup that grows is drawn stretched
				const next = root.shown ? latest.slice(0, root.meetings.length) : latest
				// New entries would lose the click that is being made
				if (JSON.stringify(next) !== JSON.stringify(root.meetings)) root.meetings = next
				root.loaded()
			}
		}
	}
	Timer {
		id: refreshTimer
		interval: 1500
		running: root.shown
		repeat: true
		onTriggered: root.load()
	}
}
