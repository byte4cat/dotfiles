import QtQuick

// Only there while a program uses the microphone; hovering tells which.
BarLabel {
	id: root

	required property var programs

	visible: programs.length > 0
	text: "󰍬"
	color: theme.colAccent
	font { bold: false; pixelSize: theme.iconSize }

	HoverHandler { id: hover }
	HoverPopup {
		visible: hover.hovered && root.visible
		theme: root.theme
		target: root
		BarLabel {
			theme: root.theme
			textFormat: Text.PlainText
			text: "Microphone used by " + root.programs.join(", ")
			font { bold: false; pixelSize: root.theme.captionSize }
		}
	}
}
