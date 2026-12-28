import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ITEM = Path(__file__).resolve().parents[1]
SOURCE = ITEM / "qml/inir/services/Weather.qml"
QS = shutil.which("qs")
FRAME = {
    "status": "loaded", "location": "Fixture, Region", "city": "Fixture", "hasData": True,
    "updatedAt": "15:30",
    "current": {"code": 61, "isDay": True, "temperature": "21°C", "feelsLike": "20°C", "humidity": 64,
                "uvIndex": 3, "wind": "12", "windUnits": " kmh winds", "windDir": "SW", "precip": "0.4 mm",
                "visibility": "12 km", "pressure": "1012 hPa", "sunrise": "06:40", "sunset": "19:05",
                "high": "23°C", "low": "14°C"},
    "hourly": [{"hour": "15", "code": 0, "isDay": True, "temp": 21, "precip": 40}, {"hour": "16", "code": 3, "isDay": True, "temp": 22}],
    "daily": [{"code": 61, "hi": 23, "lo": 14, "high": "23°C", "low": "14°C"},
              {"code": 0, "hi": 25, "lo": 15, "high": "25°C", "low": "15°C"}],
    "air": {"available": True, "eaqi": 35, "pm25": "7", "pm10": "12", "ozone": "60"},
}


class WeatherSourceTest(unittest.TestCase):
    def test_reads_the_daemon_feed_without_fetching(self):
        source = SOURCE.read_text()
        self.assertIn("import shell.services as ShellServices", source)
        for word in ("Process", "curl", "wttr.in", "open-meteo", "ip-api", "ipwho", "nominatim", "where-am-i"):
            self.assertNotIn(word, source)


@unittest.skipUnless(QS, "weather runtime tests need Quickshell")
class WeatherBridgeTest(unittest.TestCase):
    def run_weather(self, weather="enable: true", has_data=True):
        with tempfile.TemporaryDirectory(prefix="shima-weather-") as directory:
            root = Path(directory)
            for path in ("home", "runtime"):
                (root / path).mkdir()
            (root / "runtime").chmod(0o700)
            modules = {
                "inir/services": {
                    "Network": "property bool online: true",
                    "DateTime": "property var clock: ({ date: new Date() })",
                    "Translation": 'readonly property var locale: Qt.locale("C"); function tr(text) { return text; }',
                },
                "inir/modules/common": {"Config": "property var options: ({ weather: { " + weather + " } })"},
                "Ryoku/Ui/Singletons": {"TimeFormat": 'function format(date) { return Qt.formatTime(date, "HH:mm"); }'},
                "shell/services": {"Weather": "property var current: FRAME.current; property string location: FRAME.location; "
                                   "property string city: FRAME.city; property bool hasData: HASDATA; property string status: FRAME.status; "
                                   "property string updatedAt: FRAME.updatedAt; property var hourly: FRAME.hourly; "
                                   "property var daily: FRAME.daily; property var air: FRAME.air; property int retries: 0; function retry() { retries++; }"
                                   .replace("FRAME", "(" + json.dumps(FRAME, ensure_ascii=False) + ")").replace("HASDATA", json.dumps(has_data))},
            }
            for module, singletons in modules.items():
                (root / module).mkdir(parents=True)
                entries = ["module " + module.replace("/", ".")]
                if module == "inir/services":
                    entries.append("singleton Weather 1.0 Weather.qml")
                    shutil.copyfile(SOURCE, root / module / "Weather.qml")
                for name, body in singletons.items():
                    entries.append(f"singleton {name} 1.0 {name}.qml")
                    (root / module / (name + ".qml")).write_text(
                        "pragma Singleton\nimport QtQuick\nimport Quickshell\nQtObject { " + body + " }\n")
                (root / module / "qmldir").write_text("\n".join(entries) + "\n")
            probe = root / "probe.qml"
            probe.write_text('''import QtQuick
import Quickshell
import inir.services
import shell.services as ShellServices
ShellRoot {
    Timer { interval: 100; running: true; onTriggered: {
        Weather.forceRefresh();
        Weather.getData();
        console.log("WEATHER_RESULT " + JSON.stringify({data: Weather.data, city: Weather.visibleCity, word: Weather.describeWeather(Weather.data?.wCode ?? "113"),
            on: Weather.enabled, night: Weather.isNightNow(), rain: Weather.withRain("Fixture", true), air: Weather.airQuality, retries: ShellServices.Weather.retries}));
        Qt.quit();
    } }
}
''')
            env = {"PATH": "/usr/bin:/bin", "HOME": str(root / "home"), "XDG_RUNTIME_DIR": str(root / "runtime"),
                   "QT_QPA_PLATFORM": "offscreen", "QT_QUICK_BACKEND": "software", "LANG": "C.UTF-8",
                   "QML_IMPORT_PATH": str(root), "QML2_IMPORT_PATH": str(root)}
            result = subprocess.run([QS, "-p", str(probe)], env=env, capture_output=True, text=True, timeout=10)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            rows = [line.split("WEATHER_RESULT ", 1)[1] for line in output.splitlines() if "WEATHER_RESULT " in line]
            self.assertEqual(len(rows), 1, output)
            return json.loads(rows[0])

    def test_frame_becomes_inir_fields(self):
        result = self.run_weather()
        data = result["data"]
        self.assertEqual(data["temp"], "21°C")
        self.assertEqual(data["tempFeelsLike"], "20°C")
        self.assertEqual(data["wCode"], "293")
        self.assertEqual(data["description"], "Light rain")
        self.assertEqual(data["humidity"], "64%")
        self.assertEqual(data["wind"], "12 km/h")
        self.assertEqual((data["tempMax"], data["tempMin"]), ("23°C", "14°C"))
        self.assertEqual([row["minuteOfDay"] for row in data["hourly"]], [900, 960])
        self.assertEqual(data["hourly"][1]["temp"], "22°")
        self.assertEqual(data["forecast"][0]["dayName"], "Today")
        self.assertEqual((data["forecast"][1]["code"], data["forecast"][1]["hiVal"]), ("113", 25))
        self.assertEqual(result["city"], "Fixture")
        self.assertFalse(result["night"])
        self.assertEqual(result["rain"], "Fixture · 40%")
        self.assertEqual((result["air"]["aqi"], result["air"]["scale"], result["air"]["label"]), ("35", "EAQI", "Fair"))
        self.assertEqual(result["retries"], 2)

    def test_the_weather_switches_are_the_ones_settings_write(self):
        # The pages write weather.enable and weather.hideLocation; reading the old keys left both switches dead.
        result = self.run_weather("enable: true, hideLocation: true")
        self.assertEqual((result["on"], result["city"]), (True, ""))
        self.assertFalse(self.run_weather("enable: false")["on"])

    def test_offline_no_face_calls_it_sunny(self):
        result = self.run_weather(has_data=False)
        self.assertEqual((result["word"], result["data"]["temp"]), ("No weather", "--°C"))


if __name__ == "__main__":
    unittest.main()
