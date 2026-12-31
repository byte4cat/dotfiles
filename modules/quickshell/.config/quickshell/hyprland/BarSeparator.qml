import QtQuick
import QtQuick.Layouts

// Thin line between two groups of the bar.
Rectangle {
	required property var theme

	Layout.preferredWidth: 1
	Layout.preferredHeight: 14
	Layout.alignment: Qt.AlignVCenter
	color: theme.colDim
}
