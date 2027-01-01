import Quickshell
import Quickshell.Io
import QtQuick

// CPU, memory and disk numbers for the bar. Reads /proc directly, so only the
// disk usage needs a process.
Scope {
	id: root

	property string kernel: ""
	property int cpuPercent: 0
	// Costs a process every refresh, so only while the CPU details are shown
	property bool watchProcesses: false
	// Per program, highest first: { name, value }
	property var busiest: [] // percent of one thread, as in top
	property var largest: [] // KiB that are not shared with other programs
	readonly property int samples: 60 // two minutes
	property var cpuHistory: []
	property var memoryHistory: []
	property var threadPercents: []
	property string load: ""
	property real temperature: 0 // in °C
	readonly property bool hasTemperature: temperatureFile.path !== ""
	property real frequency: 0 // average of all threads in GHz
	// In KiB, as /proc/meminfo reports them; the names follow `free`
	property var memory: ({ total: 0, used: 0, free: 0, shared: 0, cache: 0, available: 0 })
	property var swap: ({ total: 0, used: 0, free: 0, zram: false })
	property var disk: ({ total: 0, used: 0, available: 0 })
	readonly property int memoryPercent: percent(memory.used, memory.total)
	readonly property int swapPercent: percent(swap.used, swap.total)
	readonly property int diskPercent: percent(disk.used, disk.used + disk.available) // as `df`

	property var lastCpu: null
	// Firefox names its content processes, cut to 15 characters by the kernel
	readonly property var firefoxProcesses: ["Isolated Web Co", "Isolated Servic", "Web Content", "WebExtensions", "Privileged Cont", "RDD Process", "Socket Process", "Utility Process"]

	function gib(kib: real): string {
		return (kib / 1048576).toFixed(1) + " GiB"
	}

	function percent(part: real, whole: real): int {
		return whole > 0 ? Math.round(100 * part / whole) : 0
	}

	// `fields` is one "cpu" line of /proc/stat
	function busyPercent(fields: var, last: var): int {
		return last ? percent(fields.total - last.total - (fields.idle - last.idle), fields.total - last.total) : 0
	}

	function readCpu(text: string): void {
		const current = text.split("\n").filter(line => line.startsWith("cpu")).map(line => {
			const fields = line.trim().split(/\s+/).slice(1, 9).map(Number)
			return { total: fields.reduce((sum, value) => sum + value, 0), idle: fields[3] + fields[4] }
		})
		if (lastCpu !== null) {
			const percents = current.map((fields, index) => busyPercent(fields, lastCpu[index]))
			cpuPercent = percents[0]
			threadPercents = percents.slice(1)
			cpuHistory = cpuHistory.concat(cpuPercent).slice(-samples)
		}
		lastCpu = current
	}

	function readMemory(text: string): void {
		const value = {}
		for (const line of text.split("\n")) {
			const match = line.match(/^(\w+):\s+(\d+)/)
			if (match) value[match[1]] = Number(match[2])
		}
		memory = {
			total: value.MemTotal,
			used: value.MemTotal - value.MemAvailable,
			free: value.MemFree,
			shared: value.Shmem,
			cache: value.Buffers + value.Cached + value.SReclaimable,
			available: value.MemAvailable
		}
		swap = {
			total: value.SwapTotal,
			used: value.SwapTotal - value.SwapFree,
			free: value.SwapFree,
			zram: swapsFile.text().includes("/dev/zram")
		}
		memoryHistory = memoryHistory.concat(memoryPercent).slice(-samples)
	}

	function readFrequency(text: string): void {
		const values = text.split("\n").filter(line => line.startsWith("cpu MHz")).map(line => Number(line.split(":")[1]))
		if (values.length > 0) frequency = values.reduce((sum, value) => sum + value, 0) / values.length / 1000
	}

	function readProcesses(text: string): void {
		// The first list of `top` is the average since boot, the second one is now
		const lines = text.slice(text.lastIndexOf("PID USER")).trim().split("\n").slice(1)
		const programs = {}
		for (const line of lines) {
			const fields = line.trim().split(/\s+/)
			const command = fields.slice(11).join(" ")
			if (command === "top") continue
			const name = firefoxProcesses.includes(command) ? "firefox" : command
			const program = programs[name] ?? { name: name, cpu: 0, memory: 0 }
			programs[name] = program
			program.cpu += Number(fields[8])
			program.memory += Number(fields[5]) - Number(fields[6])
		}
		const highest = key => Object.values(programs).sort((a, b) => b[key] - a[key]).slice(0, 5)
			.map(program => ({ name: program.name, value: program[key] }))
		busiest = highest("cpu").filter(program => program.value >= 1)
		largest = highest("memory")
	}

	onWatchProcessesChanged: if (watchProcesses) refreshDetails()

	function refreshDetails(): void {
		loadFile.reload()
		cpuinfoFile.reload()
		if (hasTemperature) temperatureFile.reload()
		topProcess.running = true
	}

	FileView { id: loadFile; path: "/proc/loadavg"; onLoaded: root.load = text().split(" ").slice(0, 3).join("  ") }
	FileView { id: cpuinfoFile; path: "/proc/cpuinfo"; onLoaded: root.readFrequency(text()) }
	FileView { id: temperatureFile; path: ""; onLoaded: root.temperature = Number(text()) / 1000 }

	// The number of a hwmon device changes between boots
	Process {
		running: true
		command: ["sh", "-c", "grep -lxE 'k10temp|coretemp' /sys/class/hwmon/hwmon*/name"]
		stdout: StdioCollector {
			onStreamFinished: {
				const file = text.trim().split("\n")[0]
				if (file !== "") temperatureFile.path = file.replace(/name$/, "temp1_input")
			}
		}
	}

	Process {
		id: topProcess
		// Without the user's toprc, which could change the columns
		command: ["env", "-u", "XDG_CONFIG_HOME", "HOME=/", "LC_ALL=C", "top", "-b", "-n", "2", "-d", "0.5", "-w", "200", "-e", "k"]
		stdout: StdioCollector { onStreamFinished: root.readProcesses(text) }
	}

	FileView { path: "/proc/sys/kernel/osrelease"; onLoaded: root.kernel = text().trim() }
	FileView { id: statFile; path: "/proc/stat"; onLoaded: root.readCpu(text()) }
	FileView { id: swapsFile; path: "/proc/swaps"; blockLoading: true }
	FileView { id: memoryFile; path: "/proc/meminfo"; onLoaded: root.readMemory(text()) }

	Process {
		id: diskProcess
		running: true
		command: ["df", "--block-size=1K", "--output=size,used,avail", "/"]
		stdout: StdioCollector {
			onStreamFinished: {
				const fields = text.trim().split("\n").pop().trim().split(/\s+/).map(Number)
				root.disk = { total: fields[0], used: fields[1], available: fields[2] }
			}
		}
	}

	Timer {
		interval: 2000
		running: true
		repeat: true
		onTriggered: {
			statFile.reload()
			memoryFile.reload()
			if (root.watchProcesses) root.refreshDetails()
		}
	}
	Timer {
		interval: 60000
		running: true
		repeat: true
		onTriggered: diskProcess.running = true
	}
}
