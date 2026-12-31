import QtQuick

// Text in the font of the bar.
Text {
	required property var theme

	color: theme.colFg
	font { family: theme.fontFamily; pixelSize: theme.fontSize; bold: true }
}
