import QtQuick

// Everything a theme decides about the look of the bar. Colours come from the
// generated palette; those below are for a machine that has none yet.
QtObject {
	// colour <generated> <fallback>: unset entries of the palette are "transparent"
	function colour(generated: string, fallback: string): string {
		return generated === "" || generated === "transparent" ? fallback : generated
	}

	readonly property color colBg: colour(Colors.md3.background, "#1a1b26")
	readonly property color colFg: colour(Colors.md3.on_background, "#a9b1d6")
	readonly property color colMuted: colour(Colors.md3.outline, "#444b6a")
	readonly property color colDim: colour(Colors.md3.outline_variant, "#4a4e63")
	readonly property color colAccent: colour(Colors.md3.primary, "#0db9d7")
	// Palettes made from a wallpaper have no yellow and only a pale red, so
	// these stay the same unless a theme sets them
	readonly property color colWarning: colour(Colors.warning, "#e0af68")
	readonly property color colCritical: colour(Colors.critical, "#ff5c6c")

	readonly property string fontFamily: "JetBrainsMono Nerd Font"
	readonly property int fontSize: 14
	readonly property int captionSize: fontSize - 2
	readonly property int smallSize: fontSize - 1
	readonly property int titleSize: fontSize + 3
	readonly property int numberSize: fontSize + 10 // the main number of a window
	readonly property int iconSize: fontSize + 2 // in the bar
	readonly property int buttonIconSize: fontSize + 3
	readonly property int arrowSize: fontSize + 4
	readonly property int playerIconSize: fontSize + 6

	// Round shapes (dots, switches, round buttons) follow their own size instead
	readonly property int radiusSmall: 4 // rows, graphs, covers
	readonly property int radiusButton: 6
	readonly property int radiusPopup: 10 // windows below the bar, notifications
	readonly property int radiusPanel: 12
	readonly property int radiusNotch: 14
}
