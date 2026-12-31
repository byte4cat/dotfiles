import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

// Records meetings with voxtype, which also writes the transcript. Nothing is
// recorded by itself: a call only offers it, once, with a notification.
Scope {
	id: root

	readonly property int endedSeconds: 5 // without the call: pauses, what follows is not the meeting
	readonly property int graceSeconds: 120 // a dropped call that comes back stays one recording
	readonly property int offerSeconds: 5 // a short use of the microphone is no call
	readonly property int offerShownMs: 15000
	readonly property int pollMs: 2000
	readonly property int startSeconds: 20 // to load the model from disk
	readonly property string inPerson: "In-person meeting"

	property string status: "idle" // idle, recording, paused
	readonly property bool recording: status !== "idle"
	readonly property bool paused: status === "paused"
	property string title: ""
	property int seconds: 0 // recorded, without pauses
	property bool ofCall: false // a recording that ends with its call
	property bool waiting: false // paused by itself, until the call is back or graceSeconds are over
	property bool offered: false // this call was offered or recorded already
	property bool started: false // from here, so its title and time are known

	// A program that takes the microphone and plays sound is in a call. Dictation
	// only listens, music only plays.
	readonly property var streams: Pipewire.nodes.values.filter(node => node.isStream && node.audio)
	readonly property var call: {
		const playing = streams.filter(node => node.type === PwNodeType.AudioOutStream).map(appOf)
		return streams.find(node => node.type === PwNodeType.AudioInStream && appOf(node) !== "" && playing.includes(appOf(node))) ?? null
	}
	// Firefox names the Meet tab on what it plays, not on the microphone
	readonly property string callTitle: {
		if (call === null) return ""
		const names = streams.filter(node => appOf(node) === appOf(call)).map(node => node.properties["media.name"] ?? "")
		return names.find(name => name.startsWith("Meet - "))?.slice(7) ?? displayName(appOf(call))
	}

	PwObjectTracker { objects: root.streams }

	function appOf(node: PwNode): string { return node.properties["application.name"] ?? "" }
	// Zoom calls itself "ZOOM VoiceEngine"
	function displayName(app: string): string { return app.startsWith("ZOOM") ? "Zoom" : app }
	// The call of now, or people in the room when there is none
	function start(): void {
		if (recording) return
		title = callTitle || inPerson
		seconds = 0
		started = true
		run(["byte4work-meeting-start", title])
	}
	function togglePause(): void {
		if (waiting) {
			// The meeting goes on without a call that is noticed: only a click ends it
			waiting = false
			ofCall = false
		}
		run(["byte4work-meeting-control", paused ? "resume" : "pause"])
	}
	function waitForCall(): void {
		waiting = true
		run(["byte4work-meeting-control", "pause"])
	}
	// The call may be back before the pause is through
	function resumeWithCall(): void {
		if (!waiting || !paused || call === null) return
		waiting = false
		run(["byte4work-meeting-control", "resume"])
	}
	function discard(): void { run(["byte4work-meeting-discard"]) }
	function stop(): void { run(["byte4work-meeting-control", "stop"]) }

	function run(command: var): void {
		actionProcess.command = command
		actionProcess.running = true
	}
	function followCall(): void {
		if (recording && call !== null && !title.startsWith(inPerson)) ofCall = true
	}
	// A bar that starts during a recording: pauses until then count as recorded
	function resumeFrom(meeting: var): void {
		title = meeting.title ?? inPerson
		seconds = Math.max(0, Math.round((Date.now() - Date.parse(meeting.started_at)) / 1000))
		followCall()
	}

	onCallChanged: {
		followCall()
		resumeWithCall()
	}
	onPausedChanged: resumeWithCall()
	onRecordingChanged: {
		if (call !== null) offered = true
		if (!recording) {
			ofCall = false
			waiting = false
			started = false
		} else if (started) followCall()
		else latestProcess.running = true
	}

	function offer(): void {
		offered = true
		const escaped = callTitle.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
		offerProcess.command = ["notify-send", "--app-name=Meeting recorder", "--icon=audio-input-microphone", "--transient", "--expire-time=" + offerShownMs, "--action=default=Record", "--", "Click to record", escaped]
		offerProcess.running = true
	}
	function fail(reason: string): void {
		const summary = started && !recording ? "Not recording" : "Recorder failed"
		started = started && recording
		waiting = false
		Quickshell.execDetached(["notify-send", "--urgency=critical", "--app-name=Meeting recorder", summary, reason])
	}
	function timeText(): string {
		const pad = value => String(value).padStart(2, "0")
		const hours = Math.floor(seconds / 3600)
		return (hours > 0 ? hours + ":" : "") + pad(Math.floor(seconds / 60) % 60) + ":" + pad(seconds % 60)
	}

	Process {
		id: actionProcess
		stderr: StdioCollector { id: errors }
		onExited: exitCode => {
			if (exitCode !== 0) root.fail(errors.text.trim())
			statusProcess.running = true
		}
	}
	Process {
		id: statusProcess
		running: true
		command: ["byte4work-meeting-control", "status"]
		stdout: StdioCollector { onStreamFinished: if (text !== "") root.status = text.trim() }
	}
	Process {
		id: latestProcess
		command: ["voxtype", "meeting", "list", "--json"]
		stdout: StdioCollector { onStreamFinished: if (text !== "") root.resumeFrom(JSON.parse(text)[0]) }
	}
	Process {
		id: offerProcess
		// The action that was clicked, nothing when it went away by itself
		stdout: StdioCollector { onStreamFinished: if (text.trim() === "default" && root.call !== null) root.start() }
	}
	Timer {
		interval: root.offerSeconds * 1000
		running: root.call !== null && !root.recording && !root.started && !root.offered
		onTriggered: root.offer()
	}
	Timer {
		interval: root.graceSeconds * 1000
		running: root.offered && root.call === null
		onTriggered: root.offered = false
	}
	Timer {
		interval: root.pollMs
		running: root.recording || root.started
		repeat: true
		onTriggered: statusProcess.running = true
	}
	Timer {
		interval: 1000
		running: root.recording && !root.paused
		repeat: true
		onTriggered: root.seconds++
	}
	Timer {
		interval: root.startSeconds * 1000
		running: root.started && !root.recording
		onTriggered: root.fail("voxtype did not start. See: journalctl --user -u voxtype")
	}
	Timer {
		interval: root.endedSeconds * 1000
		running: root.recording && !root.paused && root.ofCall && root.call === null
		onTriggered: root.waitForCall()
	}
	Timer {
		interval: root.graceSeconds * 1000
		running: root.recording && root.ofCall && root.call === null
		onTriggered: root.stop()
	}
}
