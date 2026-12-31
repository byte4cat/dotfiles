import Quickshell
import Quickshell.Services.Mpris
import QtQuick

// Time-synced lyrics of the song that is playing, from lrclib.net. Only the
// players below are looked up: browsers report every video they play.
Scope {
	id: root

	readonly property var musicPlayers: ["spotify"] // start of the MPRIS identity, lower case
	readonly property string server: "https://lrclib.net"
	readonly property int timeoutMs: 15000

	readonly property var player: {
		const players = Mpris.players.values.filter(player =>
			musicPlayers.some(name => player.identity.toLowerCase().startsWith(name)))
		return players.find(player => player.isPlaying) ?? players[0] ?? null
	}
	readonly property bool playing: player?.isPlaying ?? false
	readonly property string title: player?.trackTitle ?? ""
	readonly property string artist: player?.trackArtist ?? ""
	property bool enabled: true // songs are only looked up while this is set
	// Advertisements have no artist
	readonly property bool available: title !== "" && artist !== ""
	readonly property string track: enabled && available ? title + "\n" + artist : ""

	property var lines: [] // { time in seconds, text }, by time
	property int current: -1 // index in lines, -1 before the first one
	property real position: 0 // in seconds
	property bool followPosition: false // also without lyrics
	property var cache: ({})
	property var request: null

	function lineAt(index: int): string {
		return lines[index]?.text ?? ""
	}

	function parse(text: string): var {
		const parsed = []
		for (const line of text.split("\n")) {
			const match = line.match(/^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$/)
			// A line without text marks an instrumental part
			if (match) parsed.push({ time: Number(match[1]) * 60 + Number(match[2]), text: match[3] || "♪" })
		}
		return parsed.sort((a, b) => a.time - b.time)
	}

	function updateCurrent(): void {
		position = player?.position ?? 0
		const next = lines.findIndex(line => line.time > position)
		current = next < 0 ? lines.length - 1 : next - 1
	}

	function show(newLines: var): void {
		lines = newLines
		updateCurrent()
	}

	// Calls back with the parsed answer, or null when there is none
	function get(path: string, query: var, done: var): void {
		const parameters = Object.keys(query).map(key => key + "=" + encodeURIComponent(query[key])).join("&")
		const xhr = new XMLHttpRequest()
		request = xhr
		xhr.onreadystatechange = () => {
			if (xhr.readyState !== XMLHttpRequest.DONE || request !== xhr) return
			request = null
			timeout.stop()
			done(xhr.status === 200 ? JSON.parse(xhr.responseText) : null)
		}
		xhr.open("GET", server + path + "?" + parameters)
		xhr.send()
		timeout.restart()
	}

	function lookUp(): void {
		request = null // the answer for the previous song is not wanted anymore
		show([])
		if (track === "") return
		const wanted = track
		if (cache[wanted] !== undefined) {
			show(cache[wanted])
			return
		}
		const length = player.length
		const finish = text => {
			cache[wanted] = parse(text ?? "")
			if (track === wanted) show(cache[wanted])
		}
		const query = { artist_name: artist, track_name: title }
		get("/api/get", Object.assign({ album_name: player.trackAlbum, duration: Math.round(length) }, query), exact => {
			if (exact?.syncedLyrics) {
				finish(exact.syncedLyrics)
				return
			}
			// Other releases of a song only fit when they are about as long
			get("/api/search", query, songs => finish((songs ?? [])
				.filter(song => song.syncedLyrics && Math.abs(song.duration - length) <= 3)
				.sort((a, b) => Math.abs(a.duration - length) - Math.abs(b.duration - length))[0]?.syncedLyrics))
		})
	}

	// Players change title, artist and length one after the other
	onTrackChanged: settle.restart()
	Timer { id: settle; interval: 500; onTriggered: root.lookUp() }
	Timer {
		id: timeout
		interval: root.timeoutMs
		onTriggered: {
			const xhr = root.request
			root.request = null
			xhr?.abort()
		}
	}
	Timer {
		interval: 200
		running: root.playing && (root.lines.length > 0 || root.followPosition)
		repeat: true
		triggeredOnStart: true
		onTriggered: root.updateCurrent()
	}
}
