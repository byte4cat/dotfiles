import QtQuick
import QtQuick.Shapes

// From the solid colour of the bar to a translucent bottom.
LinearGradient {
	id: root

	required property real top
	required property real bottom
	required property color barColor
	required property real bottomOpacity

	y1: top
	y2: Math.max(bottom, top + 1)
	GradientStop { position: 0; color: root.barColor }
	// Short, so the row of tabs or the address right below the bar shows too
	GradientStop { position: 0.25; color: Qt.alpha(root.barColor, root.bottomOpacity + 0.1) }
	GradientStop { position: 1; color: Qt.alpha(root.barColor, root.bottomOpacity) }
}
