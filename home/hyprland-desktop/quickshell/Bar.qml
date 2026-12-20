import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Widgets

Scope {
	id: root

	required property ShellScreen modelData

	PanelWindow {
		id: bar

		screen: root.modelData
		anchors.top: true
		anchors.left: true
		anchors.right: true
		implicitHeight: 34
		color: "#e00a0a0e"

		property bool calendarOpen: false
		property bool volumeOpen: false
		property date calendarMonth: new Date()

		property int cpu: 0
		property int mem: 0
		property int disk: 0
		property int battery: 0
		property string batteryStatus: "Unknown"
		property bool batteryPresent: false
		property int volumePct: 0
		property bool volumeMuted: false
		property int winRev: 0

		function syncFromServices() {
			bar.cpu = Sys.cpu
			bar.mem = Sys.mem
			bar.disk = Sys.disk
			bar.battery = Sys.battery
			bar.batteryStatus = Sys.batteryStatus
			bar.batteryPresent = Sys.batteryPresent
			const audio = (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) ? Pipewire.defaultAudioSink.audio : null
			bar.volumePct = audio ? Math.round(audio.volume * 100) : 0
			bar.volumeMuted = !!(audio && audio.muted)
			bar.winRev += 1
		}

		MouseArea {
			anchors.fill: parent
			z: -1
			onClicked: bar.closePopups()
		}

		Timer {
			interval: 500
			running: true
			repeat: true
			triggeredOnStart: true
			onTriggered: bar.syncFromServices()
		}

		readonly property var hyprMon: Hyprland.monitorFor(bar.screen)
		readonly property var workspaceModel: Hyprland.workspaces.values
		readonly property var monitorWorkspaces: {
			const mon = bar.hyprMon
			const list = bar.workspaceModel
			if (!mon)
				return []
			return list.filter(ws => ws.id > 0 && ws.monitor && ws.monitor.name === mon.name)
		}

		readonly property var sink: Pipewire.defaultAudioSink

		PwObjectTracker {
			objects: bar.sink ? [bar.sink] : []
		}

		SystemClock {
			id: clock
			precision: SystemClock.Minutes
		}

		readonly property date now: clock.date

		function windowAddress(tl) {
			const raw = tl.address || ""
			return raw.startsWith("0x") ? raw : ("0x" + raw)
		}

		function windowsFor(ws) {
			const rev = bar.winRev
			const raw = ws.toplevels
			const wins = (rev >= 0 && raw && raw.values) ? raw.values.slice() : []
			wins.sort((a, b) => {
				const ax = (a.lastIpcObject && a.lastIpcObject.at) ? a.lastIpcObject.at[0] : 0
				const bx = (b.lastIpcObject && b.lastIpcObject.at) ? b.lastIpcObject.at[0] : 0
				if (ax !== bx)
					return ax - bx
				const ay = (a.lastIpcObject && a.lastIpcObject.at) ? a.lastIpcObject.at[1] : 0
				const by = (b.lastIpcObject && b.lastIpcObject.at) ? b.lastIpcObject.at[1] : 0
				return ay - by
			})
			return wins.slice(0, 3)
		}

		function iconFor(tl) {
			const appId = (tl.wayland && tl.wayland.appId) ? tl.wayland.appId : ((tl.lastIpcObject && tl.lastIpcObject.class) ? tl.lastIpcObject.class : "")
			const entry = appId ? DesktopEntries.heuristicLookup(appId) : null
			const iconName = (entry && entry.icon) ? entry.icon : appId
			const path = iconName ? Quickshell.iconPath(iconName, true) : ""
			return path
		}

		function focusWindow(tl) {
			Hyprland.dispatch("focuswindow address:" + bar.windowAddress(tl))
		}

		function setVolume(delta) {
			if (!bar.sink || !bar.sink.audio)
				return
			const next = Math.max(0, Math.min(1, bar.sink.audio.volume + delta))
			bar.sink.audio.volume = next
			bar.syncFromServices()
		}

		function toggleMute() {
			if (!bar.sink || !bar.sink.audio)
				return
			bar.sink.audio.muted = !bar.sink.audio.muted
			bar.syncFromServices()
		}

		function closePopups() {
			bar.calendarOpen = false
			bar.volumeOpen = false
		}

		readonly property int volumeIconX: Math.round(stats.x + volumeLabel.x)

		function batteryColor() {
			const charging = bar.batteryStatus === "Charging" || bar.batteryStatus === "Full"
			if (charging)
				return "#33ccff"
			if (bar.battery <= 15)
				return "#f07070"
			if (bar.battery <= 30)
				return "#e8a84a"
			return "#98d87a"
		}

		function batteryIcon() {
			if (bar.batteryStatus === "Charging")
				return "󰂄"
			const pct = bar.battery
			if (pct >= 90) return "󰁹"
			if (pct >= 80) return "󰂂"
			if (pct >= 70) return "󰂁"
			if (pct >= 60) return "󰂀"
			if (pct >= 50) return "󰁿"
			if (pct >= 40) return "󰁾"
			if (pct >= 30) return "󰁽"
			if (pct >= 20) return "󰁼"
			if (pct >= 10) return "󰁻"
			return "󰁺"
		}

		function volumeIcon() {
			if (bar.volumeMuted)
				return "󰝟"
			if (bar.volumePct >= 66)
				return "󰕾"
			if (bar.volumePct >= 33)
				return "󰖀"
			return "󰕿"
		}

		function shiftMonth(delta) {
			const d = new Date(bar.calendarMonth)
			d.setMonth(d.getMonth() + delta)
			bar.calendarMonth = d
		}

		function monthCells() {
			const y = bar.calendarMonth.getFullYear()
			const m = bar.calendarMonth.getMonth()
			const first = new Date(y, m, 1).getDay()
			const count = new Date(y, m + 1, 0).getDate()
			const cells = []
			for (let i = 0; i < first; i++)
				cells.push(0)
			for (let d = 1; d <= count; d++)
				cells.push(d)
			while (cells.length % 7 !== 0)
				cells.push(0)
			return cells
		}

		Rectangle {
			anchors.left: parent.left
			anchors.right: parent.right
			anchors.bottom: parent.bottom
			height: 1
			color: "#12ffffff"
		}

		Row {
			id: workspaces
			anchors.left: parent.left
			anchors.leftMargin: 8
			anchors.verticalCenter: parent.verticalCenter
			spacing: 6

			Repeater {
				model: bar.monitorWorkspaces

				delegate: Rectangle {
					id: chip
					required property var modelData
					readonly property var ws: modelData
					readonly property bool active: ws.active
					readonly property var wins: bar.windowsFor(ws)
					readonly property int winCount: {
						const rev = bar.winRev
						return rev >= 0 ? chip.wins.length : 0
					}

					height: 24
					width: chipRow.implicitWidth + 16
					radius: 8
					color: chip.active ? "#1f33ccff" : (chipMouse.containsMouse ? "#12ffffff" : "#08ffffff")
					border.width: 1
					border.color: chip.active ? "#6133ccff" : "#0fffffff"

					Row {
						id: chipRow
						anchors.centerIn: parent
						spacing: 6

						Text {
							anchors.verticalCenter: parent.verticalCenter
							text: chip.ws.id
							color: chip.active ? "#eefcff" : "#a8a8b4"
							font.family: "JetBrainsMono Nerd Font"
							font.pixelSize: 13
							font.weight: Font.Medium
						}

						Repeater {
							model: chip.winCount
							delegate: Item {
								required property int index
								readonly property var win: chip.wins[index]
								width: 16
								height: 16
								anchors.verticalCenter: parent.verticalCenter

								IconImage {
									id: winIcon
									anchors.fill: parent
									visible: source !== ""
									source: win ? bar.iconFor(win) : ""
									implicitSize: 16
								}

								Text {
									anchors.centerIn: parent
									visible: winIcon.source === ""
									text: {
										const cls = (win && win.lastIpcObject && win.lastIpcObject.class) ? win.lastIpcObject.class : "?"
										return cls.charAt(0).toUpperCase()
									}
									color: "#d4d4dc"
									font.pixelSize: 10
									font.family: "JetBrainsMono Nerd Font"
								}

								MouseArea {
									anchors.fill: parent
									cursorShape: Qt.PointingHandCursor
									onClicked: mouse => {
										mouse.accepted = true
										bar.closePopups()
										if (win)
											bar.focusWindow(win)
									}
								}
							}
						}
					}

					MouseArea {
						id: chipMouse
						anchors.fill: parent
						hoverEnabled: true
						cursorShape: Qt.PointingHandCursor
						acceptedButtons: Qt.LeftButton
						onClicked: {
							bar.closePopups()
							chip.ws.activate()
						}
						onWheel: wheel => {
							Hyprland.dispatch(wheel.angleDelta.y > 0 ? "workspace e-1" : "workspace e+1")
						}
					}
				}
			}
		}

		Text {
			id: clockLabel
			anchors.centerIn: parent
			text: Qt.formatDateTime(clock.date, "HH:mm  ddd · dd MMM")
			color: "#ececf2"
			font.family: "JetBrainsMono Nerd Font"
			font.pixelSize: 13
			font.weight: Font.DemiBold

			MouseArea {
				anchors.fill: parent
				anchors.margins: -8
				cursorShape: Qt.PointingHandCursor
				onClicked: {
					bar.volumeOpen = false
					bar.calendarOpen = !bar.calendarOpen
					if (bar.calendarOpen)
						bar.calendarMonth = new Date()
				}
				onWheel: wheel => {
					bar.volumeOpen = false
					bar.calendarOpen = true
					bar.shiftMonth(wheel.angleDelta.y > 0 ? -1 : 1)
				}
			}
		}

		Row {
			id: stats
			anchors.right: parent.right
			anchors.rightMargin: 10
			anchors.verticalCenter: parent.verticalCenter
			spacing: 14

			Text {
				id: volumeLabel
				text: (bar.volumeMuted ? "󰝟" : (bar.volumePct >= 66 ? "󰕾" : (bar.volumePct >= 33 ? "󰖀" : "󰕿"))) + " " + bar.volumePct + "%"
				color: bar.volumeMuted ? "#8a8a98" : "#7eb6ff"
				font.family: "JetBrainsMono Nerd Font"
				font.pixelSize: 13
				font.weight: Font.Medium

				MouseArea {
					anchors.fill: parent
					anchors.margins: -6
					cursorShape: Qt.PointingHandCursor
					acceptedButtons: Qt.LeftButton
					onClicked: {
						bar.calendarOpen = false
						bar.volumeOpen = !bar.volumeOpen
					}
					onWheel: wheel => bar.setVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
				}
			}

			Text {
				text: "󰻠 " + bar.cpu + "%"
				color: "#9aa8ff"
				font.family: "JetBrainsMono Nerd Font"
				font.pixelSize: 13
				font.weight: Font.Medium
			}

			Text {
				text: "󰘚 " + bar.mem + "%"
				color: "#7ecfb8"
				font.family: "JetBrainsMono Nerd Font"
				font.pixelSize: 13
				font.weight: Font.Medium
			}

			Text {
				text: "󰋊 " + bar.disk + "%"
				color: "#e0b86a"
				font.family: "JetBrainsMono Nerd Font"
				font.pixelSize: 13
				font.weight: Font.Medium
			}

			Text {
				visible: bar.batteryPresent
				text: bar.batteryIcon() + "  " + bar.battery + "%"
				color: bar.batteryColor()
				font.family: "JetBrainsMono Nerd Font"
				font.pixelSize: 13
				font.weight: Font.Medium
			}
		}
	}

	PanelWindow {
		id: overlay
		visible: bar.calendarOpen || bar.volumeOpen
		screen: root.modelData
		anchors.top: true
		anchors.bottom: true
		anchors.left: true
		anchors.right: true
		margins.top: 0
		color: "transparent"
		exclusiveZone: 0
		exclusionMode: ExclusionMode.Ignore

		MouseArea {
			anchors.fill: parent
			onClicked: bar.closePopups()
		}

		Rectangle {
		id: calendarPanel
		visible: bar.calendarOpen
		x: Math.max(0, Math.round((overlay.width - 248) / 2))
		y: 2
		width: 248
		height: 228
		color: "#f20a0a0e"

		MouseArea {
			anchors.fill: parent
			onClicked: {}
			onWheel: wheel => bar.shiftMonth(wheel.angleDelta.y > 0 ? -1 : 1)
		}

		Column {
			anchors.fill: parent
			anchors.margins: 12
			spacing: 8

			RowLayout {
				width: parent.width
				Text {
					text: "‹"
					color: "#d4d4dc"
					font.pixelSize: 16
					MouseArea {
						anchors.fill: parent
						anchors.margins: -6
						cursorShape: Qt.PointingHandCursor
						onClicked: bar.shiftMonth(-1)
					}
				}
				Item { Layout.fillWidth: true }
				Text {
					text: Qt.formatDateTime(bar.calendarMonth, "MMMM yyyy")
					color: "#ececf2"
					font.family: "JetBrainsMono Nerd Font"
					font.pixelSize: 13
					font.weight: Font.DemiBold
				}
				Item { Layout.fillWidth: true }
				Text {
					text: "›"
					color: "#d4d4dc"
					font.pixelSize: 16
					MouseArea {
						anchors.fill: parent
						anchors.margins: -6
						cursorShape: Qt.PointingHandCursor
						onClicked: bar.shiftMonth(1)
					}
				}
			}

			Grid {
				columns: 7
				rowSpacing: 4
				columnSpacing: 4
				width: parent.width

				Repeater {
					model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
					delegate: Text {
						required property string modelData
						width: 28
						horizontalAlignment: Text.AlignHCenter
						text: modelData
						color: "#8a8a98"
						font.family: "JetBrainsMono Nerd Font"
						font.pixelSize: 11
					}
				}

				Repeater {
					model: bar.monthCells()
					delegate: Rectangle {
						required property int modelData
						width: 28
						height: 22
						radius: 6
						readonly property bool isToday: {
							const now = bar.now
							return modelData > 0
								&& modelData === now.getDate()
								&& bar.calendarMonth.getMonth() === now.getMonth()
								&& bar.calendarMonth.getFullYear() === now.getFullYear()
						}
						color: isToday ? "#1f33ccff" : "transparent"
						Text {
							anchors.centerIn: parent
							text: modelData > 0 ? modelData : ""
							color: parent.isToday ? "#33ccff" : "#c8c8d4"
							font.family: "JetBrainsMono Nerd Font"
							font.pixelSize: 12
							font.weight: parent.isToday ? Font.DemiBold : Font.Medium
						}
					}
				}
			}
		}

		}

		Rectangle {
		id: volumePanel
		visible: bar.volumeOpen
		x: Math.max(0, Math.min(bar.volumeIconX, overlay.width - 220))
		y: 2
		width: 220
		height: 78
		color: "#f20a0a0e"

		MouseArea {
			anchors.fill: parent
			onClicked: {}
		}

		Column {
			anchors.fill: parent
			anchors.margins: 12
			spacing: 10

			Row {
				spacing: 8
				width: parent.width

				Text {
					text: bar.volumeIcon()
					color: bar.volumeMuted ? "#8a8a98" : "#7eb6ff"
					font.family: "JetBrainsMono Nerd Font"
					font.pixelSize: 14
					MouseArea {
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						onClicked: bar.toggleMute()
					}
				}

				Text {
					text: bar.volumeMuted ? "Muted" : (bar.volumePct + "%")
					color: "#ececf2"
					font.family: "JetBrainsMono Nerd Font"
					font.pixelSize: 13
				}
			}

			Rectangle {
				id: slider
				width: parent.width
				height: 8
				radius: 4
				color: "#22ffffff"

				Rectangle {
					width: parent.width * Math.max(0, Math.min(1, bar.volumePct / 100))
					height: parent.height
					radius: 4
					color: bar.volumeMuted ? "#8a8a98" : "#7eb6ff"
				}

				MouseArea {
					anchors.fill: parent
					anchors.margins: -8
					cursorShape: Qt.PointingHandCursor
					onPressed: mouse => {
						if (!bar.sink || !bar.sink.audio)
							return
						bar.sink.audio.volume = Math.max(0, Math.min(1, mouse.x / slider.width))
						bar.syncFromServices()
					}
					onPositionChanged: mouse => {
						if (!pressed || !bar.sink || !bar.sink.audio)
							return
						bar.sink.audio.volume = Math.max(0, Math.min(1, mouse.x / slider.width))
						bar.syncFromServices()
					}
					onWheel: wheel => bar.setVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
				}
			}
		}
		}
	}
}
