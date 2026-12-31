import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

// The notification service of the desktop: takes what programs send, decides what
// pops up, and keeps the rest until it is dismissed.
Scope {
	id: root

	readonly property int normalSeconds: 6
	readonly property int lowSeconds: 3
	readonly property int maxToasts: 4

	property alias quiet: stored.quiet // do not disturb: only critical ones pop up
	property bool centerOpen: false
	property var toasts: [] // newest first
	property var received: ({}) // id => milliseconds since 1970
	readonly property alias now: clock.date
	property var unread: [] // ids that came while the center was closed
	// Newest first
	readonly property var all: [...server.trackedNotifications.values].reverse()
	// One entry per program, ordered by its newest: { name, notifications }
	readonly property var groups: {
		const byName = new Map()
		for (const notification of all) {
			const name = notification.appName || "Unknown"
			if (!byName.has(name)) byName.set(name, [])
			byName.get(name).push(notification)
		}
		return [...byName].map(([name, notifications]) => ({ name, notifications }))
	}

	function secondsShown(notification: Notification): real {
		if (notification.urgency === NotificationUrgency.Critical) return 0
		// In milliseconds as sent, -1 leaves it to us and 0 means until dismissed
		if (notification.expireTimeout >= 0) return notification.expireTimeout / 1000
		return notification.urgency === NotificationUrgency.Low ? lowSeconds : normalSeconds
	}

	function age(notification: Notification, now: date): string {
		const minutes = Math.floor((now - (received[notification.id] ?? now)) / 60000)
		if (minutes < 1) return "now"
		if (minutes < 60) return minutes + "m"
		if (minutes < 24 * 60) return Math.floor(minutes / 60) + "h"
		return Math.floor(minutes / 60 / 24) + "d"
	}

	function hideToast(notification: Notification): void {
		toasts = toasts.filter(other => other !== notification)
		if (notification.transient) notification.expire()
	}

	// What a click does: open what it is about, when the program offers that
	function activate(notification: Notification): void {
		const action = notification.actions.find(action => action.identifier === "default")
		if (action) action.invoke()
		else notification.dismiss()
	}

	function clear(notifications: var): void {
		for (const notification of [...notifications]) notification.dismiss()
	}

	function toggleCenter(): void {
		centerOpen = !centerOpen
	}

	onCenterOpenChanged: if (centerOpen) {
		unread = []
		toasts = []
	}

	// Only ages need the seconds
	SystemClock {
		id: clock
		precision: SystemClock.Seconds
		enabled: root.centerOpen || root.toasts.length > 0
	}

	PersistentProperties {
		id: kept
		reloadableId: "notifications"
		property string received: "{}"
	}

	NotificationServer {
		id: server
		keepOnReload: true
		bodySupported: true
		bodyMarkupSupported: true
		bodyHyperlinksSupported: true
		actionsSupported: true
		imageSupported: true
		persistenceSupported: true

		onNotification: notification => {
			const id = notification.id
			notification.tracked = true
			// After a reload they all come again
			const before = notification.lastGeneration ? JSON.parse(kept.received)[id] : undefined
			root.received[id] = before ?? Date.now()
			kept.received = JSON.stringify(root.received)
			notification.closed.connect(() => {
				root.toasts = root.toasts.filter(other => other !== notification)
				root.unread = root.unread.filter(other => other !== id)
				delete root.received[id]
				kept.received = JSON.stringify(root.received)
			})
			if (root.centerOpen || notification.lastGeneration) return
			if (!notification.transient) root.unread = root.unread.filter(other => other !== id).concat(id)
			if (!root.quiet || notification.urgency === NotificationUrgency.Critical)
				root.toasts = [notification, ...root.toasts.filter(other => other !== notification)].slice(0, root.maxToasts)
		}
	}

	FileView {
		path: Quickshell.statePath("notifications.json")
		blockLoading: true
		printErrors: false // does not exist until something is changed
		onAdapterUpdated: writeAdapter()

		JsonAdapter {
			id: stored
			property bool quiet: false
		}
	}

	// quickshell ipc call notifications toggle
	IpcHandler {
		target: "notifications"
		function toggle(): void { root.toggleCenter() }
	}
}
