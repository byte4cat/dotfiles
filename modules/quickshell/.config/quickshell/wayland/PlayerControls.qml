import QtQuick

// Buttons and progress of the music player.
Item {
	id: root

	required property var theme
	required property Lyrics lyrics
	readonly property var player: lyrics.player
	readonly property real length: player?.length ?? 0

	function minutes(seconds: real): string {
		const whole = Math.max(0, Math.floor(seconds))
		return Math.floor(whole / 60) + ":" + String(whole % 60).padStart(2, "0")
	}

	component Small: BarLabel {
		theme: root.theme
		textFormat: Text.PlainText
		color: root.theme.colMuted
		font { bold: false; pixelSize: root.theme.captionSize }
	}
	component Control: BarLabel {
		id: control
		signal used()
		theme: root.theme
		width: 44
		height: 30
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
		font.pixelSize: root.theme.playerIconSize
		color: !enabled ? root.theme.colDim : area.containsMouse ? root.theme.colAccent : root.theme.colFg
		MouseArea {
			id: area
			anchors.fill: parent
			hoverEnabled: true
			onClicked: control.used()
		}
	}

	// A click just beside a button is not one on the notch
	MouseArea { anchors.fill: parent }
	Row {
		id: buttons
		anchors.horizontalCenter: parent.horizontalCenter
		spacing: 4
		Control { text: "󰒮"; enabled: root.player?.canGoPrevious ?? false; onUsed: root.player.previous() }
		Control { text: root.lyrics.playing ? "󰏤" : "󰐊"; enabled: root.player?.canTogglePlaying ?? false; onUsed: root.player.togglePlaying() }
		Control { text: "󰒭"; enabled: root.player?.canGoNext ?? false; onUsed: root.player.next() }
	}
	Small { id: elapsed; text: root.minutes(root.lyrics.position); anchors { left: parent.left; bottom: parent.bottom; bottomMargin: 6 } }
	Small { id: total; text: root.minutes(root.length); anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 6 } }
	UsageBar {
		theme: root.theme
		height: 4
		width: undefined
		anchors { left: elapsed.right; right: total.left; margins: 10; verticalCenter: elapsed.verticalCenter }
		parts: [{ fraction: root.length > 0 ? Math.min(1, root.lyrics.position / root.length) : 0, color: root.theme.colAccent }]
	}
}
