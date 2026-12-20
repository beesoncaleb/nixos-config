pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
	id: root

	property int cpu: 0
	property int mem: 0
	property int disk: 0
	property int battery: 0
	property string batteryStatus: "Unknown"
	property bool batteryPresent: false

	property var prevCpu: null

	function parseCpu(text) {
		const line = (text.split("\n")[0] || "").trim()
		if (!line.startsWith("cpu "))
			return
		const parts = line.split(/\s+/).slice(1).map(Number)
		const idle = (parts[3] || 0) + (parts[4] || 0)
		const total = parts.reduce((sum, n) => sum + n, 0)
		if (root.prevCpu) {
			const dTotal = total - root.prevCpu.total
			const dIdle = idle - root.prevCpu.idle
			if (dTotal > 0)
				root.cpu = Math.max(0, Math.min(100, Math.round((1 - dIdle / dTotal) * 100)))
		}
		root.prevCpu = { idle: idle, total: total }
	}

	function parseMem(text) {
		let total = 0
		let avail = 0
		for (const line of text.split("\n")) {
			if (line.startsWith("MemTotal:"))
				total = parseInt(line.split(/\s+/)[1], 10)
			else if (line.startsWith("MemAvailable:"))
				avail = parseInt(line.split(/\s+/)[1], 10)
		}
		if (total > 0)
			root.mem = Math.max(0, Math.min(100, Math.round((1 - avail / total) * 100)))
	}

	function parseBatteryCap(text) {
		const n = parseInt(text.trim(), 10)
		if (!isNaN(n)) {
			root.battery = n
			root.batteryPresent = true
		}
	}

	function parseBatteryStatus(text) {
		const status = text.trim()
		if (status.length > 0)
			root.batteryStatus = status
	}

	function parseDisk(text) {
		const lines = text.trim().split("\n")
		const last = lines[lines.length - 1] || ""
		const cols = last.trim().split(/\s+/)
		const pct = cols[4] || ""
		const n = parseInt(pct.replace("%", ""), 10)
		if (!isNaN(n))
			root.disk = n
	}

	FileView {
		id: cpuFile
		path: "/proc/stat"
		onLoaded: root.parseCpu(text())
		onFileChanged: reload()
	}

	FileView {
		id: memFile
		path: "/proc/meminfo"
		onLoaded: root.parseMem(text())
	}

	FileView {
		id: batCapFile
		path: "/sys/class/power_supply/BAT0/capacity"
		printErrors: false
		onLoaded: root.parseBatteryCap(text())
		onLoadFailed: root.batteryPresent = false
	}

	FileView {
		id: batStatFile
		path: "/sys/class/power_supply/BAT0/status"
		printErrors: false
		onLoaded: root.parseBatteryStatus(text())
	}

	Process {
		id: diskProc
		command: ["df", "-P", "/"]
		running: true
		stdout: StdioCollector {
			onStreamFinished: root.parseDisk(text)
		}
	}

	Timer {
		interval: 2000
		running: true
		repeat: true
		triggeredOnStart: true
		onTriggered: {
			cpuFile.reload()
			memFile.reload()
			batCapFile.reload()
			batStatFile.reload()
		}
	}

	Timer {
		interval: 30000
		running: true
		repeat: true
		onTriggered: diskProc.running = true
	}
}
