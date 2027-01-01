import QtQuick

// Only there while a program uses the microphone. Filled, unlike everything
// else in the bar, so that it is noticed; hovering tells which program it is.
Rectangle {
	id: root

	required property var theme
	required property var programs

	visible: programs.length > 0
	implicitWidth: microphone.width + 16
	implicitHeight: 20
	radius: height / 2
	color: theme.colAccent

	BarLabel {
		id: microphone
		theme: root.theme
		text: "󰍬"
		color: root.theme.colBg
		anchors.centerIn: parent
	}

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
