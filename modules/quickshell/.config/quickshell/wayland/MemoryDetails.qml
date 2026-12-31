import QtQuick

Column {
	id: root

	required property var theme
	required property SystemStats stats
	readonly property var memory: stats.memory
	readonly property var swap: stats.swap
	readonly property color cacheColor: Qt.alpha(theme.colAccent, 0.4)

	width: 300
	spacing: 10

	PopupHeader { theme: root.theme; title: "Memory"; value: root.stats.memoryPercent + "%" }
	HistoryGraph { theme: root.theme; values: root.stats.memoryHistory; samples: root.stats.samples }
	UsageBar {
		theme: root.theme
		// Used and free as in `free`; the rest is cache that can be given back
		parts: [
			{ fraction: root.memory.used / root.memory.total, color: root.theme.colAccent },
			{ fraction: (root.memory.available - root.memory.free) / root.memory.total, color: root.cacheColor }
		]
	}
	Column {
		width: parent.width
		PopupRow { theme: root.theme; dot: root.theme.colAccent; label: "used"; value: root.theme.gib(root.memory.used) }
		PopupRow { theme: root.theme; dot: root.cacheColor; label: "buff/cache"; value: root.theme.gib(root.memory.cache) }
		PopupRow { theme: root.theme; dot: root.theme.colDim; label: "free"; value: root.theme.gib(root.memory.free) }
		PopupRow { theme: root.theme; label: "available"; value: root.theme.gib(root.memory.available) }
		PopupRow { theme: root.theme; label: "shared"; value: root.theme.gib(root.memory.shared) }
		PopupRow { theme: root.theme; label: "total"; value: root.theme.gib(root.memory.total) }
	}

	PopupRow {
		theme: root.theme
		label: root.swap.zram ? "Swap (zram, compressed in memory)" : "Swap"
		value: root.swap.total > 0 ? root.stats.swapPercent + "%" : "none"
	}
	UsageBar {
		visible: root.swap.total > 0
		theme: root.theme
		parts: [{ fraction: root.swap.used / root.swap.total, color: root.stats.swapPercent >= 25 ? root.theme.colWarning : root.theme.colAccent }]
	}
	Column {
		visible: root.swap.total > 0
		width: parent.width
		PopupRow { theme: root.theme; label: "used"; value: root.theme.gib(root.swap.used) }
		PopupRow { theme: root.theme; label: "free"; value: root.theme.gib(root.swap.free) }
	}

	ProcessList {
		theme: root.theme
		title: "Largest"
		programs: root.stats.largest
		format: root.theme.gib
	}
}
