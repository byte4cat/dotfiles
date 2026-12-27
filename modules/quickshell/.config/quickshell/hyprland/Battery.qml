import Quickshell
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts

// Battery level and power profile for the bar; takes no space on a machine
// without a laptop battery. Hovering shows the charging speed and time left,
// clicking the profile icon switches to the next power profile.
RowLayout {
	id: root

	required property color colFg
	required property color colMuted
	required property color colBg
	required property color colNormal
	required property color colCharging
	required property color colLow
	required property string fontFamily
	required property int fontSize

	readonly property int lowPercent: 20

	readonly property var battery: UPower.displayDevice
	readonly property bool present: battery !== null && battery.ready && battery.isLaptopBattery && battery.isPresent
	readonly property int percent: present ? Math.round(battery.percentage * 100) : 0
	readonly property bool full: present && battery.state === UPowerDeviceState.FullyCharged
	// Plugged in but not charging, e.g. held at a charge limit.
	readonly property bool holding: present && battery.state === UPowerDeviceState.PendingCharge
	readonly property bool charging: present && battery.state === UPowerDeviceState.Charging
	readonly property bool discharging: present && battery.state === UPowerDeviceState.Discharging

	visible: present
	spacing: 6

	function batteryIcon() {
		if (charging) return "󰂄"
		if (full || holding) return "󰚥"
		const levels = ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
		return levels[Math.min(10, Math.floor(percent / 10))]
	}

	function profileIcon() {
		switch (PowerProfiles.profile) {
		case PowerProfile.PowerSaver: return "󰌪"
		case PowerProfile.Performance: return "󰓅"
		default: return "󰾅"
		}
	}

	function profileName() {
		switch (PowerProfiles.profile) {
		case PowerProfile.PowerSaver: return "power saver"
		case PowerProfile.Performance: return "performance"
		default: return "balanced"
		}
	}

	function nextProfile() {
		switch (PowerProfiles.profile) {
		case PowerProfile.PowerSaver: return PowerProfile.Balanced
		case PowerProfile.Balanced:
			return PowerProfiles.hasPerformanceProfile ? PowerProfile.Performance : PowerProfile.PowerSaver
		default: return PowerProfile.PowerSaver
		}
	}

	function formatDuration(seconds) {
		const minutes = Math.round(seconds / 60)
		const hours = Math.floor(minutes / 60)
		return hours > 0 ? hours + " h " + (minutes % 60) + " min" : minutes + " min"
	}

	// UPower reports 0 until it has measured long enough to estimate.
	function timeLine() {
		if (full) return "Fully charged"
		if (holding) return "Plugged in, not charging"
		if (charging)
			return battery.timeToFull > 0 ? "Full in " + formatDuration(battery.timeToFull) : "Estimating time to full…"
		if (discharging)
			return battery.timeToEmpty > 0 ? "Empty in " + formatDuration(battery.timeToEmpty) : "Estimating time left…"
		return "State unknown"
	}

	function detailLines() {
		if (!present) return ""
		const lines = [timeLine()]
		const watts = Math.abs(battery.changeRate)
		if (watts > 0 && (charging || discharging))
			lines.push((charging ? "Charging at " : "Using ") + watts.toFixed(1) + " W")
		lines.push("Energy: " + battery.energy.toFixed(1) + " / " + battery.energyCapacity.toFixed(1) + " Wh")
		if (healthSource !== null)
			lines.push("Health: " + Math.round(healthSource.healthPercentage) + "%")
		lines.push("Profile: " + profileName() + " (click the icon to switch)")
		return lines.join("\n")
	}

	// The combined display device has no health; the battery itself does.
	readonly property var healthSource: {
		const batteries = UPower.devices.values.filter(d => d.isLaptopBattery && d.healthSupported)
		return batteries.length > 0 ? batteries[0] : null
	}

	Text {
		text: root.profileIcon()
		color: root.colFg
		font.pixelSize: root.fontSize + 2
		font.family: root.fontFamily

		MouseArea {
			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor
			onClicked: PowerProfiles.profile = root.nextProfile()
		}
	}

	Text {
		text: root.batteryIcon() + " " + root.percent + "%"
		color: root.percent <= root.lowPercent && root.discharging ? root.colLow
			: (root.charging ? root.colCharging : root.colNormal)
		font.pixelSize: root.fontSize
		font.family: root.fontFamily
		font.bold: true
	}

	Rectangle {
		Layout.preferredWidth: 1
		Layout.preferredHeight: 16
		Layout.alignment: Qt.AlignVCenter
		Layout.leftMargin: 2
		Layout.rightMargin: 8
		color: root.colMuted
	}

	HoverHandler {
		id: hover
	}

	PopupWindow {
		visible: hover.hovered && root.present
		anchor.item: root
		anchor.edges: Edges.Bottom | Edges.Left
		anchor.gravity: Edges.Bottom | Edges.Right
		anchor.margins.top: 6
		implicitWidth: details.implicitWidth + 24
		implicitHeight: details.implicitHeight + 16
		color: "transparent"

		Rectangle {
			anchors.fill: parent
			color: root.colBg
			border.color: root.colMuted
			border.width: 1
			radius: 8

			Text {
				id: details
				anchors.centerIn: parent
				text: root.detailLines()
				color: root.colFg
				font.pixelSize: root.fontSize - 1
				font.family: root.fontFamily
				lineHeight: 1.25
			}
		}
	}
}
