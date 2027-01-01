import Quickshell
import QtQuick

// Month of the clock. Scroll or use the arrows for other months, click the title
// to get back. A click outside closes it.
HoverPopup {
	id: root

	required property date now

	grabFocus: true
	anchor.edges: Edges.Bottom | Edges.Right
	anchor.gravity: Edges.Bottom | Edges.Left

	Item {
		id: month

		readonly property int cell: 34
		readonly property int year: root.now.getFullYear()
		readonly property int thisMonth: root.now.getMonth()
		property int offset: 0 // months from this one
		readonly property date first: new Date(year, thisMonth + offset, 1)
		readonly property var english: Qt.locale("en_US")

		// Weeks start on Sunday, as on calendars in Taiwan
		function dayAt(index: int): date {
			return new Date(first.getFullYear(), first.getMonth(), 1 - first.getDay() + index)
		}

		width: 7 * cell
		height: content.height

		component Arrow: BarLabel {
			id: arrow
			signal used()
			theme: root.theme
			width: month.cell
			height: month.cell
			horizontalAlignment: Text.AlignHCenter
			verticalAlignment: Text.AlignVCenter
			font.pixelSize: root.theme.arrowSize
			color: area.containsMouse ? root.theme.colAccent : root.theme.colMuted
			MouseArea {
				id: area
				anchors.fill: parent
				hoverEnabled: true
				onClicked: arrow.used()
			}
		}

		WheelHandler {
			acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
			property real turned: 0
			// 120 is one notch of a wheel; a touchpad sends many small steps
			onWheel: event => {
				turned += event.angleDelta.y
				const steps = Math.trunc(turned / 120)
				turned -= steps * 120
				month.offset -= steps
			}
		}

		Column {
			id: content

			Item {
				width: month.width
				height: month.cell
				Arrow { text: "󰅁"; onUsed: month.offset-- }
				BarLabel {
					theme: root.theme
					text: month.first.toLocaleDateString(month.english, "MMMM yyyy")
					color: title.containsMouse && month.offset !== 0 ? root.theme.colAccent : root.theme.colFg
					anchors.centerIn: parent
					MouseArea {
						id: title
						anchors.fill: parent
						hoverEnabled: true
						onClicked: month.offset = 0
					}
				}
				Arrow { text: "󰅂"; anchors.right: parent.right; onUsed: month.offset++ }
			}
			Row {
				Repeater {
					model: 7
					BarLabel {
						required property int index
						theme: root.theme
						text: month.english.dayName(index, Locale.ShortFormat).slice(0, 2)
						color: root.theme.colMuted
						font { bold: false; pixelSize: root.theme.captionSize }
						width: month.cell
						height: 24
						horizontalAlignment: Text.AlignHCenter
						verticalAlignment: Text.AlignVCenter
					}
				}
			}
			// Always six weeks, so the window keeps its size
			Grid {
				columns: 7
				Repeater {
					model: 42
					Item {
						id: day
						required property int index
						readonly property date value: month.dayAt(index)
						readonly property bool inMonth: value.getMonth() === month.first.getMonth()
						readonly property bool today: value.toDateString() === root.now.toDateString()
						width: month.cell
						height: 30
						Rectangle {
							visible: day.today
							anchors.centerIn: parent
							width: 28
							height: 28
							radius: 14
							color: root.theme.colAccent
						}
						BarLabel {
							theme: root.theme
							text: day.value.getDate()
							color: day.today ? root.theme.colBg
								: !day.inMonth ? root.theme.colDim
								: [0, 6].includes(day.value.getDay()) ? root.theme.colMuted : root.theme.colFg
							font.bold: day.today
							anchors.centerIn: parent
						}
					}
				}
			}
		}
	}
}
