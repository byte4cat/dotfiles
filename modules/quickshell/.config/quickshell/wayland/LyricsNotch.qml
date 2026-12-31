import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Shapes

// Lyrics in the middle of the bar, or the song when it is paused or has none.
// The bar grows a notch below its edge for the song with two lines, and for the
// player and a third line while the pointer is on the song. Pointing at what the
// lines cover makes them step aside. Click: play or pause; right click: menu.
Item {
	id: root

	required property var theme
	required property Lyrics lyrics
	required property LyricsSettings settings
	// The parts that take the pointer
	readonly property alias inputArea: target
	readonly property var coverArea: sensor.enabled ? sensor : null
	required property var screen
	required property var desktop
	required property int barHeight
	required property real room // to the nearest item of the bar, from the middle

	readonly property int rowHeight: 23
	readonly property int linesDrop: 2 * rowHeight + 5
	readonly property int playerDrop: 50
	readonly property int maxDrop: linesDrop + rowHeight + playerDrop
	readonly property int corner: 14
	readonly property int coverSize: 22
	readonly property int coverGap: 8
	readonly property bool hasCover: !off && image.status === Image.Ready
	// Cover and song are centred together
	readonly property real songOffset: hasCover ? (coverSize + coverGap) / 2 : 0
	readonly property real lineWidth: width - 2 * 56
	// Only text in the bar itself has to make way for a full tray
	readonly property real barLineWidth: Math.max(0, 2 * room - 24 - 2 * songOffset)

	readonly property bool off: settings.mode === "off"
	readonly property bool synced: lyrics.lines.length > 0
	property bool hovered: false
	// The pointer is where the lines were, on its way to the window behind them
	property bool steppedAside: false
	readonly property bool showPlayer: !off && (hovered || menu.visible)
	readonly property bool showLines: synced && (showPlayer || (settings.mode === "two" && lyrics.playing && !steppedAside))
	property real linesOpened: showLines ? 1 : 0
	property real playerOpened: showPlayer ? 1 : 0
	// Room for the previous line, which comes with the player
	readonly property real previousDrop: linesOpened * playerOpened * rowHeight
	readonly property real drop: linesOpened * linesDrop + previousDrop + playerOpened * playerDrop

	Behavior on linesOpened { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
	Behavior on playerOpened { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

	onShowPlayerChanged: lyrics.followPosition = showPlayer

	visible: lyrics.available
	width: 560
	height: barHeight + drop

	// As solid as the bar where they meet, then the window behind shines through.
	readonly property real bottomOpacity: 0.45 + 0.47 * playerOpened

	Shape {
		id: rounded
		anchors.fill: parent
		preferredRendererType: Shape.CurveRenderer
		readonly property real r: Math.min(root.corner, root.drop / 2)
		visible: root.drop > 0
		ShapePath {
			strokeWidth: -1
			fillGradient: NotchFade { top: root.barHeight; bottom: root.height; barColor: root.theme.colBg; bottomOpacity: root.bottomOpacity }
			startX: 0; startY: root.barHeight
			PathArc { x: rounded.r; y: root.barHeight + rounded.r; radiusX: rounded.r; radiusY: rounded.r }
			PathLine { x: rounded.r; y: root.height - rounded.r }
			PathArc { x: 2 * rounded.r; y: root.height; radiusX: rounded.r; radiusY: rounded.r; direction: PathArc.Counterclockwise }
			PathLine { x: root.width - 2 * rounded.r; y: root.height }
			PathArc { x: root.width - rounded.r; y: root.height - rounded.r; radiusX: rounded.r; radiusY: rounded.r; direction: PathArc.Counterclockwise }
			PathLine { x: root.width - rounded.r; y: root.barHeight + rounded.r }
			PathArc { x: root.width; y: root.barHeight; radiusX: rounded.r; radiusY: rounded.r }
		}
	}

	component Line: BarLabel {
		theme: root.theme
		textFormat: Text.PlainText
		width: root.lineWidth
		height: root.rowHeight
		anchors.horizontalCenter: parent.horizontalCenter
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
		elide: Text.ElideRight
		// Readable on any window behind the notch
		style: Text.Outline
		styleColor: Qt.alpha(root.theme.colBg, 0.85)
	}

	// Loaded from the address the player gives, for Spotify its own image server
	ClippingRectangle {
		id: cover
		readonly property Item label: root.showLines ? song : now
		visible: root.hasCover && opacity > 0
		opacity: now.showsSong ? 1 : root.linesOpened
		x: root.width / 2 + root.songOffset - Math.min(label.width, label.implicitWidth) / 2 - width - root.coverGap
		y: (root.barHeight - height) / 2
		width: root.coverSize
		height: root.coverSize
		radius: 4
		color: "transparent"
		Image {
			id: image
			anchors.fill: parent
			source: root.off ? "" : root.lyrics.player?.trackArtUrl ?? ""
			sourceSize { width: 2 * root.coverSize; height: 2 * root.coverSize }
			fillMode: Image.PreserveAspectCrop
			asynchronous: true
		}
	}

	Line {
		id: song
		y: now.closedY
		anchors.horizontalCenterOffset: root.songOffset
		width: Math.min(root.lineWidth, root.barLineWidth)
		text: root.lyrics.title + " · " + root.lyrics.artist
		color: root.theme.colFg
		font.pixelSize: 13
		opacity: root.linesOpened
	}
	Line {
		y: root.barHeight
		text: root.lyrics.lineAt(root.lyrics.current - 1)
		font { bold: false; pixelSize: 13 }
		opacity: 0.7 * root.linesOpened * root.playerOpened
	}
	Line {
		id: now
		anchors.horizontalCenterOffset: showsSong ? root.songOffset : 0
		width: {
			const inBar = root.barLineWidth + (Math.min(root.lineWidth, root.barLineWidth) - root.barLineWidth) * root.playerOpened
			return inBar + (root.lineWidth - inBar) * root.linesOpened
		}
		readonly property real closedY: (root.barHeight - height) / 2 - 1 // on the baseline of the bar
		y: closedY + (root.barHeight - closedY) * root.linesOpened + root.previousDrop
		// Paused or without words the closed notch has the song; open, it is above
		readonly property bool showsSong: !root.synced || (!root.showLines && (!root.lyrics.playing || ["", "♪"].includes(root.lyrics.lineAt(root.lyrics.current))))
		text: root.off ? "♪"
			: showsSong ? (root.hasCover ? "" : "󰝚  ") + root.lyrics.title + " · " + root.lyrics.artist
			: root.lyrics.current < 0 ? "♪" : root.lyrics.lineAt(root.lyrics.current)
		color: !showsSong && !root.off ? root.theme.colAccent : root.theme.colMuted
		font.pixelSize: root.theme.fontSize + 2 * root.linesOpened
		readonly property real shade: root.off || !root.lyrics.playing ? 0.5 : 1
		property real fadeIn: 1
		opacity: shade * fadeIn
		onTextChanged: fade.restart()
		NumberAnimation { id: fade; target: now; property: "fadeIn"; from: 0.2; to: 1; duration: 250 }
	}
	Line {
		y: root.barHeight + root.rowHeight + root.previousDrop
		text: root.lyrics.lineAt(root.lyrics.current + 1)
		font { bold: false; pixelSize: 13 }
		opacity: 0.7 * root.linesOpened
	}

	// Gone as soon as the pointer touches it, so nothing tells when that leaves again:
	// ask the compositor until then, or come back after a while when it cannot tell
	Item {
		id: sensor
		enabled: root.showLines && !root.showPlayer
		x: root.corner
		y: root.barHeight
		width: root.width - 2 * root.corner
		height: root.linesDrop
		HoverHandler { onHoveredChanged: if (hovered && sensor.enabled) root.steppedAside = true }
	}
	Timer {
		readonly property bool canAsk: root.desktop.pointerCommand.length > 0
		interval: canAsk ? 250 : 5000
		running: root.steppedAside
		repeat: true
		onTriggered: {
			if (canAsk) cursorProcess.running = true
			else root.steppedAside = false
		}
	}
	Process {
		id: cursorProcess
		command: root.desktop.pointerCommand
		stdout: StdioCollector {
			onStreamFinished: {
				const [x, y] = text.split(",").map(Number)
				const left = root.screen.x + root.x + sensor.x
				const top = root.screen.y + sensor.y
				root.steppedAside = x >= left && x <= left + sensor.width && y >= top && y <= top + sensor.height
			}
		}
	}

	// Only the text of a closed notch reacts, not the empty bar around it
	Item {
		id: target
		anchors.horizontalCenter: parent.horizontalCenter
		width: root.showPlayer ? root.width - 2 * root.corner : Math.min(root.barLineWidth, (root.showLines ? song : now).implicitWidth) + 24
		height: root.showPlayer ? root.height : root.barHeight

		// On the parent of the buttons: they take the hover from anything beside them
		HoverHandler { id: hover }
		// Passing by on the way to a window must not open it, nor a slip close it
		Timer {
			interval: hover.hovered ? 150 : 400
			running: hover.hovered !== root.hovered
			onTriggered: root.hovered = hover.hovered
		}

		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.LeftButton | Qt.RightButton
			onClicked: mouse => {
				if (menu.visible || mouse.button === Qt.RightButton)
					menu.visible = !menu.visible
				else if (root.off)
					root.settings.mode = "two" // the note is only there to bring them back
				else if (root.lyrics.player.canTogglePlaying)
					root.lyrics.player.togglePlaying()
			}
		}

		PlayerControls {
			visible: root.playerOpened > 0
			opacity: root.playerOpened
			theme: root.theme
			lyrics: root.lyrics
			width: Math.min(360, root.lineWidth)
			height: root.playerDrop
			anchors.horizontalCenter: parent.horizontalCenter
			y: root.height - height
		}
	}

	LyricsMenu {
		id: menu
		theme: root.theme
		settings: root.settings
		target: target
	}
}
