pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

// screenshots (annotated in satty) and screen recording (wf-recorder)
Singleton {
    id: cap
    property bool recording: false // true once frames are being captured
    property int seconds: 0
    readonly property string clock: Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0")

    function shot(full) { // the pause lets the menu get out of the picture
        Quickshell.execDetached(["sh", "-c", `
            sleep 0.35
            if [ "$1" = full ]; then set -- -o "$2"; else g=$(slurp) || exit; set -- -g "$g"; fi
            dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
            grim "$@" - | satty --filename - --output-filename "$dir/%Y%m%d-%H%M%S.png" --copy-command wl-copy --early-exit
        `, "_", full ? "full" : "region", Hyprland.focusedMonitor?.name ?? ""])
    }
    function record(full) {
        if (recorder.running) { stop(); return }
        recorder.exec(["sh", "-c", `
            sleep 0.35
            if [ "$1" = full ]; then target=-o; value=$2; else target=-g; value=$(slurp) || exit 0; fi
            dir="$HOME/Videos/Recordings"; mkdir -p "$dir"
            file="$dir/$(date +%Y%m%d-%H%M%S).mp4"
            if [ "$3" = yes ]; then set -- "--audio=$(pactl get-default-sink).monitor"; else set --; fi
            echo "$file"
            exec wf-recorder "$target" "$value" "$@" -f "$file"
        `, "_", full ? "full" : "region", Hyprland.focusedMonitor?.name ?? "", Theme.prefs.recordAudio ? "yes" : "no"])
    }
    function stop() { if (recorder.running) recorder.signal(2) } // SIGINT finishes the file properly

    Process {
        id: recorder
        property string file
        stdout: SplitParser { onRead: line => { recorder.file = line; cap.seconds = 0; cap.recording = true } }
        onExited: code => {
            if (cap.recording)
                Quickshell.execDetached(["notify-send", "-a", "Recorder", code === 0 ? "Recording saved" : "Recording stopped with an error", recorder.file])
            cap.recording = false
        }
    }
    Timer { interval: 1000; repeat: true; running: cap.recording; onTriggered: cap.seconds++ }
}
