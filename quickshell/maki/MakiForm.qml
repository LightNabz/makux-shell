import qs
import qs.maki
import Quickshell
import QtQuick

// rule list on the left, the chosen rule on the right
RetroWindow {
    id: form
    property string current: ""
    property string picking: "" // "rule" or a mood name while the image grid is open
    readonly property var rule: Maki.rules.find(r => r.id === current) ?? null
    title: "MAKI-CHAN RULES"

    function summary(r) {
        const when = ({ login: "At login", time: "At " + r.at, every: "Every " + r.minutes + "m", rain: "When it rains",
                        pomodoro: "Focus done", commits: "No commits " + r.at, late: "Up past " + r.at })[r.trigger] ?? r.trigger
        return (r.enabled === false ? "(off) " : "") + when
    }
    function select(id) {
        current = id
        picking = ""
        const r = Maki.rules.find(x => x.id === id)
        if (!r) return
        when.load(r.trigger === "every" ? String(r.minutes ?? 30) : r.at ?? "09:00")
        command.load(r.command ?? "")
        lines.load((r.lines ?? []).join("\n"))
    }
    function change(c) { if (rule) Maki.updateRule(current, c) }
    function setTrigger(t) {
        const start = { commits: "20:00", late: "01:00" }[t]
        change(start ? { trigger: t, at: start } : { trigger: t })
        when.load(t === "every" ? String(rule.minutes) : rule.at)
    }
    readonly property bool clocked: ["time", "commits", "late"].includes(rule?.trigger)
    function file(path) { return path ? path.split("/").pop() : "" }

    Column {
        spacing: 12

        Row { // who she is
            spacing: 8
            MakiInput { id: who; width: 156; hint: "Her name"; onEdited: t => Maki.setName(t) }
            Repeater {
                model: ["normal", "annoyed", "flustered"]
                Tile {
                    required property string modelData
                    implicitWidth: 92; implicitHeight: 30; iconSize: 11
                    icon: modelData + (Maki.images[modelData] ? " *" : "")
                    active: form.picking === modelData
                    onClicked: form.picking = form.picking === modelData ? "" : modelData
                }
            }
            Tile {
                implicitWidth: 80; implicitHeight: 30; iconSize: 11
                icon: Maki.enabled ? "Enabled" : "Disabled"
                active: Maki.enabled
                onClicked: Maki.setEnabled(!Maki.enabled)
            }
        }

        Row {
            spacing: 14
            Column {
                spacing: 6
                ListView {
                    width: 170; height: 394
                    clip: true
                    spacing: 4
                    model: Maki.rules
                    delegate: Rectangle {
                        id: entry
                        required property var modelData
                        readonly property bool on: form.current === modelData.id
                        width: 170; height: 40
                        radius: Theme.radius
                        color: on ? Theme.cream : Theme.raised
                        Column {
                            x: 8; y: 5; width: parent.width - 16
                            Txt { width: parent.width; text: form.summary(entry.modelData); font.bold: true; font.pixelSize: 11; color: entry.on ? Theme.ink : Theme.cream }
                            Txt { width: parent.width; text: entry.modelData.lines?.[0] ?? ""; font.pixelSize: 10; color: entry.on ? Theme.ink : Theme.muted }
                        }
                        MouseArea { anchors.fill: parent; onClicked: form.select(entry.modelData.id) }
                    }
                }
                Tile { implicitWidth: 170; implicitHeight: 30; iconSize: 12; icon: "+ New rule"; onClicked: form.select(Maki.addRule()) }
            }

            Item {
                width: 360; height: 430

                Txt { anchors.centerIn: parent; visible: form.rule === null; text: "Pick a rule, or make one"; color: Theme.muted }
                Column {
                    visible: form.rule !== null && form.picking === ""
                    spacing: 8
                    Txt { text: "WHEN"; font.pixelSize: 10; color: Theme.accent }
                    Chips {
                        options: [{ label: "Login", value: "login" }, { label: "Time", value: "time" },
                                  { label: "Every", value: "every" }, { label: "Rain", value: "rain" }]
                        value: form.rule?.trigger ?? ""
                        onPicked: t => form.setTrigger(t)
                    }
                    Chips {
                        options: [{ label: "Focus done", value: "pomodoro" }, { label: "No commits", value: "commits" }, { label: "Up late", value: "late" }]
                        value: form.rule?.trigger ?? ""
                        onPicked: t => form.setTrigger(t)
                    }
                    MakiInput {
                        id: when
                        width: 80
                        visible: form.clocked || form.rule?.trigger === "every"
                        hint: form.clocked ? "HH:mm" : "minutes"
                        onEdited: t => { // only save once it makes sense
                            if (form.clocked) {
                                if (/^([01]?\d|2[0-3]):[0-5]\d$/.test(t)) form.change({ at: t })
                            } else if (/^[1-9]\d{0,3}$/.test(t)) form.change({ minutes: Number(t) })
                        }
                    }
                    Txt { // what this trigger still needs
                        visible: text !== ""
                        color: Theme.accent; font.pixelSize: 11
                        text: form.rule?.trigger === "rain" && !WidgetStore.city ? "Set your city: weather widget, gear button"
                            : form.rule?.trigger === "commits" && !WidgetStore.github ? "Set your username: GitHub widget, gear button" : ""
                    }
                    Txt { text: "DOES"; font.pixelSize: 10; color: Theme.accent }
                    Chips {
                        options: [{ label: "Say", value: "say" }, { label: "Remind", value: "remind" }, { label: "Open app", value: "open" }]
                        value: form.rule?.action ?? "say"
                        onPicked: a => form.change({ action: a })
                    }
                    MakiInput {
                        id: command
                        width: 360
                        visible: form.rule?.action === "open"
                        hint: "Command, like: firefox"
                        onEdited: t => form.change({ command: t })
                    }
                    Txt { text: "POSE"; font.pixelSize: 10; color: Theme.accent }
                    Row {
                        spacing: 8
                        Chips {
                            options: [{ label: "Normal", value: "normal" }, { label: "Annoyed", value: "annoyed" }, { label: "Flustered", value: "flustered" }]
                            value: form.rule?.image ? "" : form.rule?.mood ?? ""
                            onPicked: m => form.change({ mood: m, image: "" })
                        }
                        Tile {
                            implicitWidth: 100; implicitHeight: 30; iconSize: 11
                            icon: form.rule?.image ? "Custom *" : "Custom..."
                            active: !!form.rule?.image
                            onClicked: form.picking = "rule"
                        }
                    }
                    Txt { text: "SAYS (one line each, picked at random)"; font.pixelSize: 10; color: Theme.accent }
                    MakiInput {
                        id: lines
                        width: 360
                        multiline: true
                        height: 80
                        hint: "What does she say?"
                        onEdited: t => form.change({ lines: t.split("\n").filter(l => l.trim()) })
                    }
                    Row {
                        spacing: 8
                        Tile { implicitWidth: 100; implicitHeight: 30; iconSize: 12; icon: "Test"; active: true; onClicked: Maki.testRule(form.current) }
                        Tile {
                            implicitWidth: 80; implicitHeight: 30; iconSize: 12
                            icon: form.rule?.enabled === false ? "Off" : "On"
                            onClicked: form.change({ enabled: form.rule.enabled === false })
                        }
                        Tile { implicitWidth: 80; implicitHeight: 30; iconSize: 12; icon: "Delete"; onClicked: { Maki.removeRule(form.current); form.current = "" } }
                    }
                    Txt { visible: Maki.muted; text: "DND or fullscreen is on, so she's holding it"; color: Theme.muted; font.pixelSize: 11 }
                }
                Column { // image picker for a mood, or for just this rule
                    visible: form.picking !== ""
                    spacing: 8
                    Txt { text: "Images and GIFs from your maki folder"; color: Theme.muted; font.pixelSize: 11 }
                    ImageGrid {
                        width: 360; height: 270
                        dir: Theme.dataDir + "/maki"
                        gifs: true
                        live: form.picking !== ""
                        onPicked: path => {
                            if (form.picking === "rule") form.change({ image: path })
                            else Maki.setImage(form.picking, path)
                            form.picking = ""
                        }
                    }
                    Row {
                        spacing: 8
                        Tile {
                            implicitWidth: 130; implicitHeight: 30; iconSize: 11; icon: "Use default"
                            onClicked: {
                                if (form.picking === "rule") form.change({ image: "" })
                                else Maki.setImage(form.picking, "")
                                form.picking = ""
                            }
                        }
                        Tile { implicitWidth: 80; implicitHeight: 30; iconSize: 11; icon: "Back"; onClicked: form.picking = "" }
                    }
                }
            }
        }
    }
    Component.onCompleted: who.load(Maki.name)
    function refresh() {
        who.load(Maki.name)
        select(current || (Maki.rules[0]?.id ?? ""))
    }
}
