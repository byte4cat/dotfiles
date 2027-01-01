import QtQuick

Column {
	id: root

	required property var theme
	required property SystemStats stats

	width: 300
	spacing: 10

	PopupHeader { theme: root.theme; title: "CPU"; value: root.stats.cpuPercent + "%" }
	HistoryGraph { theme: root.theme; values: root.stats.cpuHistory; samples: root.stats.samples }

	// One bar per thread
	Row {
		id: threads
		readonly property int count: root.stats.threadPercents.length
		width: parent.width
		height: 32
		spacing: 2
		Repeater {
			model: threads.count
			Rectangle {
				id: track
				required property int index
				readonly property int percent: root.stats.threadPercents[index] ?? 0
				width: (threads.width - (threads.count - 1) * threads.spacing) / threads.count
				height: threads.height
				radius: root.theme.radiusSmall / 2
				color: Qt.alpha(root.theme.colDim, 0.5)
				Rectangle {
					width: parent.width
					height: parent.height * track.percent / 100
					radius: root.theme.radiusSmall / 2
					color: track.percent >= 90 ? root.theme.colCritical : root.theme.colAccent
					anchors.bottom: parent.bottom
				}
			}
		}
	}

	Column {
		width: parent.width
		PopupRow {
			visible: root.stats.hasTemperature
			theme: root.theme
			label: "Temperature"
			value: Math.round(root.stats.temperature) + " °C"
		}
		PopupRow { theme: root.theme; label: "Average frequency"; value: root.stats.frequency.toFixed(1) + " GHz" }
		PopupRow { theme: root.theme; label: "Load 1, 5, 15 min"; value: root.stats.load }
	}

	ProcessList {
		theme: root.theme
		title: "Busiest (100% = one thread)"
		programs: root.stats.busiest
		format: value => Math.round(value) + "%"
	}
}
