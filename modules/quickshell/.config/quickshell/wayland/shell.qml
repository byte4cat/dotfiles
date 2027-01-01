//@ pragma UseQApplication
// Without a theme, tray icons given by name (fcitx5: input-keyboard-symbolic) are missing
//@ pragma IconTheme breeze-dark
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import "." 

ShellRoot {
	id: root

	// The parts that differ between the desktops
	readonly property var desktop: desktopLoader.item
	LazyLoader {
		id: desktopLoader
		active: true
		// Sway sets SWAYSOCK; anything else is treated as Hyprland
		source: Quickshell.env("SWAYSOCK") ? "SwayDesktop.qml" : "HyprlandDesktop.qml"
	}

	Theme { id: barTheme }
	SystemStats { id: systemStats }
	LyricsSettings { id: lyricsSettings }
	Lyrics { id: songLyrics; enabled: lyricsSettings.mode !== "off" }
	Notifications { id: notificationService }
	AudioNodes { id: audioNodes }
	Recorder { id: meetingRecorder; audio: audioNodes }
	SystemClock { id: clock; precision: SystemClock.Minutes }

	Variants {
		// BAR_MONITOR: "bar_monitor" in requirements/hosts/<host>.conf, set by Hyprland's env.lua and
		// Sway's config
		model: Quickshell.screens.filter(s => root.desktop && (!Quickshell.env("BAR_MONITOR") || s.name === Quickshell.env("BAR_MONITOR")))

		PanelWindow {
			property var modelData
			screen: modelData

			anchors {
				top: true
				left: true
				right: true
			}

			id: panel

			readonly property int barHeight: 30

			// The window has room for the open notch; the space beside it is not
			// drawn and lets clicks through
			implicitHeight: barHeight + notch.maxDrop
			exclusiveZone: barHeight
			color: "transparent"
			mask: Region {
				item: background
				Region { item: notch.visible ? notch.inputArea : null }
				Region { item: notch.visible ? notch.coverArea : null }
			}

			Rectangle {
				id: background
				width: parent.width
				height: panel.barHeight
				color: barTheme.colBg
			}
			LyricsNotch {
				id: notch
				leftRoom: parent.width / 2 - leftSide.x - leftSide.width
				rightRoom: rightSide.x - parent.width / 2
				theme: barTheme
				desktop: root.desktop
				lyrics: songLyrics
				screen: panel.screen
				settings: lyricsSettings
				barHeight: panel.barHeight
				anchors.horizontalCenter: parent.horizontalCenter
			}


			NotificationToasts { screen: panel.screen; theme: barTheme; notifications: notificationService; now: notificationService.now }
			NotificationCenter { screen: panel.screen; theme: barTheme; recorder: meetingRecorder; notifications: notificationService; now: notificationService.now }

			// Left: workspaces and the state of the focused window
			RowLayout {
				id: leftSide
				height: panel.barHeight
				anchors { left: parent.left; leftMargin: 14 }
				spacing: 12

				Text {
					id: logo
					text: ""
					color: barTheme.colAccent
					font { family: barTheme.fontFamily; pixelSize: barTheme.iconSize }

					HoverHandler { id: logoHover }
					HoverPopup {
						visible: logoHover.hovered
						theme: barTheme
						target: logo
						BarLabel { theme: barTheme; text: "Kernel " + systemStats.kernel }
					}
				}
				Workspaces {
					theme: barTheme
					desktop: root.desktop
					Layout.fillHeight: true
				}
				BarSeparator { theme: barTheme; visible: root.desktop.windowState !== "" }
				BarLabel {
					theme: barTheme
					visible: root.desktop.windowState !== ""
					text: root.desktop.windowState
					color: root.desktop.windowState === "Tiled" ? barTheme.colMuted : barTheme.colAccent
					bottomPadding: 2 // on the same baseline as the numbers
				}
			}

			// Right: tray and system state
			RowLayout {
				id: rightSide
				height: panel.barHeight
				anchors { right: parent.right; rightMargin: 14 }
				spacing: 14

				Tray { theme: barTheme }
				BarSeparator { theme: barTheme; visible: SystemTray.items.values.length > 0 }

				RowLayout {
					spacing: rightSide.spacing

					Stat {
						theme: barTheme
						icon: "󰻠"
						percent: systemStats.cpuPercent
						warnPercent: 70
						criticalPercent: 90
						details: CpuDetails { theme: barTheme; stats: systemStats }
						onHoveredChanged: systemStats.watchProcesses = hovered
					}
					Stat {
						theme: barTheme
						icon: "󰍛"
						percent: systemStats.memoryPercent
						warnPercent: 75
						criticalPercent: 90
						details: MemoryDetails { theme: barTheme; stats: systemStats }
						onHoveredChanged: systemStats.watchProcesses = hovered
					}
					// Swap only takes space once it is really used
					Stat {
						visible: percent >= warnPercent
						theme: barTheme
						icon: "󰓡"
						percent: systemStats.swapPercent
						warnPercent: 25
						criticalPercent: 60
						details: MemoryDetails { theme: barTheme; stats: systemStats }
						onHoveredChanged: systemStats.watchProcesses = hovered
					}
					Stat {
						theme: barTheme
						icon: "󰋊"
						percent: systemStats.diskPercent
						warnPercent: 80
						criticalPercent: 90
						details: DiskDetails { theme: barTheme; stats: systemStats }
					}
					Volume { theme: barTheme; nodes: audioNodes }
					// A recording shows by itself that it listens
					MicrophoneInUse { theme: barTheme; programs: meetingRecorder.recording ? [] : audioNodes.listeners }

					Battery { theme: barTheme }

					DockerContext { theme: barTheme }
					RecordButton { theme: barTheme; recorder: meetingRecorder }
					NotificationBell { theme: barTheme; notifications: notificationService }

					BarSeparator { theme: barTheme }
					BarLabel {
						id: clockLabel
						theme: barTheme
						text: clock.date.toLocaleString(Qt.locale("en_US"), "ddd, MMM d  HH:mm")
						color: clockArea.containsMouse || calendar.visible ? barTheme.colAccent : barTheme.colFg
						bottomPadding: 2 // on the same baseline as the numbers

						MouseArea {
							id: clockArea
							anchors.fill: parent
							hoverEnabled: true
							onClicked: calendar.visible = !calendar.visible
						}
						Calendar {
							id: calendar
							theme: barTheme
							target: clockLabel
							now: clock.date
						}
					}
				}
			}
		}
	}
}
