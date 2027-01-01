import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Devices to choose from and the volume of everything that plays. A click
// outside closes it.
HoverPopup {
	id: root

	required property AudioNodes audio

	grabFocus: true
	anchor.edges: Edges.Bottom | Edges.Right
	anchor.gravity: Edges.Bottom | Edges.Left

	component Heading: BarLabel {
		theme: root.theme
		topPadding: 2
		bottomPadding: 4
	}

	// Mute button, slider and number of one or more nodes that change together
	component VolumeRow: Item {
		id: volumeRow
		required property var nodes
		required property string icon
		required property string mutedIcon
		property string label: ""
		readonly property bool muted: nodes.length > 0 && nodes.every(node => node.audio?.muted ?? false)
		readonly property real value: Math.max(0, ...nodes.map(node => node.audio?.volume ?? 0))

		width: parent.width
		height: 26

		BarLabel {
			id: mute
			theme: root.theme
			text: volumeRow.muted ? volumeRow.mutedIcon : volumeRow.icon
			color: muteArea.containsMouse ? root.theme.colAccent : volumeRow.muted ? root.theme.colMuted : root.theme.colFg
			font { bold: false; pixelSize: root.theme.iconSize }
			width: 26
			anchors.verticalCenter: parent.verticalCenter
			MouseArea {
				id: muteArea
				anchors.fill: parent
				hoverEnabled: true
				onClicked: {
					const mute = !volumeRow.muted
					for (const node of volumeRow.nodes) node.audio.muted = mute
				}
			}
		}
		BarLabel {
			id: name
			visible: volumeRow.label !== ""
			theme: root.theme
			textFormat: Text.PlainText
			text: volumeRow.label
			font { bold: false; pixelSize: root.theme.smallSize }
			elide: Text.ElideRight
			width: visible ? 124 : 0
			anchors { left: mute.right; verticalCenter: parent.verticalCenter }
		}
		VolumeSlider {
			theme: root.theme
			value: volumeRow.value
			muted: volumeRow.muted
			anchors { left: name.right; leftMargin: name.visible ? 10 : 0; right: number.left; verticalCenter: parent.verticalCenter }
			onMoved: value => { for (const node of volumeRow.nodes) node.audio.volume = value }
		}
		BarLabel {
			id: number
			theme: root.theme
			text: Math.round(volumeRow.value * 100) + "%"
			color: volumeRow.muted ? root.theme.colMuted : root.theme.colFg
			font { bold: false; pixelSize: root.theme.smallSize }
			horizontalAlignment: Text.AlignRight
			width: 46
			anchors { right: parent.right; verticalCenter: parent.verticalCenter }
		}
	}

	// "output" or "input", as byte4work-audio-device calls them
	component Devices: Column {
		id: devices
		required property string direction
		required property var nodes
		required property PwNode current

		width: parent.width
		Repeater {
			model: ScriptModel { values: devices.nodes }
			Rectangle {
				id: device
				required property PwNode modelData
				readonly property bool used: modelData === devices.current
				width: devices.width
				height: 26
				radius: root.theme.radiusSmall
				color: deviceArea.containsMouse && !used ? Qt.alpha(root.theme.colAccent, 0.18) : "transparent"
				BarLabel {
					id: mark
					theme: root.theme
					text: "✓"
					visible: device.used
					color: root.theme.colAccent
					font.pixelSize: root.theme.smallSize
					x: 4
					anchors.verticalCenter: parent.verticalCenter
				}
				BarLabel {
					theme: root.theme
					textFormat: Text.PlainText
					text: device.modelData.description || device.modelData.name
					color: device.used ? root.theme.colFg : root.theme.colMuted
					font { bold: false; pixelSize: root.theme.smallSize }
					elide: Text.ElideRight
					anchors { left: parent.left; leftMargin: 26; right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
				}
				MouseArea {
					id: deviceArea
					anchors.fill: parent
					hoverEnabled: true
					onClicked: if (!device.used) Quickshell.execDetached(["byte4work-audio-device", devices.direction, device.modelData.id])
				}
			}
		}
	}

	Column {
		width: 360
		spacing: 2

		Heading { text: "Output" }
		VolumeRow {
			visible: (Pipewire.defaultAudioSink?.audio ?? null) !== null
			nodes: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
			icon: "󰕾"
			mutedIcon: "󰝟"
		}
		Devices { direction: "output"; nodes: root.audio.outputs; current: Pipewire.defaultAudioSink }

		Item { width: 1; height: 8 }
		Heading { text: "Input"; visible: root.audio.inputs.length > 0 }
		VolumeRow {
			visible: (Pipewire.defaultAudioSource?.audio ?? null) !== null
			nodes: Pipewire.defaultAudioSource ? [Pipewire.defaultAudioSource] : []
			icon: "󰍬"
			mutedIcon: "󰍭"
		}
		Devices { direction: "input"; nodes: root.audio.inputs; current: Pipewire.defaultAudioSource }

		Item { width: 1; height: 8; visible: root.audio.players.length > 0 }
		Heading { text: "Apps"; visible: root.audio.players.length > 0 }
		Repeater {
			model: ScriptModel { values: root.audio.players }
			VolumeRow {
				required property string modelData
				label: modelData
				nodes: root.audio.streamsOf(modelData)
				icon: "󰕾"
				mutedIcon: "󰝟"
			}
		}
	}
}
