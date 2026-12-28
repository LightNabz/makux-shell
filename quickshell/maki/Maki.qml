pragma Singleton
import qs
import qs.maki
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

// Maki-chan's brain. Her rules, lines and reminders live in maki.json.
Singleton {
    id: maki
    property bool editing: false
    readonly property var rules: data.rules
    readonly property var images: data.images
    readonly property bool enabled: data.enabled
    property var queue: [] // waiting to be said: { key, text, mood, reminder }
    property var nextRun: ({}) // "every" rules, counted from when the shell started
    property bool ready: false
    readonly property bool muted: Theme.prefs.dnd || (Hyprland.focusedWorkspace?.hasFullscreen ?? false)
    readonly property var current: muted ? null : queue[0] ?? null
    readonly property string name: data.name

    function image(mood) { return "file://" + (data.images[mood] || Quickshell.shellPath("maki/default.png")) }

    function say(key, text, mood, reminder, extra) {
        if (queue.some(m => m.key === key)) return // never stack the same nag
        queue = [...queue, Object.assign({ key: key, text: text, mood: mood || "normal", reminder: reminder ?? false }, extra ?? {})]
    }
    function sayRule(rule) {
        const lines = rule.lines ?? []
        if (!lines.length) return
        // "remind" and "open" stay until you answer, "say" leaves on its own
        say(rule.id, lines[Math.floor(Math.random() * lines.length)], rule.mood, (rule.action ?? "say") !== "say",
            { image: rule.image ?? "", run: rule.action === "open" ? rule.command ?? "" : "" })
    }
    // apps open when she actually speaks, so never over a fullscreen game
    onCurrentChanged: {
        if (!current?.run || current.launched) return
        current.launched = true
        Quickshell.execDetached(["sh", "-c", current.run])
    }

    // editor
    function setName(text) { data.name = text }
    function setEnabled(on) { data.enabled = on; if (!on) queue = [] }
    function setImage(mood, path) { data.images = Object.assign({}, data.images, { [mood]: path }) }
    // a new or retimed rule waits for its next turn instead of firing while you type
    function hold(rule) {
        const session = Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ?? ""
        if (rule.trigger === "login") mark(rule.id, session)
        else if (rule.trigger === "time") {
            const [h, m] = rule.at.split(":").map(Number)
            mark(rule.id, Date.now() >= new Date().setHours(h, m, 0, 0) ? Qt.formatDateTime(new Date(), "yyyy-MM-dd") : "")
        }
        else if (rule.trigger === "rain") mark(rule.id, raining ? todayKey() : "")
        else if (rule.trigger === "late") mark(rule.id, isLate(rule.at) ? night() : "")
        else if (rule.trigger === "commits") {
            const d = new Date()
            mark(rule.id, d.getHours() * 60 + d.getMinutes() >= minutes(rule.at) ? todayKey() : "")
        }
        delete nextRun[rule.id]
    }
    function addRule() {
        const rule = { id: "u" + Date.now(), trigger: "every", minutes: 30, at: "09:00", mood: "normal", action: "say", lines: ["Hey. Pay attention to me."] }
        data.rules = [...data.rules, rule]
        return rule.id
    }
    function updateRule(id, change) {
        data.rules = [...data.rules].map(r => {
            if (r.id !== id) return r
            const next = Object.assign({ at: "09:00", minutes: 30 }, r, change)
            if (["trigger", "at", "minutes"].some(k => k in change && change[k] !== r[k])) hold(next)
            return next
        })
    }
    function removeRule(id) { data.rules = [...data.rules].filter(r => r.id !== id) }
    function testRule(id) {
        const rule = data.rules.find(r => r.id === id)
        if (!rule) return
        queue = queue.filter(q => q.key !== id)
        sayRule(rule)
    }

    function forget(id) { data.reminders = [...data.reminders].filter(r => r.id !== id) }
    function addReminder(at, text, mood) {
        data.reminders = [...data.reminders, { id: "r" + Date.now(), at: at, text: text, mood: mood || "normal" }]
    }
    function dismiss() {
        const m = queue[0]
        if (!m) return
        queue = queue.slice(1)
        if (m.reminder) forget(m.key)
    }
    function snooze() {
        const m = queue[0]
        if (!m) return
        dismiss()
        addReminder(Date.now() + 600000, m.text, m.mood)
    }

    // "30m laundry", "1h30m stretch" or "21:00 sleep"
    function parse(spec) {
        let t = spec.trim().match(/^(\d{1,2})[:.](\d\d)\s+(.+)$/)
        if (t) {
            if (Number(t[1]) > 23 || Number(t[2]) > 59) return null
            const at = new Date()
            at.setHours(Number(t[1]), Number(t[2]), 0, 0)
            if (at.getTime() <= Date.now()) at.setDate(at.getDate() + 1)
            return { at: at.getTime(), text: t[3], when: "At " + Qt.formatDateTime(at, "HH:mm") }
        }
        t = spec.trim().match(/^(?:(\d+)h)?(?:(\d+)m)?\s+(.+)$/)
        const min = t ? Number(t[1] ?? 0) * 60 + Number(t[2] ?? 0) : 0
        if (!min) return null
        return { at: Date.now() + min * 60000, text: t[3], when: "In " + min + " min" }
    }
    function remind(spec) {
        const r = parse(spec)
        if (!r || !data.enabled) return
        addReminder(r.at, r.text, "normal")
        say("ack" + Date.now(), "Fine, I'll remind you. " + r.when + ". Don't make it a habit.", "flustered")
    }

    // weather and GitHub only fetch when something needs them, so tell them when she does
    function watches(trigger) { return data.enabled && data.rules.some(r => r.trigger === trigger && r.enabled !== false) }
    readonly property bool raining: Weather.now !== null && ["rain", "storm"].includes(Weather.kind(Weather.now.weather_code, Weather.now.is_day))

    function todayKey() { return Qt.formatDateTime(new Date(), "yyyy-MM-dd") }
    function minutes(text) { const [h, m] = text.split(":").map(Number); return h * 60 + m }
    // "up late" runs from its time until 05:00; the night counts as one day
    function isLate(at) {
        const d = new Date(), cur = d.getHours() * 60 + d.getMinutes(), from = minutes(at)
        return (cur - from + 1440) % 1440 < (300 - from + 1440) % 1440
    }
    function night() { return Qt.formatDateTime(new Date(Date.now() - 5 * 3600000), "yyyy-MM-dd") }
    // true or false once GitHub answered recently, null while we don't know
    function noCommits() {
        if (!GitHub.user) return null
        if (Date.now() - GitHub.fetchedAt > 300000) { GitHub.refresh(); return null }
        const day = GitHub.days.find(d => d.date === todayKey())
        return day ? day.level === 0 : null
    }
    function once(rule, key) {
        if (data.ran[rule.id] === key) return
        mark(rule.id, key)
        sayRule(rule)
    }
    Connections {
        target: Pomodoro
        enabled: data.enabled
        function onFinished(focus) {
            if (focus && maki.ready && data.enabled)
                for (const rule of data.rules)
                    if (rule.trigger === "pomodoro" && rule.enabled !== false) maki.sayRule(rule)
        }
    }
    function migrate() { // adds the nosy rules to an existing maki.json, once
        if (data.version >= 3) return
        const fresh = [
            { id: "rain", trigger: "rain", mood: "flustered", lines: [ "It's raining. Take an umbrella. N-not that I care if you get soaked." ] },
            { id: "focus", trigger: "pomodoro", mood: "normal", lines: [ "You actually focused the whole time? ...Good job. Forget I said that." ] },
            { id: "commits", trigger: "commits", at: "20:00", mood: "annoyed", lines: [ "No commits today? Your graph has a hole in it, dummy." ] },
            { id: "late", trigger: "late", at: "01:00", mood: "annoyed", lines: [ "It's past one. Bed. I'm not asking twice." ] }
        ]
        data.rules = [...data.rules, ...fresh.filter(f => !data.rules.some(r => r.id === f.id))]
        data.version = 3
    }

    function tick() {
        if (!ready || !data.enabled) return
        const now = Date.now(), today = Qt.formatDateTime(new Date(), "yyyy-MM-dd")
        const session = Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ?? ""
        for (const r of data.reminders)
            if (r.at <= now) say(r.id, r.text, r.mood, true)
        for (const rule of data.rules) {
            if (rule.enabled === false) continue
            if (rule.trigger === "login") { // once per Hyprland session, not per qs restart
                if (data.ran[rule.id] === session) continue
                mark(rule.id, session)
                sayRule(rule)
            } else if (rule.trigger === "time") { // up to 2 h late, once a day
                const [h, m] = rule.at.split(":").map(Number)
                const late = now - new Date().setHours(h, m, 0, 0)
                if (late < 0 || late > 7200000 || data.ran[rule.id] === today) continue
                mark(rule.id, today)
                sayRule(rule)
            } else if (rule.trigger === "rain") {
                if (raining) once(rule, todayKey())
            } else if (rule.trigger === "late") {
                if (isLate(rule.at ?? "01:00")) once(rule, night())
            } else if (rule.trigger === "commits") {
                const d = new Date()
                if (data.ran[rule.id] !== todayKey() && d.getHours() * 60 + d.getMinutes() >= minutes(rule.at ?? "20:00")
                    && noCommits() === true) once(rule, todayKey())
            } else if (rule.trigger === "every" && rule.minutes > 0) {
                if (nextRun[rule.id] && now < nextRun[rule.id]) continue
                if (nextRun[rule.id]) sayRule(rule)
                nextRun[rule.id] = now + rule.minutes * 60000
            }
        }
    }
    function mark(id, value) { data.ran = Object.assign({}, data.ran, { [id]: value }) }
    function test() {
        const rules = data.rules
        if (rules.length) sayRule(rules[Math.floor(Math.random() * rules.length)])
    }

    Timer { interval: 10000; repeat: true; running: maki.ready && data.enabled; triggeredOnStart: true; onTriggered: maki.tick() }

    FileView {
        path: Quickshell.shellPath("maki.json")
        watchChanges: true // edit the file and she picks it up
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoaded: { maki.migrate(); maki.ready = true }
        onLoadFailed: error => { // first run: write the defaults out so they can be edited
            if (error === FileViewError.FileNotFound) { maki.migrate(); writeAdapter() }
            maki.ready = true
        }
        JsonAdapter {
            id: data
            property bool enabled: false // opt in from the rule editor
            property int version: 0
            property string name: "Maki-chan"
            property var images: ({ normal: "", annoyed: "", flustered: "" }) // full paths, empty = placeholder
            property var reminders: []
            property var ran: ({})
            property var rules: [
                { id: "hello", trigger: "login", mood: "normal", lines: [
                    "Oh, you're back. It's not like I was waiting.",
                    "Finally. Do you know how quiet it gets in here?" ] },
                { id: "water", trigger: "every", minutes: 60, mood: "annoyed", lines: [
                    "Drink some water, dummy. You look like a raisin.",
                    "One hour in that chair. Stand up. Now." ] },
                { id: "lunch", trigger: "time", at: "12:00", mood: "flustered", lines: [
                    "Go eat. I-I'm only saying it because you get grumpy." ] },
                { id: "sleep", trigger: "time", at: "23:30", mood: "annoyed", lines: [
                    "Still up? Go to bed. The code will be broken tomorrow too." ] }
            ]
        }
    }
}
