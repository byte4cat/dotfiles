//@ pragma UseQApplication
// Without a theme, tray icons given by name (fcitx5: input-keyboard-symbolic) are missing
//@ pragma IconTheme breeze-dark
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import "." 

ShellRoot {
	id: root

	// --- 預設 Tokyo Night 色彩 ---
	readonly property color defBg: "#1a1b26"
	readonly property color defFg: "#a9b1d6"
	readonly property color defMuted: "#444b6a"
	readonly property color defCyan: "#0db9d7"
	readonly property color defYellow: "#e0af68"

	// --- 安全獲取函數 ---
	function getColor(val, fallback) {
		return (val !== undefined && val !== "transparent" && val !== "") ? val : fallback
	}

	// 使用 Qt.binding 來確保顏色在 Colors Singleton 載入後能動態更新
	property color colBg: getColor(Colors?.md3?.background, defBg)
	property color colFg: getColor(Colors?.md3?.on_background, defFg)
	property color colMuted: getColor(Colors?.md3?.outline, defMuted)
	property color colCyan: getColor(Colors?.md3?.primary, defCyan)
	property color colAccent: colCyan
	property color colDim: getColor(Colors?.md3?.outline_variant, "#4a4e63")
	// Fixed: the generated palettes have no yellow and only a pale red
	readonly property color colWarning: defYellow
	readonly property color colCritical: "#ff5c6c"

	// Font
	property string fontFamily: "JetBrainsMono Nerd Font"
	property int fontSize: 14

	// Hyprland.activeToplevel stays empty until the focus changes once, this does not
	readonly property var activeWindow: ToplevelManager.activeToplevel
	readonly property var hyprWindow: activeWindow === null ? null
		: Hyprland.toplevels.values.find(t => t.wayland === activeWindow) ?? null
	// Empty on a workspace without windows
	readonly property string windowState: !hyprWindow?.workspace?.active ? ""
		: hyprWindow.workspace.hasFullscreen ? "Fullscreen"
		: hyprWindow.lastIpcObject.floating ? "Floating" : "Tiled"

	function gib(kib: real): string {
		return (kib / 1048576).toFixed(1) + " GiB"
	}

	SystemStats { id: systemStats }
	LyricsSettings { id: lyricsSettings }
	Lyrics { id: songLyrics; enabled: lyricsSettings.mode !== "off" }
	Notifications { id: notificationService }
	SystemClock { id: clock; precision: SystemClock.Minutes }

	// Hyprland does not announce the floating state with the window itself
	Connections {
		target: Hyprland
		function onRawEvent(event) {
			if (["changefloatingmode", "activewindowv2"].includes(event.name)) Hyprland.refreshToplevels()
		}
	}

	Variants {
		// BAR_MONITOR: "bar_monitor" in requirements/hosts/<host>.conf, set by Hyprland's env.lua
		model: Quickshell.screens.filter(s => !Quickshell.env("BAR_MONITOR") || s.name === Quickshell.env("BAR_MONITOR"))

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
				color: root.colBg
			}
			LyricsNotch {
				id: notch
				room: Math.min(parent.width / 2 - leftSide.x - leftSide.width, rightSide.x - parent.width / 2)
				theme: root
				lyrics: songLyrics
				screen: panel.screen
				settings: lyricsSettings
				barHeight: panel.barHeight
				anchors.horizontalCenter: parent.horizontalCenter
			}


			NotificationToasts { screen: panel.screen; theme: root; notifications: notificationService; now: clock.date }
			NotificationCenter { screen: panel.screen; theme: root; notifications: notificationService; now: clock.date }

			// Left: workspaces and the state of the focused window
			RowLayout {
				id: leftSide
				height: panel.barHeight
				anchors { left: parent.left; leftMargin: 14 }
				spacing: 12

				Text {
					id: logo
					text: ""
					color: root.colAccent
					font { family: root.fontFamily; pixelSize: 16 }

					HoverHandler { id: logoHover }
					HoverPopup {
						visible: logoHover.hovered
						theme: root
						target: logo
						BarLabel { theme: root; text: "Kernel " + systemStats.kernel }
					}
				}
				Workspaces {
					theme: root
					Layout.fillHeight: true
				}
				BarSeparator { theme: root; visible: root.windowState !== "" }
				BarLabel {
					theme: root
					visible: root.windowState !== ""
					text: root.windowState
					color: root.windowState === "Tiled" ? root.colMuted : root.colAccent
					bottomPadding: 2 // on the same baseline as the numbers
				}
			}

			// Right: tray and system state
			RowLayout {
				id: rightSide
				height: panel.barHeight
				anchors { right: parent.right; rightMargin: 14 }
				spacing: 14

				RowLayout {
					// An empty layout would still take up spacing
					visible: SystemTray.items.values.length > 0
					spacing: 6
					Layout.alignment: Qt.AlignVCenter

					Repeater {
						model: ScriptModel {
							values: [...SystemTray.items.values]
						}

						MouseArea {
							id: delegate
							required property SystemTrayItem modelData
							property alias item: delegate.modelData

							Layout.preferredWidth: 20
							Layout.preferredHeight: 20
							Layout.alignment: Qt.AlignVCenter

							acceptedButtons: Qt.LeftButton | Qt.RightButton
							onClicked: mouse => {
								if (mouse.button === Qt.RightButton && item.hasMenu) {
									menuAnchor.open();
								} else {
									item.activate(0, 0);
								}
							}

							Image {
								anchors.fill: parent
								source: item.icon
								fillMode: Image.PreserveAspectFit
							}

							QsMenuAnchor {
								id: menuAnchor
								menu: item.menu

								anchor.window: delegate.QsWindow.window
								anchor.onAnchoring: {
									const window = delegate.QsWindow.window;
									const widgetRect = window.contentItem.mapFromItem(delegate, 0, delegate.height, delegate.width, delegate.height);
									menuAnchor.anchor.rect = widgetRect;
								}
							}
						}
					}
				}

				BarSeparator { theme: root; visible: SystemTray.items.values.length > 0 }

				Stat {
					theme: root
					icon: "󰻠"
					percent: systemStats.cpuPercent
					warnPercent: 70
					criticalPercent: 90
					details: CpuDetails { theme: root; stats: systemStats }
					onHoveredChanged: systemStats.watchProcesses = hovered
				}
				Stat {
					theme: root
					icon: "󰍛"
					percent: systemStats.memoryPercent
					warnPercent: 75
					criticalPercent: 90
					details: MemoryDetails { theme: root; stats: systemStats }
					onHoveredChanged: systemStats.watchProcesses = hovered
				}
				// Swap only takes space once it is really used
				Stat {
					visible: percent >= warnPercent
					theme: root
					icon: "󰓡"
					percent: systemStats.swapPercent
					warnPercent: 25
					criticalPercent: 60
					details: MemoryDetails { theme: root; stats: systemStats }
					onHoveredChanged: systemStats.watchProcesses = hovered
				}
				Stat {
					theme: root
					icon: "󰋊"
					percent: systemStats.diskPercent
					warnPercent: 80
					criticalPercent: 90
					details: DiskDetails { theme: root; stats: systemStats }
				}
				Volume { theme: root }

				Battery {
					colFg: root.colFg
					colMuted: root.colMuted
					colBg: root.colBg
					colNormal: root.colFg
					colCharging: root.colAccent
					colLow: root.colCritical
					fontFamily: root.fontFamily
					fontSize: root.fontSize
				}

				NotificationBell { theme: root; notifications: notificationService }

				BarSeparator { theme: root }
				BarLabel {
					id: clockLabel
					theme: root
					text: clock.date.toLocaleString(Qt.locale("en_US"), "ddd, MMM d  HH:mm")
					color: clockArea.containsMouse || calendar.visible ? root.colAccent : root.colFg
					bottomPadding: 2 // on the same baseline as the numbers

					MouseArea {
						id: clockArea
						anchors.fill: parent
						hoverEnabled: true
						onClicked: calendar.visible = !calendar.visible
					}
					Calendar {
						id: calendar
						theme: root
						target: clockLabel
						now: clock.date
					}
				}
			}
		}
	}
}
