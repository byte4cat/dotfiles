import QtQuick

Column {
	id: root

	required property var theme
	required property SystemStats stats
	readonly property var disk: stats.disk

	width: 260
	spacing: 10

	PopupHeader { theme: root.theme; title: "Disk /"; value: root.stats.diskPercent + "%" }
	UsageBar {
		theme: root.theme
		parts: [{ fraction: root.stats.diskPercent / 100, color: root.theme.colAccent }]
	}
	Column {
		width: parent.width
		PopupRow { theme: root.theme; label: "used"; value: root.stats.gib(root.disk.used) }
		PopupRow { theme: root.theme; label: "available"; value: root.stats.gib(root.disk.available) }
		PopupRow { theme: root.theme; label: "total"; value: root.stats.gib(root.disk.total) }
	}
}
