pragma Singleton

// Which media player to show. The bar and the control center both ask here.
// Order: music playing, other playing, paused music, anything else paused.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: media

    property var pinned: null // picked on the Media page
    property var recent: [] // players that have played, latest first
    property var wasPlaying: []
    readonly property var players: Mpris.players.values
    readonly property var playing: players.filter(p => p.isPlaying)
    readonly property var list: [...players].sort((a, b) => score(a) - score(b) || age(a) - age(b))
    readonly property var current: players.includes(pinned) ? pinned : list[0] ?? null

    function isMusic(p) {
        const app = [p.desktopEntry, p.identity, p.dbusName].join(" ").toLowerCase()
        if (/spotify|ncspot|mpd|mopidy|cmus|rhythmbox|elisa|amberol|lollypop|strawberry|audacious|clementine|deadbeef|tidal|deezer|feishin|cider|youtube.?music/.test(app)) return true
        const url = String(p.metadata?.["xesam:url"] ?? "").toLowerCase()
        if (/^https?:/.test(url)) return /\/\/(music\.youtube|open\.spotify|music\.apple)\.|soundcloud\.com|bandcamp\.com|deezer\.com|tidal\.com/.test(url)
        if (/\.(mp3|flac|ogg|opus|m4a|wav|aac)$/.test(url)) return true
        if (/\.(mp4|mkv|webm|avi|mov)$/.test(url)) return false
        return !!p.trackAlbum // no address: songs usually name an album, videos don't
    }
    function score(p) {
        if (!p.trackTitle) return 4
        return (p.isPlaying ? 0 : 2) + (isMusic(p) ? 0 : 1)
    }
    function age(p) {
        const i = recent.indexOf(p)
        return i < 0 ? recent.length : i
    }
    function pin(p) { pinned = pinned === p ? null : p }

    onPlayingChanged: {
        // music that starts takes over from a pinned video
        if (pinned && !isMusic(pinned) && playing.some(p => !wasPlaying.includes(p) && isMusic(p))) pinned = null
        wasPlaying = playing
        recent = [...playing, ...recent.filter(p => !playing.includes(p) && players.includes(p))]
    }
}
