import Quickshell
import Quickshell.Io
import QtQuick

// Wellbeing.qml — eye-break reminders ("look away" breaks).
// Lives in shell.qml as a non-visual controller; controls are rendered in
// ScreenTimePanel.qml (the battery component) and the break prompt in
// WellbeingOverlay.qml. Settings + current phase survive reloads in state/wellbeing.
Item {
	id: wb

	// ── Settings ──
	property bool active: false          // reminders on/off
	property int everyMin: 20            // remind every N minutes
	property int breakSec: 30            // look away for N seconds
	property bool soundOn: true
	property int volume: 50              // 0..100, playback volume only

	// ── Runtime ──
	property string phase: "work"        // work | break
	property real endsAt: 0              // ms epoch
	property real phaseMs: 1200000       // total duration of the current phase
	property real now: Date.now()
	property bool initialized: false
	property bool restoredRun: false
	readonly property bool away: root.stIdle || root.stLocked
	readonly property bool onBreak: active && initialized && phase === "break" && !away
	readonly property real remainingMs: Math.max(0, endsAt - now)
	readonly property real phaseProgress: phaseMs > 0
		? Math.max(0, Math.min(1, 1 - remainingMs / phaseMs))
		: 0
	readonly property string statusText: {
		if (!initialized) return "…"
		if (!active) return "Off"
		if (away) return "Paused · away"
		if (phase === "break") return "Look away · " + fmt(remainingMs)
		return "Next break in " + fmt(remainingMs)
	}

	function fmt(ms) {
		var s = Math.max(0, Math.ceil(ms / 1000))
		var m = Math.floor(s / 60)
		var sec = s % 60
		return m + ":" + (sec < 10 ? "0" : "") + sec
	}

	function fmtSecs(sec) {
		sec = Math.max(0, Math.round(sec))
		var m = Math.floor(sec / 60), s = sec % 60
		if (m <= 0) return s + "s"
		if (s === 0) return m + "m"
		return m + "m " + s + "s"
	}

	// ── Timers / transitions ──
	function tick() {
		now = Date.now()
		if (!active || away) return
		if (phase === "work" && now >= endsAt) startBreak()
		else if (phase === "break" && now >= endsAt) startWork()
	}

	function startWork() {
		phase = "work"
		phaseMs = Math.max(1, everyMin) * 60000
		endsAt = Date.now() + phaseMs
		now = Date.now()
	}

	function startBreak() {
		if (!active || away) return
		phase = "break"
		phaseMs = Math.max(1, breakSec) * 1000
		endsAt = Date.now() + phaseMs
		now = Date.now()
		playChime(false)
		Quickshell.execDetached(["notify-send", "-a", "Wellbeing", "-u", "normal",
			"Eye break", "Look away from the screen for " + fmtSecs(breakSec) + "."])
	}

	function finishBreak() {
		if (!active) return
		startWork()
	}

	function breakNow() {
		if (!active || away) return
		startBreak()
	}

	// ── Sound ──
	function playChime(force) {
		if (!soundOn && !force) return
		var v = Math.max(0, Math.min(100, volume)) / 100
		if (v <= 0) return
		Quickshell.execDetached(["pw-play", "--volume", v.toFixed(2), root.configPath + "/assets/timer.wav"])
	}
	function testSound() { playChime(true) }

	// ── Setting mutators ──
	function adjust(which, delta) {
		if (which === "every") everyMin = Math.max(1, Math.min(180, everyMin + delta))
		else if (which === "break") breakSec = Math.max(5, Math.min(600, breakSec + delta))
	}
	function setVolume(v) {
		volume = Math.max(0, Math.min(100, Math.round(v)))
	}

	// ── Persistence (state/wellbeing) ──
	function restore(text) {
		try {
			var o = JSON.parse(("" + text).trim())
			if (typeof o.active === "boolean") active = o.active
			if (o.everyMin > 0) everyMin = Math.max(1, Math.min(180, o.everyMin | 0))
			if (o.breakSec > 0) breakSec = Math.max(5, Math.min(600, o.breakSec | 0))
			else if (o.breakMin > 0 && o.breakMin !== 1) breakSec = Math.max(5, Math.min(600, (o.breakMin | 0) * 60))
			if (typeof o.soundOn === "boolean") soundOn = o.soundOn
			if (typeof o.volume === "number") volume = Math.max(0, Math.min(100, Math.round(o.volume)))
			if (active && (o.phase === "work" || o.phase === "break") && o.endsAt > Date.now()) {
				phase = o.phase
				phaseMs = o.phase === "break" ? Math.max(1, breakSec) * 1000 : Math.max(1, everyMin) * 60000
				endsAt = o.endsAt
				restoredRun = true
			}
		} catch (e) {}
	}

	function finishInit() {
		initialized = true
		now = Date.now()
		if (active && !away) {
			if (restoredRun && endsAt > now) {
				// resume where we left off; tick() finishes an expired phase
			} else {
				startWork()
			}
		} else {
			phase = "work"
			endsAt = 0
		}
	}

	function save() {
		if (!initialized) return
		root.saveState("wellbeing", JSON.stringify({
			active: active, everyMin: everyMin, breakSec: breakSec,
			soundOn: soundOn, volume: volume, phase: phase, endsAt: endsAt
		}))
	}

	Process {
		id: loadProc
		command: ["cat", root.statePath + "/wellbeing"]
		stdout: StdioCollector { onStreamFinished: wb.restore(this.text) }
		onExited: (code, status) => wb.finishInit()
	}
	Component.onCompleted: loadProc.running = true

	Timer {
		id: saveTimer
		interval: 250
		onTriggered: wb.save()
	}

	Timer {
		interval: 500
		repeat: true
		triggeredOnStart: true
		running: wb.initialized && wb.active && !wb.away
		onTriggered: wb.tick()
	}

	// settings changed → save + reschedule if needed
	onActiveChanged: {
		if (!initialized) return
		now = Date.now()
		if (active) {
			if (away) { phase = "work"; endsAt = 0 }
			else startWork()
		} else {
			phase = "work"
			endsAt = 0
		}
		saveTimer.restart()
	}
	onEveryMinChanged: {
		if (!initialized) return
		if (active && !away && phase === "work") startWork()
		saveTimer.restart()
	}
	onBreakSecChanged: if (initialized) saveTimer.restart()
	onSoundOnChanged: if (initialized) saveTimer.restart()
	onVolumeChanged: if (initialized) saveTimer.restart()
	onPhaseChanged: if (initialized) saveTimer.restart()
	onEndsAtChanged: if (initialized) saveTimer.restart()

	// pause and reset while idle / locked
	onAwayChanged: {
		if (!initialized) return
		now = Date.now()
		if (away) {
			phase = "work"
			endsAt = 0
		} else if (active) {
			startWork()
		}
	}
}
