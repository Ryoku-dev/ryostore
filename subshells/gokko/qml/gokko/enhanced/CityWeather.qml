pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var cache: ({})
    property var queue: []
    property string pending: ""
    property string place: ""
    property real latitude: 0
    property real longitude: 0

    function key(city) { return city.trim().replace(/\s+/g, " ").toLowerCase() }
    function frame(city) { return cache["city:"+key(city)]?.frame || null }
    function request(city) {
        const k = key(city)
        if (!k || k.length > 128 || k === pending || queue.includes(k)) return
        if (cache["city:"+k]?.until > Date.now() || queue.length >= 16) return
        queue = queue.concat(k)
        next()
    }
    function next() {
        if (pending || !queue.length) return
        pending = queue[0]
        queue = queue.slice(1)
        geo.running = true
    }
    function finish(frame) {
        const updated = Object.assign({}, cache)
        for (const k of Object.keys(updated))
            if (updated[k].until <= Date.now()) delete updated[k]
        const keys = Object.keys(updated)
        if (keys.length >= 32) delete updated[keys[0]]
        updated["city:"+pending] = {frame: frame, until: Date.now() + (frame ? 900000 : 60000)}
        cache = updated
        pending = ""
        Qt.callLater(next)
    }
    Process {
        id: geo
        command: ["curl", "-fsS", "--max-time", "8", "-G",
            "https://geocoding-api.open-meteo.com/v1/search", "--data-urlencode", "name=" + root.pending,
            "-d", "count=1", "-d", "language=en"]
        stdout: StdioCollector {
            id: geoOutput
        }
        onExited: code => {
            try {
                if (code !== 0) throw Error("lookup failed")
                const r = JSON.parse(geoOutput.text).results[0]
                root.latitude = Number(r.latitude)
                root.longitude = Number(r.longitude)
                if (!Number.isFinite(root.latitude) || !Number.isFinite(root.longitude)) throw Error("invalid location")
                root.place = r.name
                forecast.running = true
            } catch (e) { root.finish(null) }
        }
    }
    Process {
        id: forecast
        command: ["curl", "-fsS", "--max-time", "10", "-G",
            "https://api.open-meteo.com/v1/forecast", "-d", "latitude=" + root.latitude,
            "-d", "longitude=" + root.longitude,
            "-d", "current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day",
            "-d", "hourly=temperature_2m,precipitation_probability",
            "-d", "daily=temperature_2m_max,temperature_2m_min,sunrise,sunset",
            "-d", "timezone=auto", "-d", "forecast_days=2"]
        stdout: StdioCollector { id: forecastOutput }
        onExited: code => {
            try {
                if (code !== 0) throw Error("forecast failed")
                const o = JSON.parse(forecastOutput.text)
                const c = o.current, d = o.daily, h = o.hourly
                if (!Number.isFinite(c.temperature_2m) || !h.time.length) throw Error("invalid forecast")
                let i = h.time.findIndex(t => t.slice(0,13) === c.time.slice(0,13))
                i = Math.max(0,i)
                const hourly = h.time.slice(i,i+6).map((t,j) => ({time:t.slice(11,16),temp:h.temperature_2m[i+j]}))
                root.finish({hasData:true,city:root.place,current:{
                    code:c.weather_code,isDay:c.is_day===1,tempC:c.temperature_2m,temp:c.temperature_2m,
                    temperature:Math.round(c.temperature_2m)+"°C",feels:c.apparent_temperature,
                    humidity:c.relative_humidity_2m,windValue:c.wind_speed_10m,hi:d.temperature_2m_max[0],
                    lo:d.temperature_2m_min[0],sunrise:d.sunrise[0].slice(11,16),sunset:d.sunset[0].slice(11,16),
                    precipProb:h.precipitation_probability[i]},hourly:hourly})
            } catch (e) { root.finish(null) }
        }
    }
}
