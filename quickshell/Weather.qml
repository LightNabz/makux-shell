pragma Singleton
import qs.maki
import Quickshell
import QtQuick

// Open-Meteo, no key. Only fetches while a weather widget exists.
Singleton {
    id: weather
    property var now: null
    property var days: []
    property string place: ""
    property string status: ""
    property int ticket: 0 // ignores replies for an old city
    readonly property string city: WidgetStore.city
    readonly property bool wanted: WidgetStore.items.some(w => w.type === "weather") || Maki.watches("rain")

    onCityChanged: { now = null; refresh() }
    onWantedChanged: refresh()
    Timer { // every 30 min, every minute after a failure
        interval: weather.now && !weather.status ? 1800000 : 60000
        repeat: true; running: weather.wanted
        onTriggered: weather.refresh()
    }

    function get(url, id, done) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || id !== weather.ticket) return
            if (x.status !== 200) { weather.status = "Offline, retrying"; return }
            done(JSON.parse(x.responseText))
        }
        x.open("GET", url)
        x.send()
    }
    function refresh() {
        if (!wanted) return
        if (!city) { status = "Set your city in edit mode"; return }
        const id = ++ticket
        if (!now) status = "Loading..."
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(city), id, geo => {
            const g = geo.results?.[0]
            if (!g) { weather.now = null; weather.status = "City not found"; return }
            get("https://api.open-meteo.com/v1/forecast?latitude=" + g.latitude + "&longitude=" + g.longitude
                + "&current=temperature_2m,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min"
                + "&timezone=auto&forecast_days=4", id, d => {
                weather.place = g.name
                weather.now = d.current
                weather.days = d.daily.time.slice(1).map((t, i) => ({ date: t, code: d.daily.weather_code[i + 1],
                    max: Math.round(d.daily.temperature_2m_max[i + 1]), min: Math.round(d.daily.temperature_2m_min[i + 1]) }))
                weather.status = ""
            })
        })
    }

    function kind(code, day) {
        if (code >= 95) return "storm"
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "snow"
        if (code >= 51) return "rain"
        if (code >= 2) return "cloud"
        return day ? "sun" : "moon"
    }
    function label(code) {
        return ({ storm: "Storm", snow: "Snow", rain: "Rain", cloud: code >= 45 ? "Fog" : "Cloudy", sun: "Clear", moon: "Clear" })[kind(code, true)]
    }
    readonly property var icons: ({
        sun: ["...#...", ".#...#.", "..###..", "#.###.#", "..###..", ".#...#.", "...#..."],
        moon: ["..###..", ".##....", "###....", "###....", "###....", ".##..#.", "..###.."],
        cloud: [".......", "..##...", ".####..", ".#####.", "#######", "#######", "......."],
        rain: ["..##...", ".#####.", "#######", "#######", ".......", ".#.#.#.", "#.#.#.."],
        snow: ["..##...", ".#####.", "#######", "#######", ".......", ".#...#.", "...#..."],
        storm: ["..##...", ".#####.", "#######", "###.###", "...##..", "..##...", "..#...."]
    })
}
