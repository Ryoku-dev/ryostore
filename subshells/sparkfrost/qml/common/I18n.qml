pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Interface text in Romanian, English and Japanese, plus date formats.
// Bindings that call t() update the moment the language changes.
Singleton {
    id: root

    // "auto" follows the system's language (LC_ALL, LC_MESSAGES, LANG);
    // one SparkFrost does not speak becomes English.
    readonly property string system: {
        const from = Quickshell.env("LC_ALL") || Quickshell.env("LC_MESSAGES") || Quickshell.env("LANG") || Qt.locale().name;
        const two = String(from).slice(0, 2).toLowerCase();
        return ["ro", "en", "ja"].includes(two) ? two : "en";
    }
    readonly property string lang: ["ro", "en", "ja"].includes(Settings.o.language) ? Settings.o.language : root.system
    readonly property var locale: Qt.locale(root.lang === "ja" ? "ja_JP" : (root.lang === "en" ? "en_US" : "ro_RO"))

    function t(key) {
        const entry = root.strings[key];
        if (!entry)
            return key;
        return entry[root.lang] ?? entry["en"] ?? key;
    }

    // "%1 days" with how many; Romanian says "20 de zile" from twenty on, and
    // again after each hundred. `shown` is the figure as written.
    function many(key, n, shown) {
        return root.t(key).replace("%1", String(shown ?? n) + (root.of(n) ? " de" : ""));
    }
    function of(n) {
        const r = Math.abs(n) % 100;
        return root.lang === "ro" && n !== 0 && (r === 0 || r >= 20);
    }

    function cap(s) {
        return s.length > 0 ? s[0].toUpperCase() + s.slice(1) : s;
    }

    function time(date, seconds) {
        if (!date)
            return "";
        const fmt = Settings.o.clock24 ? (seconds ? "HH:mm:ss" : "HH:mm") : (seconds ? "h:mm:ss AP" : "h:mm AP");
        return date.toLocaleTimeString(root.locale, fmt);
    }
    function shortDate(date) {
        if (!date)
            return "";
        if (root.lang === "ja")
            return date.toLocaleDateString(root.locale, "M月d日(ddd)");
        if (root.lang === "en")
            return date.toLocaleDateString(root.locale, "ddd, MMM d");
        return date.toLocaleDateString(root.locale, "ddd, d MMM");
    }
    function longDate(date) {
        if (root.lang === "ja")
            return date.toLocaleDateString(root.locale, "yyyy年M月d日");
        if (root.lang === "en")
            return date.toLocaleDateString(root.locale, "MMMM d, yyyy");
        return date.toLocaleDateString(root.locale, "d MMMM yyyy");
    }
    function weekday(date) {
        return root.cap(date.toLocaleDateString(root.locale, "dddd"));
    }
    // "joi, 31 decembrie": without the year.
    function dayMonth(date) {
        if (root.lang === "ja")
            return date.toLocaleDateString(root.locale, "M月d日 dddd");
        if (root.lang === "en")
            return date.toLocaleDateString(root.locale, "dddd, MMMM d");
        return date.toLocaleDateString(root.locale, "dddd, d MMMM");
    }
    function monthYear(date) {
        if (root.lang === "ja")
            return date.toLocaleDateString(root.locale, "yyyy年M月");
        return root.cap(date.toLocaleDateString(root.locale, "MMMM yyyy"));
    }
    function weekdays() {
        if (root.lang === "ja")
            return ["月", "火", "水", "木", "金", "土", "日"];
        if (root.lang === "en")
            return ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];
        return ["Lu", "Ma", "Mi", "Jo", "Vi", "Sâ", "Du"];
    }
    function hour(date) {
        if (!date)
            return "";
        if (root.lang === "ja")
            return date.getHours() + "時";
        return Settings.o.clock24 ? date.toLocaleTimeString(root.locale, "HH:mm") : date.toLocaleTimeString(root.locale, "h AP");
    }

    readonly property var strings: ({
            // Bar and common
            "workspace": {
                ro: "Spațiul de lucru",
                en: "Workspace",
                ja: "ワークスペース"
            },
            "calendar": {
                ro: "Calendar și vreme",
                en: "Calendar and weather",
                ja: "カレンダーと天気"
            },
            "cpu": {
                ro: "CPU",
                en: "CPU",
                ja: "CPU"
            },
            "gpu": {
                ro: "GPU",
                en: "GPU",
                ja: "GPU"
            },
            "ram": {
                ro: "RAM",
                en: "RAM",
                ja: "メモリ"
            },
            "temp": {
                ro: "Temperatură",
                en: "Temperature",
                ja: "温度"
            },
            "net": {
                ro: "Rețea",
                en: "Network",
                ja: "ネットワーク"
            },
            "temperature": {
                ro: "Temperatură",
                en: "Temperature",
                ja: "温度"
            },
            "memory": {
                ro: "Memorie",
                en: "Memory",
                ja: "メモリ"
            },
            "network": {
                ro: "Rețea",
                en: "Network",
                ja: "ネットワーク"
            },
            "volume": {
                ro: "Volum",
                en: "Volume",
                ja: "音量"
            },
            "mute": {
                ro: "Fără sunet",
                en: "Mute",
                ja: "ミュート"
            },
            "brightness": {
                ro: "Luminozitate",
                en: "Brightness",
                ja: "明るさ"
            },
            "notifications": {
                ro: "Notificări",
                en: "Notifications",
                ja: "通知"
            },
            "notification": {
                ro: "Notificare",
                en: "Notification",
                ja: "通知"
            },
            "controlCenter": {
                ro: "Centru de control",
                en: "Control center",
                ja: "コントロール"
            },
            "close": {
                ro: "Închide",
                en: "Close",
                ja: "閉じる"
            },
            "dismiss": {
                ro: "Închide",
                en: "Dismiss",
                ja: "閉じる"
            },
            "now": {
                ro: "acum",
                en: "now",
                ja: "今"
            },
            "urgent": {
                ro: "Urgent",
                en: "Urgent",
                ja: "緊急"
            },
            "on": {
                ro: "Pornit",
                en: "On",
                ja: "オン"
            },
            "off": {
                ro: "Oprit",
                en: "Off",
                ja: "オフ"
            },
            "confirm": {
                ro: "Sigur?",
                en: "Sure?",
                ja: "実行する？"
            },
            "apply": {
                ro: "Aplică",
                en: "Apply",
                ja: "適用"
            },
            "cancel": {
                ro: "Renunță",
                en: "Cancel",
                ja: "キャンセル"
            },
            "arrange": {
                ro: "Aranjează",
                en: "Arrange",
                ja: "配置"
            },
            "arrangeAvatar": {
                ro: "Aranjează avatarul",
                en: "Arrange the avatar",
                ja: "アバターを配置"
            },
            "arrangeBanner": {
                ro: "Aranjează bannerul",
                en: "Arrange the banner",
                ja: "バナーを配置"
            },
            "arrangeHint": {
                ro: "Trage poza ca s-o muți; rotița sau glisorul o măresc. Ce iese din chenar se vede estompat.",
                en: "Drag the picture to move it; the wheel or the slider enlarges it. What falls outside the frame shows dimmed.",
                ja: "ドラッグで移動、ホイールかスライダーで拡大。枠の外は暗く表示されます。"
            },
            "zoom": {
                ro: "Mărire",
                en: "Zoom",
                ja: "拡大"
            },
            "start": {
                ro: "Pornește",
                en: "Start",
                ja: "開始"
            },
            "loading": {
                ro: "Se încarcă",
                en: "Loading",
                ja: "読み込み中"
            },
            "warm": {
                ro: "Cald",
                en: "Warm",
                ja: "高温"
            },
            "critical": {
                ro: "Critic",
                en: "Critical",
                ja: "危険"
            },
            "limit": {
                ro: "limită",
                en: "limit",
                ja: "上限"
            },

            // Control center
            "upFor": {
                ro: "activ de",
                en: "up",
                ja: "稼働"
            },
            "settings": {
                ro: "Setări",
                en: "Settings",
                ja: "設定"
            },
            "lock": {
                ro: "Blochează",
                en: "Lock",
                ja: "ロック"
            },
            "power": {
                ro: "Alimentare",
                en: "Power",
                ja: "電源"
            },
            "shutdown": {
                ro: "Oprire",
                en: "Shut down",
                ja: "シャットダウン"
            },
            "reboot": {
                ro: "Repornire",
                en: "Restart",
                ja: "再起動"
            },
            "logout": {
                ro: "Deconectare",
                en: "Log out",
                ja: "ログアウト"
            },
            "nothingPlaying": {
                ro: "Nu rulează nimic",
                en: "Nothing playing",
                ja: "再生していません"
            },
            "previous": {
                ro: "Piesa anterioară",
                en: "Previous track",
                ja: "前の曲"
            },
            "next": {
                ro: "Piesa următoare",
                en: "Next track",
                ja: "次の曲"
            },
            "play": {
                ro: "Redă",
                en: "Play",
                ja: "再生"
            },
            "pause": {
                ro: "Pauză",
                en: "Pause",
                ja: "一時停止"
            },
            "wifi": {
                ro: "Wi-Fi",
                en: "Wi-Fi",
                ja: "Wi-Fi"
            },
            "bluetooth": {
                ro: "Bluetooth",
                en: "Bluetooth",
                ja: "Bluetooth"
            },
            "dnd": {
                ro: "Nu deranja",
                en: "Do not disturb",
                ja: "おやすみモード"
            },
            "nightLight": {
                ro: "Lumină caldă",
                en: "Night light",
                ja: "夜間モード"
            },
            "gameMode": {
                ro: "Mod joc",
                en: "Game mode",
                ja: "ゲームモード"
            },
            "microphone": {
                ro: "Microfon",
                en: "Microphone",
                ja: "マイク"
            },
            "clearAll": {
                ro: "Șterge tot",
                en: "Clear all",
                ja: "すべて消去"
            },

            // Media and equalizer
            "nowPlaying": {
                ro: "Redare",
                en: "Now playing",
                ja: "再生中"
            },
            "equalizer": {
                ro: "Egalizator",
                en: "Equalizer",
                ja: "イコライザー"
            },
            "band": {
                ro: "Banda",
                en: "Band",
                ja: "バンド"
            },
            "eqFailed": {
                ro: "Egalizatorul nu a pornit. E nevoie de PipeWire cu modulul filter-chain și de pactl.",
                en: "The equalizer could not start. It needs PipeWire's filter-chain module and pactl.",
                ja: "イコライザーを起動できませんでした。PipeWire の filter-chain と pactl が必要です。"
            },
            "eq_flat": {
                ro: "Plat",
                en: "Flat",
                ja: "フラット"
            },
            "eq_bass": {
                ro: "Bas",
                en: "Bass",
                ja: "低音"
            },
            "eq_treble": {
                ro: "Înalte",
                en: "Treble",
                ja: "高音"
            },
            "eq_vocal": {
                ro: "Voce",
                en: "Vocal",
                ja: "ボーカル"
            },
            "eq_pop": {
                ro: "Pop",
                en: "Pop",
                ja: "ポップ"
            },
            "eq_rock": {
                ro: "Rock",
                en: "Rock",
                ja: "ロック"
            },
            "eq_jazz": {
                ro: "Jazz",
                en: "Jazz",
                ja: "ジャズ"
            },
            "eq_classic": {
                ro: "Clasic",
                en: "Classical",
                ja: "クラシック"
            },

            // Network
            "connected": {
                ro: "Conectat",
                en: "Connected",
                ja: "接続済み"
            },
            "disconnected": {
                ro: "Deconectat",
                en: "Disconnected",
                ja: "未接続"
            },
            "type": {
                ro: "Tip",
                en: "Type",
                ja: "種類"
            },
            "interface": {
                ro: "Interfață",
                en: "Interface",
                ja: "インターフェース"
            },
            "address": {
                ro: "Adresă IP",
                en: "IP address",
                ja: "IP アドレス"
            },
            "linkSpeed": {
                ro: "Viteza legăturii",
                en: "Link speed",
                ja: "リンク速度"
            },
            "signal": {
                ro: "Semnal",
                en: "Signal",
                ja: "信号強度"
            },
            "traffic": {
                ro: "Trafic acum",
                en: "Traffic now",
                ja: "現在の通信量"
            },
            "speedTest": {
                ro: "Test de viteză",
                en: "Speed test",
                ja: "速度テスト"
            },
            "test_ping": {
                ro: "Ping",
                en: "Ping",
                ja: "Ping"
            },
            "test_down": {
                ro: "Descărcare",
                en: "Download",
                ja: "ダウンロード"
            },
            "test_up": {
                ro: "Încărcare",
                en: "Upload",
                ja: "アップロード"
            },
            "test_done": {
                ro: "Gata",
                en: "Done",
                ja: "完了"
            },
            "test_error": {
                ro: "Eroare",
                en: "Error",
                ja: "エラー"
            },
            "ping": {
                ro: "Ping",
                en: "Ping",
                ja: "Ping"
            },
            "download": {
                ro: "Descărcare",
                en: "Download",
                ja: "ダウンロード"
            },
            "upload": {
                ro: "Încărcare",
                en: "Upload",
                ja: "アップロード"
            },
            "testFailed": {
                ro: "Testul nu a reușit. Verifică conexiunea.",
                en: "The test failed. Check the connection.",
                ja: "テストに失敗しました。接続を確認してください。"
            },
            "dns": {
                ro: "Server DNS",
                en: "DNS server",
                ja: "DNS サーバー"
            },
            "custom": {
                ro: "Altul",
                en: "Custom",
                ja: "カスタム"
            },
            "fromRouter": {
                ro: "De la router (DHCP)",
                en: "From the router (DHCP)",
                ja: "ルーターから (DHCP)"
            },
            "networkSettings": {
                ro: "Setări de rețea",
                en: "Network settings",
                ja: "ネットワーク設定"
            },

            // Thermals, storage, GPU
            "thermals": {
                ro: "Temperaturi",
                en: "Temperatures",
                ja: "温度"
            },
            "cpuLoad": {
                ro: "Încărcare procesor",
                en: "Processor load",
                ja: "CPU 使用率"
            },
            "noSensors": {
                ro: "Nu găsesc senzori. Instalează lm_sensors și rulează sensors-detect.",
                en: "No sensors found. Install lm_sensors and run sensors-detect.",
                ja: "センサーが見つかりません。lm_sensors をインストールして sensors-detect を実行してください。"
            },
            "barSensor": {
                ro: "Senzor în bară",
                en: "Sensor in the bar",
                ja: "バーに表示するセンサー"
            },
            "full": {
                ro: "Ocupat",
                en: "Full",
                ja: "使用率"
            },
            "busy": {
                ro: "Solicitare",
                en: "Load",
                ja: "負荷"
            },
            "diskRead": {
                ro: "Citire",
                en: "Reading",
                ja: "読込"
            },
            "diskWrite": {
                ro: "Scriere",
                en: "Writing",
                ja: "書込"
            },
            "diskTemp": {
                ro: "Temperatură",
                en: "Temp.",
                ja: "温度"
            },
            "driveHours": {
                ro: "pornit %1 ore",
                en: "on for %1 h",
                ja: "稼働 %1 時間"
            },
            "driveFailing": {
                ro: "Cedează: salvează datele!",
                en: "Failing: save your data!",
                ja: "故障の恐れ：要バックアップ"
            },
            "measuredAgo": {
                ro: "măsurat acum %1",
                en: "measured %1 ago",
                ja: "%1前に測定"
            },
            "ryokuCard": {
                ro: "Cartea Ryoku",
                en: "Ryoku card",
                ja: "Ryoku カード"
            },
            "ryokuCardDesc": {
                ro: "Pune în meniul Terminal cartea ta de la Ryoku în locul celei de aici. E desenată de Ryoku și se schimbă numai acolo.",
                en: "Shows your own card from Ryoku in the Terminal menu instead of the one here. Ryoku draws it, and only Ryoku changes it.",
                ja: "ターミナルメニューに Ryoku の自分のカードを表示します。描くのも変えるのも Ryoku だけです。"
            },
            "cardOurs": {
                ro: "Înapoi la portretul meu",
                en: "Back to my portrait",
                ja: "自分の肖像に戻す"
            },
            "cardTheirs": {
                ro: "Arată cartea Ryoku",
                en: "Show the Ryoku card",
                ja: "Ryoku カードを表示"
            },
            "cardShare": {
                ro: "Distribuie",
                en: "Share card",
                ja: "共有"
            },
            "cardShared": {
                ro: "Copiată",
                en: "Copied",
                ja: "コピー済み"
            },
            "cardFailed": {
                ro: "N-a mers",
                en: "Failed",
                ja: "失敗"
            },
            "cardBinder": {
                ro: "Binder",
                en: "Binder",
                ja: "バインダー"
            },
            "cardCustom": {
                ro: "Modifică",
                en: "Customise",
                ja: "カスタム"
            },
            "cardDrawing": {
                ro: "Ryoku desenează cartea…",
                en: "Ryoku is drawing the card…",
                ja: "Ryoku がカードを描画中…"
            },
            "cardNone": {
                ro: "Ryoku n-a putut desena cartea",
                en: "Ryoku could not draw the card",
                ja: "カードを描画できません"
            },
            "cardCloser": {
                ro: "Mai aproape",
                en: "Closer",
                ja: "拡大"
            },
            "tagCentre": {
                ro: "Eticheta în centrul de control",
                en: "Tag in the control centre",
                ja: "コントロールセンターにタグ"
            },
            "tagCentreDesc": {
                ro: "Eticheta făcută de tine, sus, lângă numele contului",
                en: "The tag you made, at the top beside your account",
                ja: "自作のタグをアカウント名の上に表示します"
            },
            "tagLock": {
                ro: "Eticheta pe ecranul de blocare",
                en: "Tag on the lock screen",
                ja: "ロック画面にタグ"
            },
            "tagLockDesc": {
                ro: "Eticheta făcută de tine, deasupra portretului",
                en: "The tag you made, above the portrait",
                ja: "自作のタグを肖像の上に表示します"
            },
            "storage": {
                ro: "Stocare",
                en: "Storage",
                ja: "ストレージ"
            },
            "drives": {
                ro: "unități",
                en: "drives",
                ja: "台"
            },
            "swap": {
                ro: "Swap",
                en: "Swap",
                ja: "スワップ"
            },
            "systemDrive": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "used": {
                ro: "Folosit",
                en: "Used",
                ja: "使用"
            },
            "free": {
                ro: "Liber",
                en: "Free",
                ja: "空き"
            },
            "total": {
                ro: "Total",
                en: "Total",
                ja: "合計"
            },
            "notMounted": {
                ro: "Nemontat",
                en: "Not mounted",
                ja: "未マウント"
            },
            "gpuTitle": {
                ro: "Placă video",
                en: "Graphics card",
                ja: "グラフィックス"
            },
            "noGpu": {
                ro: "Nu am găsit o placă video pe care s-o pot citi",
                en: "No graphics card found that can be read",
                ja: "読み取れる GPU が見つかりません"
            },
            "gpuAsleep": {
                ro: "doarme",
                en: "asleep",
                ja: "スリープ中"
            },
            "load": {
                ro: "Încărcare",
                en: "Load",
                ja: "使用率"
            },
            "vram": {
                ro: "Memorie video",
                en: "Video memory",
                ja: "ビデオメモリ"
            },
            "clock": {
                ro: "Frecvență",
                en: "Clock",
                ja: "クロック"
            },
            "fanState": {
                ro: "Ventilator · stare",
                en: "Fan · state",
                ja: "ファン · 状態"
            },
            "driver": {
                ro: "Driver",
                en: "Driver",
                ja: "ドライバー"
            },
            "openBtop": {
                ro: "Deschide btop",
                en: "Open btop",
                ja: "btop を開く"
            },

            // Calendar and weather
            "previousMonth": {
                ro: "Luna trecută",
                en: "Previous month",
                ja: "前の月"
            },
            "nextMonth": {
                ro: "Luna viitoare",
                en: "Next month",
                ja: "次の月"
            },
            "today": {
                ro: "Azi",
                en: "Today",
                ja: "今日"
            },
            "wind": {
                ro: "Vânt",
                en: "Wind",
                ja: "風"
            },
            "humidity": {
                ro: "Umiditate",
                en: "Humidity",
                ja: "湿度"
            },
            "rain": {
                ro: "Ploaie",
                en: "Rain",
                ja: "降水確率"
            },
            "feels": {
                ro: "Resimțit",
                en: "Feels like",
                ja: "体感"
            },
            "nextHours": {
                ro: "Următoarele ore",
                en: "Next hours",
                ja: "今後の天気"
            },
            "weatherNoCity": {
                ro: "Alege orașul din Setări → Limbă și loc",
                en: "Choose your city in Settings → Language & place",
                ja: "設定 → 言語と地域 で都市を選んでください"
            },
            "cityNone": {
                ro: "Niciun oraș cu numele ăsta",
                en: "No city by that name",
                ja: "その名前の都市は見つかりません"
            },
            "weatherOffline": {
                ro: "Vremea nu e disponibilă acum",
                en: "Weather is unavailable right now",
                ja: "現在天気を取得できません"
            },
            "w_clear": {
                ro: "Senin",
                en: "Clear",
                ja: "晴れ"
            },
            "w_partly": {
                ro: "Parțial noros",
                en: "Partly cloudy",
                ja: "晴れ時々曇り"
            },
            "w_cloudy": {
                ro: "Înnorat",
                en: "Cloudy",
                ja: "曇り"
            },
            "w_fog": {
                ro: "Ceață",
                en: "Fog",
                ja: "霧"
            },
            "w_drizzle": {
                ro: "Burniță",
                en: "Drizzle",
                ja: "霧雨"
            },
            "w_rain": {
                ro: "Ploaie",
                en: "Rain",
                ja: "雨"
            },
            "w_snow": {
                ro: "Ninsoare",
                en: "Snow",
                ja: "雪"
            },
            "w_storm": {
                ro: "Furtună",
                en: "Storm",
                ja: "雷雨"
            },

            // Settings window
            "appliesNow": {
                ro: "Modificările se aplică imediat",
                en: "Changes apply right away",
                ja: "変更はすぐに反映されます"
            },
            "done": {
                ro: "Gata",
                en: "Done",
                ja: "完了"
            },
            "tab_appearance": {
                ro: "Aspect",
                en: "Appearance",
                ja: "外観"
            },
            "tab_bar": {
                ro: "Bară",
                en: "Bar",
                ja: "バー"
            },
            "tab_sound": {
                ro: "Sunet",
                en: "Sound",
                ja: "サウンド"
            },
            "tab_language": {
                ro: "Limbă",
                en: "Language",
                ja: "言語"
            },
            "tab_motion": {
                ro: "Animații",
                en: "Motion",
                ja: "アニメーション"
            },
            "tab_weather": {
                ro: "Vreme",
                en: "Weather",
                ja: "天気"
            },
            "tab_launcher": {
                ro: "Lansator",
                en: "Launcher",
                ja: "ランチャー"
            },
            "launcherDesc": {
                ro: "Fereastra din care cauți și deschizi aplicații, jocuri și ferestre",
                en: "Where you find and open apps, games and windows",
                ja: "アプリ・ゲーム・ウィンドウを探して開く画面"
            },
            "secLnOpen": {
                ro: "Deschidere",
                en: "Opening",
                ja: "開き方"
            },
            "secLnLook": {
                ro: "Aspect",
                en: "Look",
                ja: "見た目"
            },
            "secLnFind": {
                ro: "Ce găsește",
                en: "What it finds",
                ja: "検索対象"
            },
            "lnKey": {
                ro: "SUPER + SPACE",
                en: "SUPER + SPACE",
                ja: "SUPER + SPACE"
            },
            "lnKeyRyoku": {
                ro: "Fă din SparkFrost lansatorul lui Ryoku. Înapoi: Ryoku Settings → App launcher",
                en: "Make SparkFrost Ryoku's launcher. Back: Ryoku Settings → App launcher",
                ja: "SparkFrostをRyokuのランチャーにします。戻すには Ryoku Settings → App launcher"
            },
            "lnKeyAlone": {
                ro: "Pune această comandă pe tasta dorită: qs -p <folder> ipc call sparkfrost launcher",
                en: "Bind a key to: qs -p <folder> ipc call sparkfrost launcher",
                ja: "キーに割り当て: qs -p <folder> ipc call sparkfrost launcher"
            },
            "lnKeySet": {
                ro: "Folosește-l",
                en: "Use it",
                ja: "使う"
            },
            "lnKeyDone": {
                ro: "Pornit",
                en: "In use",
                ja: "使用中"
            },
            "launcherStyle": {
                ro: "Stilul",
                en: "Style",
                ja: "スタイル"
            },
            "launcherStyleDesc": {
                ro: "Plin: anotimpul, vremea și cerneala din bară. Simplu: o fereastră liniștită",
                en: "Full: the bar's season, weather and ink. Simple: a quiet window",
                ja: "フル：バーの季節・天気・墨。シンプル：静かなウィンドウ"
            },
            "lnFull": {
                ro: "Plin",
                en: "Full",
                ja: "フル"
            },
            "lnSimple": {
                ro: "Simplu",
                en: "Simple",
                ja: "シンプル"
            },
            "launcherOpening": {
                ro: "Cum se deschide",
                en: "How it opens",
                ja: "開き方の演出"
            },
            "launcherOpeningDesc": {
                ro: "Cerneala (sau gheața) coboară din bară în cinci feluri; „Mereu alta” le schimbă la fiecare deschidere",
                en: "Ink (or ice) comes down from the bar in five ways; Always different changes it every time",
                ja: "墨（氷）がバーから五通りに降りてきます。「毎回変える」は開くたびに変わります"
            },
            "launcherOpenSpeed": {
                ro: "Viteza deschiderii",
                en: "Opening speed",
                ja: "開く速さ"
            },
            "launcherOpenSpeedDesc": {
                ro: "Poți scrie din prima clipă, oricât ar dura animația",
                en: "You can type from the first moment, however long it takes",
                ja: "演出中でもすぐ入力できます"
            },
            "launcherSky": {
                ro: "Peisajul din bară",
                en: "The bar's landscape",
                ja: "バーの風景"
            },
            "launcherSkyDesc": {
                ro: "Soarele, luna, vremea și crengile, de o parte și de alta a căutării",
                en: "Sun, moon, weather and branches on both sides of the search",
                ja: "検索欄の両側に太陽・月・天気・枝"
            },
            "launcherFall": {
                ro: "Ce cade prin fereastră",
                en: "What falls through it",
                ja: "舞い落ちるもの"
            },
            "launcherFallDesc": {
                ro: "Petale, frunze, zăpadă sau ploaie, după anotimp și vreme. 0 = nimic",
                en: "Petals, leaves, snow or rain, by season and weather. 0 = nothing",
                ja: "季節と天気で花びら・葉・雪・雨。0でなし"
            },
            "launcherHome": {
                ro: "Prima pagină",
                en: "First page",
                ja: "最初のページ"
            },
            "launcherHomeDesc": {
                ro: "Iconițe mari sau o listă numerotată",
                en: "Large icons or a numbered list",
                ja: "大きなアイコンか番号付きリスト"
            },
            "lnTiles": {
                ro: "Iconițe",
                en: "Icons",
                ja: "アイコン"
            },
            "lnRows": {
                ro: "Listă",
                en: "List",
                ja: "リスト"
            },
            "launcherShelf": {
                ro: "Raftul cu jocuri",
                en: "Shelf of games",
                ja: "ゲーム棚"
            },
            "launcherShelfDesc": {
                ro: "Ultimele jocuri, cu coperțile lor, sub cele două panouri",
                en: "Your latest games with their covers, under both cards",
                ja: "最近のゲームのカバーを下に並べます"
            },
            "launcherWays": {
                ro: "Aplicații deschise altfel",
                en: "Programs opened another way",
                ja: "別の方法で開くアプリ"
            },
            "launcherWaysDesc": {
                ro: "Cele la care ai bifat „Ține minte”: administrator, fără internet și altele",
                en: "The ones you ticked Remember for: administrator, no internet and so on",
                ja: "「記憶する」を選んだもの（管理者、ネットなしなど）"
            },
            "lnWaysNone": {
                ro: "Niciuna",
                en: "None",
                ja: "なし"
            },
            "lnWays": {
                ro: "Deschide altfel…",
                en: "Open another way…",
                ja: "別の方法で開く…"
            },
            "lnWaysOn": {
                ro: "Se deschide mereu: %1",
                en: "Always opens: %1",
                ja: "常に：%1"
            },
            "lnOpenSo": {
                ro: "Deschide așa",
                en: "Open like this",
                ja: "この方法で開く"
            },
            "lnWaysKeep": {
                ro: "Ține minte pentru aplicația asta",
                en: "Remember for this program",
                ja: "このアプリで記憶する"
            },
            "lnWaysKeepNote": {
                ro: "De acum se deschide mereu așa",
                en: "From now on it always opens like this",
                ja: "今後は常にこの方法で開きます"
            },
            "lnWaysBack": {
                ro: "Înapoi",
                en: "Back",
                ja: "戻る"
            },
            "lnHold": {
                ro: "Gata. Apasă Enter ca să închizi.",
                en: "Done. Press Enter to close.",
                ja: "終了しました。Enterで閉じます。"
            },
            "lnKeyWays": {
                ro: "altfel",
                en: "another way",
                ja: "別の方法"
            },
            "lnWay_admin": {
                ro: "Ca administrator",
                en: "As administrator",
                ja: "管理者として"
            },
            "lnWayNote_admin": {
                ro: "Are drepturi depline; îți cere parola. Doar pentru aplicații care chiar au nevoie",
                en: "Full rights; asks for your password. Only for programs that need it",
                ja: "全権限。パスワードが必要です。必要なアプリだけに"
            },
            "lnWay_offline": {
                ro: "Fără internet",
                en: "No internet",
                ja: "ネットなし"
            },
            "lnWayNote_offline": {
                ro: "Aplicația nu vede rețeaua. Închide-o întâi, dacă e deja pornită",
                en: "The program sees no network. Close it first if it is already running",
                ja: "ネットに接続できません。起動中なら先に閉じてください"
            },
            "lnWay_private": {
                ro: "Fără fișierele mele",
                en: "Without my files",
                ja: "個人ファイルなし"
            },
            "lnWayNote_private": {
                ro: "Vede un folder personal gol și uită tot la închidere. Nu te apără de viruși",
                en: "Sees an empty home folder and forgets everything on closing. Not a guard against viruses",
                ja: "空のホームで起動し、終了時に消えます。ウイルス対策ではありません"
            },
            "lnWay_low": {
                ro: "Cu prioritate mică",
                en: "Low priority",
                ja: "低い優先度"
            },
            "lnWayNote_low": {
                ro: "Lasă procesorul altora: bun lângă un joc",
                en: "Leaves the processor to others: good beside a game",
                ja: "CPUを他に譲ります。ゲーム中に便利"
            },
            "lnWay_terminal": {
                ro: "În terminal",
                en: "In a terminal",
                ja: "ターミナルで"
            },
            "lnWayNote_terminal": {
                ro: "Vezi ce mesaje dă; bun când nu pornește",
                en: "Shows its messages; good when it will not start",
                ja: "メッセージを表示。起動しない時に"
            },
            "lnWay_gamemode": {
                ro: "Cu GameMode",
                en: "With GameMode",
                ja: "GameModeで"
            },
            "lnWayNote_gamemode": {
                ro: "Procesorul trece pe viteză maximă cât rulează",
                en: "The processor runs at full speed while it is open",
                ja: "実行中はCPUを最大性能に"
            },
            "lnWay_mangohud": {
                ro: "Cu MangoHud",
                en: "With MangoHud",
                ja: "MangoHudで"
            },
            "lnWayNote_mangohud": {
                ro: "Arată FPS și temperaturi peste imagine",
                en: "Shows FPS and temperatures over the picture",
                ja: "FPSと温度を表示"
            },
            "lnWay_gamescope": {
                ro: "Prin Gamescope",
                en: "Through Gamescope",
                ja: "Gamescopeで"
            },
            "lnWayNote_gamescope": {
                ro: "Pe tot ecranul, în propria lui fereastră de joc",
                en: "Full screen, in a game window of its own",
                ja: "専用のゲーム画面で全画面表示"
            },
            "lnWay_gpu": {
                ro: "Pe placa video puternică",
                en: "On the stronger graphics card",
                ja: "高性能GPUで"
            },
            "lnWayNote_gpu": {
                ro: "Pentru laptopuri cu două plăci video",
                en: "For laptops with two graphics cards",
                ja: "GPUが2つあるノートPC向け"
            },
            "lnWay_x11": {
                ro: "Prin XWayland",
                en: "Through XWayland",
                ja: "XWaylandで"
            },
            "lnWayNote_x11": {
                ro: "Modul vechi de afișare, când ceva pâlpâie sau nu merge",
                en: "The older way to draw, when something flickers or fails",
                ja: "表示がおかしい時の旧方式"
            },
            "lnWay_float": {
                ro: "Fereastră liberă",
                en: "Floating window",
                ja: "フローティング"
            },
            "lnWayNote_float": {
                ro: "Plutește peste celelalte, nu se așază lângă ele",
                en: "Floats over the others instead of tiling",
                ja: "他の上に浮かべます"
            },
            "lnWay_ws": {
                ro: "Pe spațiul de lucru: %1",
                en: "On workspace: %1",
                ja: "ワークスペース：%1"
            },
            "lnWayNote_ws": {
                ro: "← → schimbă numărul",
                en: "← → change the number",
                ja: "← → で番号を変更"
            },
            "launcherPlace": {
                ro: "Locul pe ecran",
                en: "Place on the screen",
                ja: "表示位置"
            },
            "launcherPlaceDesc": {
                ro: "În mijloc sau mai sus, sub bară",
                en: "In the middle, or higher up under the bar",
                ja: "中央、またはバーの下"
            },
            "lnMiddle": {
                ro: "Mijloc",
                en: "Middle",
                ja: "中央"
            },
            "lnTop": {
                ro: "Sus",
                en: "Top",
                ja: "上"
            },
            "launcherSize": {
                ro: "Mărimea",
                en: "Size",
                ja: "大きさ"
            },
            "launcherSizeDesc": {
                ro: "Câte iconițe și coperți încap pe rând",
                en: "How many icons and covers fit in a row",
                ja: "一列に並ぶアイコンとカバーの数"
            },
            "lnCompact": {
                ro: "Mic",
                en: "Compact",
                ja: "小"
            },
            "lnNormal": {
                ro: "Normal",
                en: "Normal",
                ja: "標準"
            },
            "lnLarge": {
                ro: "Mare",
                en: "Large",
                ja: "大"
            },
            "launcherIcons": {
                ro: "Iconițele",
                en: "Icons",
                ja: "アイコン"
            },
            "launcherIconsDesc": {
                ro: "În medalion, în ramă cu colțuri marcate, sau simple și mai mari",
                en: "In a medallion, in a box with marked corners, or bare and larger",
                ja: "メダル、角飾りの枠、または大きくそのまま"
            },
            "lnMedal": {
                ro: "Medalion",
                en: "Medallion",
                ja: "メダル"
            },
            "lnBox": {
                ro: "Ramă",
                en: "Box",
                ja: "枠"
            },
            "lnPlain": {
                ro: "Simple",
                en: "Bare",
                ja: "そのまま"
            },
            "launcherLead": {
                ro: "Panoul de detalii",
                en: "Details pane",
                ja: "詳細パネル"
            },
            "launcherLeadDesc": {
                ro: "În dreapta: arta jocului sau iconița mare, ferestrele deschise și ce poți face",
                en: "At the right: the game's art or a large icon, open windows and what you can do",
                ja: "右側にゲームのアートや大きなアイコン、開いているウィンドウ、操作を表示"
            },
            "launcherDim": {
                ro: "Întunecarea ecranului",
                en: "Dimming behind it",
                ja: "背景の暗さ"
            },
            "launcherDimDesc": {
                ro: "Cât se întunecă ecranul din spatele lansatorului",
                en: "How dark the screen behind the launcher goes",
                ja: "ランチャーの背後の暗さ"
            },
            "launcherGames": {
                ro: "Jocurile",
                en: "Games",
                ja: "ゲーム"
            },
            "launcherGamesDesc": {
                ro: "Jocurile instalate prin Steam, Heroic (Epic, GOG, Amazon) și Lutris, cu coperțile lor. Se citesc doar fișiere de pe calculator",
                en: "Games installed through Steam, Heroic (Epic, GOG, Amazon) and Lutris, with their covers. Only files on this computer are read",
                ja: "Steam・Heroic（Epic・GOG・Amazon）・Lutrisのゲームとカバー。PC内のファイルだけを読みます"
            },
            "launcherWeb": {
                ro: "Căutarea pe web",
                en: "Web search",
                ja: "ウェブ検索"
            },
            "launcherWebDesc": {
                ro: "Ultimul rând caută pe web ce ai scris, abia când îl alegi",
                en: "The last row searches the web for what you typed, only when you pick it",
                ja: "最後の行で入力内容をウェブ検索（選んだときだけ）"
            },
            "mediaHideTitles": {
                ro: "Ascunde ce asculți",
                en: "Hide what you play",
                ja: "再生中の内容を隠す"
            },
            "mediaHideTitlesDesc": {
                ro: "Apare doar numele programului, fără titlu, artist, site sau copertă, în panoul de sunet, centrul de control și bară. Bun pentru poze și transmisiuni în direct",
                en: "Only the program's name shows, with no title, artist, site or cover, in the sound panel, the control center and the bar. Good for screenshots and streaming",
                ja: "サウンドパネル、コントロールセンター、バーではアプリ名だけを表示し、曲名・アーティスト・サイト・カバーは出しません。スクリーンショットや配信に便利"
            },
            "streaming": {
                ro: "Mod streaming",
                en: "Streaming mode",
                ja: "配信モード"
            },
            "streamingDesc": {
                ro: "Ascunde în shell adresa IP, rețeaua, numele calculatorului și al contului, orașul, folderele, titlurile ferestrelor, ce asculți și textul notificărilor. Ce arată celelalte programe rămâne vizibil",
                en: "Hides, in the shell, the IP address, the network, the names of the computer and the account, the city, folders, window titles, what you play and what notifications say. Other programs still show what they show",
                ja: "シェル内の IP アドレス、ネットワーク、パソコン名とアカウント名、都市、フォルダー、ウィンドウ名、再生中の曲、通知の内容を隠します。ほかのアプリの表示はそのままです"
            },
            "streamAuto": {
                ro: "Pornește când partajezi ecranul",
                en: "On while the screen is shared",
                ja: "画面共有中は自動でオン"
            },
            "streamAutoDesc": {
                ro: "Pentru Discord, OBS sau un apel din browser care cere ecranul prin sistem. O captură făcută altfel nu se vede, așa că înainte de o transmisiune pornește-l de mână",
                en: "For Discord, OBS or a browser call that asks the system for the screen. A capture made another way goes unseen, so turn it on by hand before going live",
                ja: "システム経由で画面を取得する Discord、OBS、ブラウザー通話が対象です。別の方法のキャプチャは検出できないため、配信前は手動でオンにしてください"
            },
            "streamOn": {
                ro: "Mod streaming pornit",
                en: "Streaming mode is on",
                ja: "配信モード中"
            },
            "contentHidden": {
                ro: "Conținut ascuns",
                en: "Content hidden",
                ja: "内容は非表示"
            },
            "secPrivacy": {
                ro: "Intimitate",
                en: "Privacy",
                ja: "プライバシー"
            },
            "battery": {
                ro: "Baterie",
                en: "Battery",
                ja: "バッテリー"
            },
            "batFull": {
                ro: "Încărcată",
                en: "Full",
                ja: "満充電"
            },
            "batCharging": {
                ro: "Se încarcă",
                en: "Charging",
                ja: "充電中"
            },
            "batDraining": {
                ro: "Pe baterie",
                en: "On battery",
                ja: "バッテリー駆動"
            },
            "batToFull": {
                ro: "Plină în",
                en: "Full in",
                ja: "満充電まで"
            },
            "batLeft": {
                ro: "Mai ține",
                en: "Time left",
                ja: "残り時間"
            },
            "batRate": {
                ro: "Consum",
                en: "Rate",
                ja: "消費電力"
            },
            "batHealth": {
                ro: "Sănătate",
                en: "Health",
                ja: "状態"
            },
            "batLowTitle": {
                ro: "Baterie %1%",
                en: "Battery at %1%",
                ja: "バッテリー残量 %1%"
            },
            "batLowBody": {
                ro: "Conectează încărcătorul",
                en: "Plug in the charger",
                ja: "充電器を接続してください"
            },
            "powerProfile": {
                ro: "Mod de consum",
                en: "Power mode",
                ja: "電源モード"
            },
            "pp_saver": {
                ro: "Economic",
                en: "Saver",
                ja: "省電力"
            },
            "pp_balanced": {
                ro: "Echilibrat",
                en: "Balanced",
                ja: "バランス"
            },
            "pp_performance": {
                ro: "Performanță",
                en: "Performance",
                ja: "パフォーマンス"
            },
            "uiScale": {
                ro: "Mărimea interfeței",
                en: "Interface size",
                ja: "表示サイズ"
            },
            "uiScaleDesc": {
                ro: "Bara, panourile, lansatorul și setările, toate deodată. Pentru ecrane 4K sau text prea mic",
                en: "The bar, panels, launcher and settings together. For 4K screens or text that is too small",
                ja: "バー、パネル、ランチャー、設定をまとめて拡大します。4K 画面や文字が小さいときに"
            },
            "highContrast": {
                ro: "Contrast mai mare",
                en: "Higher contrast",
                ja: "高コントラスト"
            },
            "highContrastDesc": {
                ro: "Textul mic și liniile devin mai deschise la culoare",
                en: "Small text and lines get brighter",
                ja: "小さな文字と線を明るくします"
            },
            "solidPanels": {
                ro: "Panouri pline",
                en: "Solid panels",
                ja: "不透明パネル"
            },
            "solidPanelsDesc": {
                ro: "Nimic nu se mai vede prin panouri. Pentru când estomparea e oprită și textul din spate deranjează",
                en: "Nothing shows through the panels. For when blur is off and the text behind gets in the way",
                ja: "パネルの向こうが透けなくなります。ぼかしがオフで背後の文字が邪魔なときに"
            },
            "osd": {
                ro: "Indicator de volum",
                en: "Volume indicator",
                ja: "音量インジケーター"
            },
            "osdDesc": {
                ro: "O undă de gheață când volumul, microfonul sau luminozitatea se schimbă de la taste. La volum maxim, gheața crapă",
                en: "A wave of ice when the keys change the volume, the microphone or the brightness. At full volume the ice cracks",
                ja: "キーで音量・マイク・明るさを変えると氷の波が現れます。最大音量では氷にひびが入ります"
            },
            "osdRyokuDesc": {
                ro: "O undă de gheață când volumul, microfonul sau luminozitatea se schimbă de la taste. Dacă Ryoku îl arată și pe al lui, oprește unul dintre ele",
                en: "A wave of ice when the keys change the volume, the microphone or the brightness. If Ryoku shows its own as well, turn one of them off",
                ja: "キーで音量・マイク・明るさを変えると氷の波が現れます。Ryoku 側も表示される場合はどちらかをオフにしてください"
            },
            "osdPlace": {
                ro: "Locul indicatorului",
                en: "Where it shows",
                ja: "表示位置"
            },
            "osdPlaceDesc": {
                ro: "Pe ecranul în care lucrezi",
                en: "On the screen in use",
                ja: "使用中の画面に表示"
            },
            "osdTop": {
                ro: "Sus",
                en: "Top",
                ja: "上"
            },
            "osdBottom": {
                ro: "Jos",
                en: "Bottom",
                ja: "下"
            },
            "launcherHideTitles": {
                ro: "Ascunde titlurile ferestrelor",
                en: "Hide window titles",
                ja: "ウィンドウのタイトルを隠す"
            },
            "launcherHideTitlesDesc": {
                ro: "Ferestrele deschise apar doar cu numele programului. Bun pentru poze și transmisiuni în direct",
                en: "Open windows show only their program's name. Good for screenshots and streaming",
                ja: "開いているウィンドウはアプリ名だけで表示。スクリーンショットや配信に便利"
            },
            "launcherLearn": {
                ro: "Ține minte ce folosești",
                en: "Learn what you use",
                ja: "よく使うものを覚える"
            },
            "launcherLearnDesc": {
                ro: "Aplicațiile deschise des apar primele. Lista rămâne doar pe calculatorul tău",
                en: "Apps you open often come first. The list stays on this computer",
                ja: "よく開くアプリを上位に表示。記録はこのPCだけに残ります"
            },
            "lnForget": {
                ro: "Uită tot",
                en: "Forget all",
                ja: "消去"
            },
            "lnNone": {
                ro: "Fără",
                en: "None",
                ja: "なし"
            },
            "lnAsk": {
                ro: "Caută aplicații, jocuri, ferestre…",
                en: "Search apps, games, windows…",
                ja: "アプリ・ゲーム・ウィンドウを検索…"
            },
            "lnNothing": {
                ro: "Nimic cu numele ăsta",
                en: "Nothing by that name",
                ja: "見つかりません"
            },
            "lnFavourites": {
                ro: "Favorite și folosite des",
                en: "Favourites and most used",
                ja: "お気に入りとよく使う"
            },
            "lnGames": {
                ro: "Jocuri",
                en: "Games",
                ja: "ゲーム"
            },
            "lnWindows": {
                ro: "Ferestre deschise",
                en: "Open windows",
                ja: "開いているウィンドウ"
            },
            "lnTab_all": {
                ro: "Toate",
                en: "All",
                ja: "すべて"
            },
            "lnTab_apps": {
                ro: "Aplicații",
                en: "Apps",
                ja: "アプリ"
            },
            "lnTab_games": {
                ro: "Jocuri",
                en: "Games",
                ja: "ゲーム"
            },
            "lnTab_windows": {
                ro: "Ferestre",
                en: "Windows",
                ja: "ウィンドウ"
            },
            "lnTab_actions": {
                ro: "Acțiuni",
                en: "Actions",
                ja: "操作"
            },
            "lnKind_app": {
                ro: "Aplicație",
                en: "App",
                ja: "アプリ"
            },
            "lnKind_game": {
                ro: "Joc",
                en: "Game",
                ja: "ゲーム"
            },
            "lnKind_window": {
                ro: "Fereastră",
                en: "Window",
                ja: "ウィンドウ"
            },
            "lnKind_action": {
                ro: "Acțiune",
                en: "Action",
                ja: "操作"
            },
            "lnKind_sum": {
                ro: "Calcul",
                en: "Sum",
                ja: "計算"
            },
            "lnKind_web": {
                ro: "Web",
                en: "Web",
                ja: "ウェブ"
            },
            "lnOpen": {
                ro: "Deschide",
                en: "Open",
                ja: "開く"
            },
            "lnPlay": {
                ro: "Joacă",
                en: "Play",
                ja: "プレイ"
            },
            "lnGo": {
                ro: "Mergi la ea",
                en: "Go to it",
                ja: "移動"
            },
            "lnGoTo": {
                ro: "Mergi la: %1",
                en: "Go to: %1",
                ja: "移動: %1"
            },
            "lnGoWindow": {
                ro: "Mergi la fereastră",
                en: "Go to the window",
                ja: "ウィンドウへ移動"
            },
            "lnWindow": {
                ro: "Fereastră deschisă",
                en: "Open window",
                ja: "開いているウィンドウ"
            },
            "lnRun": {
                ro: "Pornește",
                en: "Run",
                ja: "実行"
            },
            "lnIn_flow": {
                ro: "Mereu alta",
                en: "Always different",
                ja: "毎回変える"
            },
            "lnIn_run": {
                ro: "Șuvoi",
                en: "One run",
                ja: "一筋"
            },
            "lnIn_curtain": {
                ro: "Perdea",
                en: "Curtain",
                ja: "幕"
            },
            "lnIn_sides": {
                ro: "Din margini",
                en: "From the sides",
                ja: "両側から"
            },
            "lnIn_strokes": {
                ro: "Pensulă",
                en: "Brush",
                ja: "筆"
            },
            "lnIn_drops": {
                ro: "Picături",
                en: "Drops",
                ja: "滴"
            },
            "lnIn_fade": {
                ro: "Simplu",
                en: "Fades in",
                ja: "フェード"
            },
            "lnPast": {
                ro: "Dinainte",
                en: "Earlier",
                ja: "履歴"
            },
            "lnCarry": {
                ro: "Continuă cu rezultatul",
                en: "Go on with the result",
                ja: "結果で続ける"
            },
            "lnKeyCopy": {
                ro: "copiază",
                en: "copy",
                ja: "コピー"
            },
            "lnKeyCarry": {
                ro: "continuă",
                en: "go on",
                ja: "続ける"
            },
            "lnKeyCalc": {
                ro: "calculează",
                en: "calculate",
                ja: "計算"
            },
            "lnKeyWeb": {
                ro: "web",
                en: "web",
                ja: "ウェブ"
            },
            "lnKeyDo": {
                ro: "acțiuni",
                en: "actions",
                ja: "操作"
            },
            "lnCopy": {
                ro: "Copiază rezultatul",
                en: "Copy the result",
                ja: "結果をコピー"
            },
            "lnSearch": {
                ro: "Caută",
                en: "Search",
                ja: "検索"
            },
            "lnPin": {
                ro: "Adaugă la favorite",
                en: "Add to favourites",
                ja: "お気に入りに追加"
            },
            "lnUnpin": {
                ro: "Scoate de la favorite",
                en: "Remove from favourites",
                ja: "お気に入りから外す"
            },
            "lnClose": {
                ro: "Închide fereastra",
                en: "Close the window",
                ja: "ウィンドウを閉じる"
            },
            "lnPlayed": {
                ro: "Jucat ultima dată: %1",
                en: "Last played: %1",
                ja: "最後にプレイ: %1"
            },
            "lnWeb": {
                ro: "Caută pe web cu %1",
                en: "Search the web with %1",
                ja: "%1で検索"
            },
            "lnPlayPause": {
                ro: "Redă sau oprește muzica",
                en: "Play or pause the music",
                ja: "再生・一時停止"
            },
            "lnNext": {
                ro: "Melodia următoare",
                en: "Next track",
                ja: "次の曲"
            },
            "lnSleep": {
                ro: "Adormire",
                en: "Sleep",
                ja: "スリープ"
            },
            "lnKeyOpen": {
                ro: "deschide",
                en: "open",
                ja: "開く"
            },
            "lnKeyMore": {
                ro: "mai multe",
                en: "more",
                ja: "その他"
            },
            "lnKeyTab": {
                ro: "altă filă",
                en: "next tab",
                ja: "次のタブ"
            },
            "lnKeyPin": {
                ro: "favorit",
                en: "favourite",
                ja: "お気に入り"
            },
            "lnKeyQuick": {
                ro: "direct",
                en: "direct",
                ja: "直接"
            },
            "lnKeyClose": {
                ro: "închide",
                en: "close",
                ja: "閉じる"
            },
            "tab_system": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "appearanceDesc": {
                ro: "Ediția, tema, culorile și transparența",
                en: "Edition, theme, colours and transparency",
                ja: "エディション、テーマ、色、透明度"
            },
            "transparency": {
                ro: "Transparență",
                en: "Transparency",
                ja: "透明度"
            },
            "transparencyDesc": {
                ro: "0% e opac, 100% e sticlă clară",
                en: "0% is solid, 100% is clear glass",
                ja: "0% は不透明、100% は透明なガラス"
            },
            "blur": {
                ro: "Blur",
                en: "Blur",
                ja: "ぼかし"
            },
            "blurDesc": {
                ro: "Cât de tare se estompează ce e în spate",
                en: "How soft everything behind the glass gets",
                ja: "背後のぼかしの強さ"
            },
            "frost": {
                ro: "Frost",
                en: "Frost",
                ja: "フロスト"
            },
            "frostDesc": {
                ro: "Granulație fină, ca gheața mată",
                en: "Fine grain, like frosted ice",
                ja: "すりガラスのような細かい粒子"
            },
            "accent": {
                ro: "Accent",
                en: "Accent",
                ja: "アクセント"
            },
            "lightMode": {
                ro: "Zi sau noapte",
                en: "Day or night",
                ja: "昼と夜"
            },
            "lightModeDesc": {
                ro: "Noapte și Zi sunt cele clasice. A mea: o faci cum vrei. După wallpaper: se ia singură după imagine. Ecranul de blocare rămâne noapte.",
                en: "Night and Day are the classic ones. Mine: made your way. By wallpaper: it follows the picture by itself. The lock screen stays a night sky.",
                ja: "夜と昼は標準です。自分用は好みに調整、壁紙は画像に自動で合わせます。ロック画面は夜のままです。"
            },
            "lightMine": {
                ro: "A mea",
                en: "Mine",
                ja: "自分用"
            },
            "lookDay": {
                ro: "Pornește de la",
                en: "Start from",
                ja: "もとにする色"
            },
            "lookDayDesc": {
                ro: "Panouri închise sau deschise. Ce alegi mai jos se vede pe loc.",
                en: "Dark or light panels. What you change below shows at once.",
                ja: "暗いパネルか明るいパネル。下の変更はすぐ反映されます。"
            },
            "lookDark": {
                ro: "Închis",
                en: "Dark",
                ja: "暗い"
            },
            "lookLight": {
                ro: "Deschis",
                en: "Light",
                ja: "明るい"
            },
            "lookBright": {
                ro: "Luminozitate",
                en: "Brightness",
                ja: "明るさ"
            },
            "lookBrightDesc": {
                ro: "Stânga mai închis, dreapta mai alb",
                en: "Left darker, right whiter",
                ja: "左で暗く、右で白く"
            },
            "lookWarm": {
                ro: "Căldură",
                en: "Warmth",
                ja: "暖かさ"
            },
            "lookWarmDesc": {
                ro: "Stânga mai rece, dreapta mai cald",
                en: "Left colder, right warmer",
                ja: "左で冷たく、右で暖かく"
            },
            "lookContrast": {
                ro: "Contrastul textului",
                en: "Text contrast",
                ja: "文字のコントラスト"
            },
            "lookContrastDesc": {
                ro: "Textul rămâne citibil la orice alegere",
                en: "Text stays readable whatever you choose",
                ja: "どの設定でも文字は読めます"
            },
            "lightNight": {
                ro: "Noapte",
                en: "Night",
                ja: "夜"
            },
            "lightDay": {
                ro: "Zi",
                en: "Day",
                ja: "昼"
            },
            "lightAuto": {
                ro: "După wallpaper",
                en: "By wallpaper",
                ja: "壁紙"
            },
            "themeKeep": {
                ro: "Păstrează culorile mele",
                en: "Keep my colours",
                ja: "自分の色を保つ"
            },
            "themeKeepDesc": {
                ro: "Oprit: tema vine cu culorile ei. Pornit: aduce doar formele și efectele, iar culorile rămân cele de acum.",
                en: "Off: a theme comes with its own colours. On: it brings only shapes and effects; the colours stay as they are now.",
                ja: "オフ: テーマ本来の色になります。オン: 形と効果だけが変わり、今の色はそのままです。"
            },
            "accentDesc": {
                ro: "Culoarea selecției și a undei",
                en: "Colour of the selection and the wave",
                ja: "選択と波形の色"
            },
            "acc_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "acc_wallpaper": {
                ro: "Din wallpaper",
                en: "From wallpaper",
                ja: "壁紙から"
            },
            "acc_aurora": {
                ro: "Aurora",
                en: "Aurora",
                ja: "オーロラ"
            },
            "acc_amethyst": {
                ro: "Ametist",
                en: "Amethyst",
                ja: "アメジスト"
            },
            "acc_ember": {
                ro: "Jar",
                en: "Ember",
                ja: "残り火"
            },
            "acc_custom": {
                ro: "Personalizat",
                en: "Custom",
                ja: "カスタム"
            },
            "accentCustom": {
                ro: "Culoarea ta",
                en: "Your colour",
                ja: "あなたの色"
            },
            "accentCustomDesc": {
                ro: "Alege nuanța pe bandă sau scrie un cod hex",
                en: "Pick a hue on the strip or type a hex code",
                ja: "帯で色相を選ぶか16進コードを入力"
            },
            "hyprBlur": {
                ro: "Reglează blur-ul în Hyprland",
                en: "Set Hyprland's blur",
                ja: "Hyprland のぼかしを調整"
            },
            "askBlur": {
                ro: "Blur în spatele sticlei",
                en: "Blur behind the glass",
                ja: "ガラスの背後をぼかす"
            },
            "askBlurDesc": {
                ro: "Îl desenează compozitorul, dacă știe: niri 26.04+, KDE Plasma, COSMIC",
                en: "Your compositor draws it, where it can: niri 26.04+, KDE Plasma, COSMIC",
                ja: "対応コンポジターが描画します(niri 26.04 以降、KDE Plasma、COSMIC)"
            },
            "blurRyokuDesc": {
                ro: "Blur-ul din spatele sticlei îl setează Ryoku, la Window Manager",
                en: "Ryoku sets the blur behind the glass, under Window Manager",
                ja: "ガラスの背後のぼかしは Ryoku の Window Manager で設定します"
            },
            "openInRyoku": {
                ro: "Deschide în Ryoku",
                en: "Open in Ryoku",
                ja: "Ryoku で開く"
            },
            "hyprBlurDesc": {
                ro: "Slider-ul de blur schimbă și blur-ul ferestrelor până la următorul reload",
                en: "The blur slider also changes window blur until the next reload",
                ja: "ぼかしのスライダーで、次のリロードまでウィンドウのぼかしも変わります"
            },
            "wallpaper": {
                ro: "Wallpaper",
                en: "Wallpaper",
                ja: "壁紙"
            },
            "wallpaperDesc": {
                ro: "Opțional: imaginea din care se iau culorile. Gol înseamnă detectare automată",
                en: "Optional: the image the colours come from. Empty means detect it",
                ja: "任意: 色の元になる画像。空欄なら自動検出"
            },
            "barDesc": {
                ro: "Forma barei de sus și ce cifre arată",
                en: "The top bar's shape and which figures it shows",
                ja: "上部バーの形と表示する数値"
            },
            "barStyle": {
                ro: "Stil",
                en: "Style",
                ja: "スタイル"
            },
            "barStyleDesc": {
                ro: "O linie de rezonanță, banda Terminal sau cioburi de cristal",
                en: "A resonance line, the Terminal band or crystal shards",
                ja: "共鳴の線、ターミナル帯、または氷晶の欠片"
            },
            "styleLine": {
                ro: "Linie",
                en: "Line",
                ja: "線"
            },
            "styleBand": {
                ro: "Bandă",
                en: "Band",
                ja: "帯"
            },
            "styleShards": {
                ro: "Cioburi",
                en: "Shards",
                ja: "欠片"
            },
            "terminal": {
                ro: "Terminal",
                en: "Terminal",
                ja: "ターミナル"
            },
            "shortcuts": {
                ro: "Scurtături",
                en: "Shortcuts",
                ja: "ショートカット"
            },
            "uptime": {
                ro: "Activ de",
                en: "Up for",
                ja: "稼働時間"
            },
            "kernel": {
                ro: "Kernel",
                en: "Kernel",
                ja: "カーネル"
            },
            "system": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "host": {
                ro: "Calculator",
                en: "Host",
                ja: "ホスト"
            },
            "noBio": {
                ro: "Încă nu ai scris nimic despre tine",
                en: "No signature yet",
                ja: "まだ署名がありません"
            },
            "files": {
                ro: "Fișiere",
                en: "Files",
                ja: "ファイル"
            },
            "music": {
                ro: "Muzică",
                en: "Music",
                ja: "音楽"
            },
            "defaultTag": {
                ro: "Rezonator",
                en: "Resonator",
                ja: "共鳴者"
            },
            "idLabel": {
                ro: "ID",
                en: "ID",
                ja: "ID"
            },
            "tab_identity": {
                ro: "Identitate",
                en: "Identity",
                ja: "プロフィール"
            },
            "identityDesc": {
                ro: "Cine apare în meniul Terminal: portret, banner, nume și etichete",
                en: "Who the Terminal menu shows: portrait, banner, name and tags",
                ja: "ターミナルに表示される肖像、バナー、名前、タグ"
            },
            "secSurface": {
                ro: "Suprafață",
                en: "Surface",
                ja: "表面"
            },
            "secColor": {
                ro: "Culoare",
                en: "Colour",
                ja: "色"
            },
            "secType": {
                ro: "Text",
                en: "Type",
                ja: "文字"
            },
            "secForm": {
                ro: "Cer și peisaj",
                en: "Sky and landscape",
                ja: "空と風景"
            },
            "secFigures": {
                ro: "Cifre și tavă",
                en: "Figures and tray",
                ja: "数値とトレイ"
            },
            "secClock": {
                ro: "Ceas și gheață",
                en: "Clock and ice",
                ja: "時計と氷"
            },
            "secReaction": {
                ro: "Reacția la muzică",
                en: "Reaction to music",
                ja: "音楽への反応"
            },
            "secVolume": {
                ro: "Volum și melodii",
                en: "Volume and tracks",
                ja: "音量と曲"
            },
            "fpsLow": {
                ro: "Cruță",
                en: "Sparing",
                ja: "節約"
            },
            "fpsMid": {
                ro: "Echilibrat",
                en: "Balanced",
                ja: "標準"
            },
            "fpsHigh": {
                ro: "Fin",
                en: "Fine",
                ja: "なめらか"
            },
            "secEq": {
                ro: "Egalizator",
                en: "Equalizer",
                ja: "イコライザー"
            },
            "secMotion": {
                ro: "Mișcare",
                en: "Motion",
                ja: "動き"
            },
            "secSmooth": {
                ro: "Fluiditate",
                en: "Smoothness",
                ja: "滑らかさ"
            },
            "secPlace": {
                ro: "Locație",
                en: "Place",
                ja: "場所"
            },
            "secNotifs": {
                ro: "Notificări",
                en: "Notifications",
                ja: "通知"
            },
            "secPresets": {
                ro: "Copii",
                en: "Backups",
                ja: "バックアップ"
            },
            "secProfile": {
                ro: "Profil",
                en: "Profile",
                ja: "プロフィール"
            },
            "secTags": {
                ro: "Etichete",
                en: "Tags",
                ja: "タグ"
            },
            "secAbout": {
                ro: "Despre",
                en: "About",
                ja: "紹介"
            },
            "styleLineDesc": {
                ro: "O linie fină cu stele, ceasul ca emblemă",
                en: "A hairline with stars, the clock as an emblem",
                ja: "星の並ぶ細い線、時計は紋章"
            },
            "styleBandDesc": {
                ro: "Banda din Terminal, cu taburi și capsule",
                en: "The Terminal band, with tabs and pills",
                ja: "タブとカプセルのターミナル帯"
            },
            "styleShardsDesc": {
                ro: "Cioburi de gheață cu fațete și sclipiri",
                en: "Ice shards with facets and glints",
                ja: "面と煌めきのある氷の欠片"
            },
            "ambientFps": {
                ro: "Cât de fin se mișcă",
                en: "How finely it moves",
                ja: "動きのなめらかさ"
            },
            "ambientFpsDesc": {
                ro: "Cruță: cel mult 20 de cadre pe secundă. Echilibrat: 60 cu muzică, 20 în liniște. Fin: 60 mereu. Pe baterie, cel mult 30",
                en: "Sparing: 20 frames a second at most. Balanced: 60 with music, 20 when quiet. Fine: 60 always. On battery, 30 at most",
                ja: "節約：最大20fps。標準：音楽中は60、静かな時は20。なめらか：常に60。バッテリー時は最大30"
            },
            "profileName": {
                ro: "Nume",
                en: "Name",
                ja: "名前"
            },
            "profileNameDesc": {
                ro: "Gol înseamnă numele contului",
                en: "Empty means the account name",
                ja: "空欄ならアカウント名"
            },
            "avatar": {
                ro: "Avatar",
                en: "Avatar",
                ja: "アバター"
            },
            "avatarDesc": {
                ro: "O imagine pătrată, și GIF; gol înseamnă ~/.face",
                en: "A square image, a GIF too; empty means ~/.face",
                ja: "正方形の画像（GIF可）。空欄なら ~/.face"
            },
            "banner": {
                ro: "Banner",
                en: "Banner",
                ja: "バナー"
            },
            "bannerDesc": {
                ro: "Imaginea din arcul portretului, și GIF; gol înseamnă un cer de stele",
                en: "The picture in the portrait arch, a GIF too; empty means a starry sky",
                ja: "肖像のアーチの画像（GIF可）。空欄なら星空"
            },
            "generated": {
                ro: "cer de stele",
                en: "starry sky",
                ja: "星空"
            },
            "profileId": {
                ro: "ID",
                en: "ID",
                ja: "ID"
            },
            "profileIdDesc": {
                ro: "Orice text; gol înseamnă un număr derivat din calculator",
                en: "Any text; empty means a number derived from this computer",
                ja: "任意の文字列。空欄ならこのPCから生成"
            },
            "titleTag": {
                ro: "Textul etichetei",
                en: "The tag's words",
                ja: "タグの言葉"
            },
            "titleTagDesc": {
                ro: "Scrie aici ce vrei să apară pe eticheta ta; se vede pe loc, literă cu literă. Gol: Rezonator",
                en: "Write here what your tag should say; it shows at once, letter by letter. Empty: Resonator",
                ja: "タグに出す言葉をここに書きます。一文字ずつすぐに反映。空欄：共鳴者"
            },
            "ribbon": {
                ro: "Panglică",
                en: "Ribbon",
                ja: "リボン"
            },
            "ribbonDesc": {
                ro: "Textul de pe panglica de sub portret; lăsat gol, numele sistemului",
                en: "The text on the ribbon under the portrait; left empty, the name of your system",
                ja: "肖像の下のリボンの文字（空欄ならシステム名）"
            },
            "bio": {
                ro: "Bio",
                en: "Bio",
                ja: "署名"
            },
            "bioDesc": {
                ro: "Un rând despre tine, de exemplu Discord-ul",
                en: "A line about you, your Discord for example",
                ja: "自己紹介の一行（例: Discord）"
            },
            "profileRows": {
                ro: "Rânduri de profil",
                en: "Profile rows",
                ja: "プロフィールの行"
            },
            "rowLabel": {
                ro: "Etichetă",
                en: "Label",
                ja: "ラベル"
            },
            "icon": {
                ro: "Iconiță",
                en: "Icon",
                ja: "アイコン"
            },
            "choose": {
                ro: "Alege…",
                en: "Choose…",
                ja: "選択…"
            },
            "tone_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "tone_amethyst": {
                ro: "Ametist",
                en: "Amethyst",
                ja: "紫晶"
            },
            "tone_gold": {
                ro: "Aur",
                en: "Gold",
                ja: "金"
            },
            "tone_ember": {
                ro: "Jar",
                en: "Ember",
                ja: "熾火"
            },
            "tone_storm": {
                ro: "Furtună",
                en: "Storm",
                ja: "嵐"
            },
            "tone_jade": {
                ro: "Jad",
                en: "Jade",
                ja: "翡翠"
            },
            "inBar": {
                ro: "În bară",
                en: "In the bar",
                ja: "バーの表示"
            },
            "inBarDesc": {
                ro: "Cifrele de utilizare de lângă ceas",
                en: "The usage figures next to the clock",
                ja: "時計の横の使用状況"
            },
            "tempSensor": {
                ro: "Senzor de temperatură",
                en: "Temperature sensor",
                ja: "温度センサー"
            },
            "tempSensorDesc": {
                ro: "Ce temperatură apare în bară",
                en: "Which temperature the bar shows",
                ja: "バーに表示する温度"
            },
            "clockFormat": {
                ro: "Ceas",
                en: "Clock",
                ja: "時計"
            },
            "clockFormatDesc": {
                ro: "Format de 24 sau de 12 ore",
                en: "24 or 12 hour format",
                ja: "24 時間制または 12 時間制"
            },
            "seconds": {
                ro: "Secunde",
                en: "Seconds",
                ja: "秒"
            },
            "secondsDesc": {
                ro: "Arată secundele în ceasul din bară",
                en: "Show seconds in the bar's clock",
                ja: "バーの時計に秒を表示"
            },
            "soundDesc": {
                ro: "Ce se mișcă pe bară când cântă muzica și cum sună ea",
                en: "What moves on the bar while music plays, and how it sounds",
                ja: "音楽に合わせてバーで動くものと、音の調整"
            },
            "noCava": {
                ro: "Instalează cava ca să reacționeze la sunet",
                en: "Install cava to react to sound",
                ja: "音に反応させるには cava をインストールしてください"
            },
            "wave": {
                ro: "Undă",
                en: "Wave",
                ja: "波形"
            },
            "dust": {
                ro: "Praf de stele",
                en: "Stardust",
                ja: "星屑"
            },
            "sensitivity": {
                ro: "Sensibilitate",
                en: "Sensitivity",
                ja: "感度"
            },
            "sensitivityDesc": {
                ro: "Cât de tare răspunde la volum",
                en: "How strongly it follows the volume",
                ja: "音量への反応の強さ"
            },
            "smoothing": {
                ro: "Netezire",
                en: "Smoothing",
                ja: "スムージング"
            },
            "smoothingDesc": {
                ro: "Mai mare înseamnă coborâre mai lentă",
                en: "Higher means a slower fall",
                ja: "高いほどゆっくり下がる"
            },
            "equalizerDesc": {
                ro: "10 benzi, prin PipeWire. Reglajele sunt în panoul Sunet, la Egalizator",
                en: "10 bands through PipeWire. The sliders are in the Sound panel, under Equalizer",
                ja: "PipeWire による 10 バンド。調整はサウンドパネルのイコライザーで"
            },
            "languageDesc": {
                ro: "Limba interfeței și formatele de dată",
                en: "Interface language and date formats",
                ja: "表示言語と日付の形式"
            },
            "interfaceLanguage": {
                ro: "Limba interfeței",
                en: "Interface language",
                ja: "表示言語"
            },
            "interfaceLanguageDesc": {
                ro: "Se schimbă imediat, peste tot",
                en: "Changes everywhere right away",
                ja: "すぐに全体へ反映"
            },
            "motionDesc": {
                ro: "Viteza animațiilor și intrarea panourilor",
                en: "Animation speed and how panels enter",
                ja: "アニメーションの速度とパネルの登場"
            },
            "speed": {
                ro: "Viteză",
                en: "Speed",
                ja: "速度"
            },
            "speedDesc": {
                ro: "100% e ritmul implicit",
                en: "100% is the default pace",
                ja: "100% が標準"
            },
            "openingStar": {
                ro: "Steaua de deschidere",
                en: "Opening star",
                ja: "開くときの星"
            },
            "openingStarDesc": {
                ro: "O stea înflorește înainte să apară setările",
                en: "A star blooms before the settings appear",
                ja: "設定が表示される前に星が咲く"
            },
            "animations": {
                ro: "Animații",
                en: "Animations",
                ja: "アニメーション"
            },
            "animationsDesc": {
                ro: "Oprit înseamnă fără nicio mișcare",
                en: "Off means no motion at all",
                ja: "オフにするとすべての動きを止めます"
            },
            "weatherDesc": {
                ro: "Locul pentru vreme și unitățile de măsură",
                en: "Where the weather is for, and its units",
                ja: "天気の地域と単位"
            },
            "city": {
                ro: "Oraș",
                en: "City",
                ja: "都市"
            },
            "search": {
                ro: "Caută",
                en: "Search",
                ja: "検索"
            },
            "units": {
                ro: "Unități",
                en: "Units",
                ja: "単位"
            },
            "unitsDesc": {
                ro: "Celsius sau Fahrenheit",
                en: "Celsius or Fahrenheit",
                ja: "摂氏または華氏"
            },
            "systemDesc": {
                ro: "Notificări, actualizări, stabilitate și preseturi salvate ca fișiere",
                en: "Notifications, updates, stability and presets saved as files",
                ja: "通知、アップデート、安定性、ファイルとして保存するプリセット"
            },
            "notifDaemon": {
                ro: "Primește notificările",
                en: "Receive notifications",
                ja: "通知を受け取る"
            },
            "notifDaemonDesc": {
                ro: "Oprește dacă alt program (mako, dunst, alt shell) le primește deja",
                en: "Turn off if another program (mako, dunst, another shell) already does",
                ja: "mako や dunst など別のプログラムが受け取る場合はオフに"
            },
            "dndDesc": {
                ro: "Fără popup-uri, doar cele urgente",
                en: "No popups except urgent ones",
                ja: "緊急のもの以外はポップアップしません"
            },
            "exportPreset": {
                ro: "Un fișier cu setările",
                en: "A file with your settings",
                ja: "設定をファイルに保存"
            },
            "export": {
                ro: "Exportă",
                en: "Export",
                ja: "書き出す"
            },
            "exportPresetDesc": {
                ro: "Un fișier în dosarul tău. „De dat altora” lasă deoparte numele, orașul, pozele și comenzile tale",
                en: "A file in your home folder. “To give away” leaves out your name, city, pictures and commands",
                ja: "ホームフォルダーに保存。「配布用」は名前・都市・画像・コマンドを含みません"
            },
            "exportAll": {
                ro: "Pentru mine",
                en: "For me",
                ja: "自分用"
            },
            "exportShare": {
                ro: "De dat altora",
                en: "To give away",
                ja: "配布用"
            },
            "bkSave": {
                ro: "Copia setărilor",
                en: "Copy of your settings",
                ja: "設定のバックアップ"
            },
            "bkSaveDesc": {
                ro: "Se face și singură: una pe zi, dacă ai schimbat ceva, și una înainte de orice schimbare mare",
                en: "Made by itself too: one a day if something changed, and one before any big change",
                ja: "変更があれば一日一回、大きな変更の前にも自動で作成されます"
            },
            "bkNow": {
                ro: "Fă o copie acum",
                en: "Make a copy now",
                ja: "今すぐ作成"
            },
            "bkNone": {
                ro: "Nicio copie încă",
                en: "No copies yet",
                ja: "まだありません"
            },
            "bkBack": {
                ro: "Pune-o înapoi",
                en: "Put it back",
                ja: "元に戻す"
            },
            "bkDrop": {
                ro: "Șterge copia",
                en: "Delete this copy",
                ja: "削除"
            },
            "bkMore": {
                ro: "Încă %1",
                en: "%1 more",
                ja: "他 %1 件"
            },
            "bkFewer": {
                ro: "Mai puține",
                en: "Fewer",
                ja: "折りたたむ"
            },
            "bk_mine": {
                ro: "Făcută de tine",
                en: "Made by you",
                ja: "手動"
            },
            "bk_day": {
                ro: "Copia zilei",
                en: "The day's copy",
                ja: "毎日の自動保存"
            },
            "bk_before": {
                ro: "Dinainte de o schimbare mare",
                en: "From before a big change",
                ja: "大きな変更の前"
            },
            "bkSaved": {
                ro: "Copia e gata.",
                en: "The copy is made.",
                ja: "作成しました。"
            },
            "bkRestored": {
                ro: "Setările sunt înapoi. Ce aveai înainte e prima copie din listă.",
                en: "Your settings are back. What you had before is the first copy in the list.",
                ja: "設定を戻しました。直前の状態は一覧の先頭にあります。"
            },
            "bkReset": {
                ro: "Totul e ca la început. Ce aveai înainte e prima copie din listă.",
                en: "Everything is as it was at first. What you had before is the first copy in the list.",
                ja: "初期状態に戻しました。直前の状態は一覧の先頭にあります。"
            },
            "bkTaken": {
                ro: "Fișierul e pus. Ce aveai înainte e prima copie din listă.",
                en: "The file is in use. What you had before is the first copy in the list.",
                ja: "読み込みました。直前の状態は一覧の先頭にあります。"
            },
            "bkFail": {
                ro: "Copia nu s-a putut face, așa că nu am schimbat nimic. Verifică locul liber de pe disc.",
                en: "The copy could not be made, so nothing was changed. Check the free space on the disk.",
                ja: "コピーを作成できなかったため、何も変更していません。ディスクの空き容量を確認してください。"
            },
            "cfgNoSave": {
                ro: "Setările nu se pot salva",
                en: "The settings cannot be saved",
                ja: "設定を保存できません"
            },
            "cfgNoSaveWhy": {
                ro: "Verifică spațiul de pe disc și dreptul de scriere în ~/.config/sparkfrost. Încerc din nou peste un minut.",
                en: "Check the free disk space and that ~/.config/sparkfrost can be written. It is tried again in a minute.",
                ja: "ディスクの空き容量と ~/.config/sparkfrost の書き込み権限を確認してください。1分後に再試行します。"
            },
            "cfgBroken": {
                ro: "Fișierul de setări nu a putut fi citit",
                en: "The settings file could not be read",
                ja: "設定ファイルを読み込めませんでした"
            },
            "cfgBack": {
                ro: "Am pus înapoi cea mai nouă copie.",
                en: "The newest copy is back in place.",
                ja: "最新のコピーに戻しました。"
            },
            "cfgFirst": {
                ro: "Nu există o copie, așa că pornesc cu setările de la început.",
                en: "There is no copy, so the first settings are used.",
                ja: "コピーがないため初期設定で始めます。"
            },
            "cfgKept": {
                ro: "Fișierul stricat e păstrat ca settings.broken.json.",
                en: "The broken file is kept as settings.broken.json.",
                ja: "壊れたファイルは settings.broken.json として残しています。"
            },
            "bkBad": {
                ro: "Fișierul lipsește sau nu e unul de la SparkFrost. Nu am schimbat nimic.",
                en: "The file is missing or not one of SparkFrost's. Nothing was changed.",
                ja: "ファイルがないか、SparkFrost のものではありません。変更はありません。"
            },
            "bkWritten": {
                ro: "Fișierul e în dosarul tău.",
                en: "The file is in your home folder.",
                ja: "ホームフォルダーに保存しました。"
            },
            "bkNotWritten": {
                ro: "Fișierul nu a putut fi scris.",
                en: "The file could not be written.",
                ja: "書き込めませんでした。"
            },
            "bkHeld": {
                ro: "Fișierul are și lucruri care pornesc comenzi sau lasă un AI să lucreze singur. Le-am lăsat deoparte; ia-le doar dacă ai încredere în ele:",
                en: "The file also has things that run commands or let an AI work by itself. They were left out; take them only if you trust them:",
                ja: "このファイルには、コマンドを実行するものやAIに自動作業を許す設定が含まれます。除外しました。信頼できる場合のみ追加してください："
            },
            "bkTakeHeld": {
                ro: "Ia-le și pe ele",
                en: "Take them too",
                ja: "これも追加"
            },
            "powerMenu": {
                ro: "Meniul de oprire",
                en: "Power menu",
                ja: "電源メニュー"
            },
            "secPower": {
                ro: "Blocare și oprire",
                en: "Lock and power",
                ja: "ロックと電源"
            },
            "powerTry": {
                ro: "Meniul de oprire",
                en: "Power menu",
                ja: "電源メニュー"
            },
            "powerTryDesc": {
                ro: "Se deschide din centrul de control, din lansator sau cu o tastă",
                en: "Opens from the control center, the launcher or a key",
                ja: "コントロールセンター、ランチャー、またはキーで開きます"
            },
            "powerEffect": {
                ro: "Meniu animat",
                en: "Animated menu",
                ja: "アニメーションメニュー"
            },
            "powerEffectDesc": {
                ro: "Peceți și fundal animat; oprit, rămân butoane simple",
                en: "Animated seals and background; off, plain buttons stay",
                ja: "アニメーション付きの印と背景。オフで通常のボタンに"
            },
            "powerAsk": {
                ro: "Întreabă înainte",
                en: "Ask first",
                ja: "実行前に確認"
            },
            "powerAskDesc": {
                ro: "A doua apăsare pentru deconectare, repornire și oprire",
                en: "A second press to log out, restart or shut down",
                ja: "ログアウト・再起動・シャットダウンは二回押して実行"
            },
            "powerSkip": {
                ro: "Butoanele din meniu",
                en: "Buttons in the menu",
                ja: "メニューのボタン"
            },
            "powerSkipDesc": {
                ro: "Apasă ca să ascunzi sau să arăți",
                en: "Press to hide or show",
                ja: "押して表示を切り替え"
            },
            "powerDim": {
                ro: "Fundalul meniului, cât de întunecat",
                en: "Behind the menu, how dark",
                ja: "メニューの背景の暗さ"
            },
            "powerDimDesc": {
                ro: "Fundalul din spatele meniului",
                en: "The background behind the menu",
                ja: "メニューの背景"
            },
            "pw_lock": {
                ro: "Blochează ecranul. Programele rămân deschise.",
                en: "Lock the screen. Your programs stay open.",
                ja: "画面をロックします。アプリは開いたままです。"
            },
            "pw_suspend": {
                ro: "Calculatorul adoarme și se trezește unde ai rămas.",
                en: "The computer sleeps, and wakes where you left it.",
                ja: "スリープし、続きから再開できます。"
            },
            "pw_logout": {
                ro: "Închide programele și te deconectează.",
                en: "Closes your programs and logs you out.",
                ja: "アプリを閉じてログアウトします。"
            },
            "pw_reboot": {
                ro: "Închide tot și repornește calculatorul.",
                en: "Closes everything and restarts the computer.",
                ja: "すべて閉じて再起動します。"
            },
            "pw_shutdown": {
                ro: "Închide tot și oprește calculatorul.",
                en: "Closes everything and turns the computer off.",
                ja: "すべて閉じて電源を切ります。"
            },
            "pwSure": {
                ro: "Sigur? Apasă încă o dată.",
                en: "Sure? Press once more.",
                ja: "もう一度押すと実行します。"
            },
            "pwOpenOne": {
                ro: "O fereastră e încă deschisă",
                en: "One window is still open",
                ja: "ウィンドウが 1 つ開いています"
            },
            "pwOpen": {
                ro: "%1 ferestre sunt încă deschise",
                en: "%1 windows are still open",
                ja: "ウィンドウが %1 個開いています"
            },
            "pwKeyPick": {
                ro: "alege",
                en: "pick",
                ja: "選択"
            },
            "pwKeyDo": {
                ro: "apasă",
                en: "press",
                ja: "実行"
            },
            "guide": {
                ro: "Ghidul de început",
                en: "Getting started",
                ja: "はじめに"
            },
            "guideDesc": {
                ro: "Limbă, aspect, culori, bară și animații, pe câteva pagini cu poze",
                en: "Language, look, colours, bar and motion on a few pages with pictures",
                ja: "言語、外観、色、バー、動きを絵付きで順に設定"
            },
            "guideOpenIt": {
                ro: "Deschide",
                en: "Open",
                ja: "開く"
            },
            "gdSkip": {
                ro: "Sari peste",
                en: "Skip",
                ja: "スキップ"
            },
            "gdBack": {
                ro: "Înapoi",
                en: "Back",
                ja: "戻る"
            },
            "gdNext": {
                ro: "Mai departe",
                en: "Next",
                ja: "次へ"
            },
            "gdStart": {
                ro: "Gata, să începem",
                en: "All set",
                ja: "はじめる"
            },
            "gdAll": {
                ro: "Toate setările",
                en: "All settings",
                ja: "すべての設定"
            },
            "gd_hello": {
                ro: "Bun venit în SparkFrost",
                en: "Welcome to SparkFrost",
                ja: "SparkFrost へようこそ"
            },
            "gd_helloDesc": {
                ro: "Câteva alegeri, un minut. Tot ce alegi se aplică pe loc și se poate schimba oricând din setări.",
                en: "A few choices, one minute. Each applies at once and can be changed later in the settings.",
                ja: "いくつか選ぶだけです。すぐに反映され、後から設定で変えられます。"
            },
            "gdAutoDesc": {
                ro: "Limba calculatorului",
                en: "The computer's own language",
                ja: "このパソコンの言語"
            },
            "gd_look": {
                ro: "Gheață sau cerneală?",
                en: "Ice or ink?",
                ja: "氷か、墨か"
            },
            "gd_lookDesc": {
                ro: "Două ediții complete: bară, panouri, animații și ecran de blocare. Uită-te la bara de sus când alegi.",
                en: "Two complete editions: bar, panels, motion and lock screen. Watch the bar above as you choose.",
                ja: "バー、パネル、動き、ロック画面まで揃った二つの版。選ぶと上のバーが変わります。"
            },
            "gd_colour": {
                ro: "De unde vin culorile",
                en: "Where the colours come from",
                ja: "色の決め方"
            },
            "gd_colourDesc": {
                ro: "Ale ediției, alese de tine sau luate singure din wallpaper, de fiecare dată când îl schimbi.",
                en: "The edition's own, picked by you, or taken from the wallpaper each time it changes.",
                ja: "版の色、自分で選んだ色、または壁紙から自動で。"
            },
            "gd_bar": {
                ro: "Forma barei",
                en: "The bar's form",
                ja: "バーの形"
            },
            "gd_barDesc": {
                ro: "Se schimbă pe loc, sus pe ecran. Ce apare pe ea alegi din Setări → Bară.",
                en: "It changes at once, at the top of the screen. What stands on it is in Settings → Bar.",
                ja: "画面上部ですぐに変わります。表示項目は設定 → バーで選べます。"
            },
            "gd_motion": {
                ro: "Câtă mișcare",
                en: "How much motion",
                ja: "動きの量"
            },
            "gd_motionDesc": {
                ro: "Mai mult arată mai viu, mai puțin consumă mai puțin. Cât te joci, efectele se opresc oricum.",
                en: "More is livelier, less uses less. While you play, the effects stop either way.",
                ja: "多いほど華やか、少ないほど軽くなります。ゲーム中は自動で止まります。"
            },
            "gdMo_full": {
                ro: "Tot",
                en: "Everything",
                ja: "すべて"
            },
            "gdMo_fullDesc": {
                ro: "60 de cadre pe secundă, pentru o placă video separată",
                en: "60 frames a second, for a separate graphics card",
                ja: "毎秒60コマ。独立したグラフィックカード向け"
            },
            "gdMo_even": {
                ro: "Echilibrat",
                en: "Balanced",
                ja: "標準"
            },
            "gdMo_evenDesc": {
                ro: "Toate efectele la 30 de cadre. Bun aproape oriunde",
                en: "Every effect at 30 frames. Good almost anywhere",
                ja: "全効果を毎秒30コマで。ほとんどの環境に"
            },
            "gdMo_light": {
                ro: "Ușor",
                en: "Light",
                ja: "軽め"
            },
            "gdMo_lightDesc": {
                ro: "20 de cadre, fără scene în panouri. Pentru laptop pe baterie",
                en: "20 frames, no scenes in the panels. For a laptop on battery",
                ja: "毎秒20コマ、パネルの背景なし。バッテリー駆動に"
            },
            "gdMo_none": {
                ro: "Fără animații",
                en: "No motion",
                ja: "動きなし"
            },
            "gdMo_noneDesc": {
                ro: "Totul stă pe loc",
                en: "Everything stands still",
                ja: "すべて静止します"
            },
            "gdScaleDesc": {
                ro: "Cât de mari sunt textele, butoanele și bara",
                en: "How large the text, buttons and bar are",
                ja: "文字、ボタン、バーの大きさ"
            },
            "gd_daily": {
                ro: "Pentru fiecare zi",
                en: "For every day",
                ja: "毎日のために"
            },
            "gd_dailyDesc": {
                ro: "Patru lucruri utile, care lucrează doar pe calculatorul tău.",
                en: "Four useful things that work only on your computer.",
                ja: "このパソコン内だけで動く、役に立つ四つの機能。"
            },
            "gdGame": {
                ro: "Mod joc automat",
                en: "Game mode by itself",
                ja: "自動ゲームモード"
            },
            "gdGameDesc": {
                ro: "Când se deschide un joc, efectele shell-ului se opresc",
                en: "When a game opens, the shell's effects stop",
                ja: "ゲームを開くと効果を止めます"
            },
            "gdShare": {
                ro: "Ascunde titlurile când partajezi ecranul",
                en: "Hide titles while you share the screen",
                ja: "画面共有中はタイトルを隠す"
            },
            "gdShareDesc": {
                ro: "Ferestre, muzică și notificări, cât vede cineva ecranul prin sistem",
                en: "Windows, music and notifications, while someone sees the screen through the system",
                ja: "ウィンドウ、音楽、通知のタイトルが対象です"
            },
            "gdClipDesc": {
                ro: "Ultimele 40, în lansator. Doar în memorie, fără parolele marcate ca secrete",
                en: "The last 40, in the launcher. In memory only, without passwords marked as secret",
                ja: "直近40件をランチャーに。メモリ内のみ、秘密の印付きは除外"
            },
            "gdHearDesc": {
                ro: "Îți spune când ai ascultat prea tare într-o săptămână",
                en: "Tells you when a week's listening gets too loud",
                ja: "一週間の音量が多すぎると知らせます"
            },
            "gdNet": {
                ro: "Pe internet: vremea (open-meteo.com primește coordonatele orașului, fără numele tău) și coperțile muzicii și ale jocurilor, luate de la YouTube, Steam și celelalte. Testul de viteză și versurile, doar dacă le pornești tu.",
                en: "Online: the weather (open-meteo.com is given the city's coordinates, without your name) and the covers of music and games, from YouTube, Steam and the like. The speed test and the lyrics, only if you turn them on.",
                ja: "通信するもの：天気（open-meteo.com に都市の座標のみ送信）と、YouTube や Steam などから取得する音楽・ゲームの画像。速度テストと歌詞は自分でオンにしたときだけです。"
            },
            "gd_ready": {
                ro: "Unde găsești totul",
                en: "Where everything is",
                ja: "どこに何があるか"
            },
            "gd_readyDesc": {
                ro: "Atât. Ghidul îl redeschizi din Setări → Sistem.",
                en: "That is all. The guide opens again from Settings → System.",
                ja: "以上です。このガイドは設定 → システムから開けます。"
            },
            "gdT_star": {
                ro: "Steaua",
                en: "The star",
                ja: "星"
            },
            "gdT_launcher": {
                ro: "Lansatorul",
                en: "The launcher",
                ja: "ランチャー"
            },
            "gdD_star": {
                ro: "Profilul tău și scurtăturile",
                en: "Your profile and shortcuts",
                ja: "プロフィールとショートカット"
            },
            "gdD_sliders": {
                ro: "Volum, rețea, muzică și butoane rapide",
                en: "Volume, network, music and quick buttons",
                ja: "音量、ネットワーク、音楽、クイック操作"
            },
            "gdD_search": {
                ro: "Aplicații, jocuri, calcule și alarme",
                en: "Apps, games, sums and alarms",
                ja: "アプリ、ゲーム、計算、アラーム"
            },
            "gdD_layout": {
                ro: "Toate ferestrele deschise, cu poze",
                en: "Every open window, with pictures",
                ja: "開いているウィンドウを一覧表示"
            },
            "gdD_gear": {
                ro: "Tot ce ai ales aici și multe altele",
                en: "All you chose here and much more",
                ja: "ここで選んだものと、その他すべて"
            },
            "gdD_power": {
                ro: "Blocare, adormire, repornire, oprire",
                en: "Lock, sleep, restart, shut down",
                ja: "ロック、スリープ、再起動、電源オフ"
            },
            "gdN_star": {
                ro: "în stânga barei",
                en: "left end of the bar",
                ja: "バーの左端"
            },
            "gdN_cc": {
                ro: "în dreapta barei",
                en: "right end of the bar",
                ja: "バーの右端"
            },
            "gdN_power": {
                ro: "în centrul de control",
                en: "in the control center",
                ja: "コントロールセンター内"
            },
            "lyrics": {
                ro: "Versuri în ritmul melodiei",
                en: "Lyrics in time with the song",
                ja: "歌詞を同期表示"
            },
            "lyricsDesc": {
                ro: "În panoul de sunet. Ca să le găsească, titlul și artistul melodiei ajung la lrclib.net, doar cât ai panoul deschis sau rândul pe ecran. Pentru un clip pe care nu îl știe, se iau subtitrările de pe YouTube (cu yt-dlp). Cât titlurile sunt ascunse sau în gaming mode nu se caută nimic. Când îl oprești, se șterg și versurile păstrate.",
                en: "In the sound panel. To find them, the title and the artist of the song go to lrclib.net, only while the panel is open or the line is on the screen. For a video it does not know, the captions come from YouTube (with yt-dlp). Nothing is looked up while titles are hidden or in game mode. Turning it off also deletes the ones kept.",
                ja: "サウンドパネルに表示。検索のため、パネルか画面の一行を表示している間だけ、曲名とアーティストが lrclib.net に送られます。見つからない動画は YouTube の字幕を使います（yt-dlp）。タイトル非表示中とゲームモード中は検索しません。オフにすると保存分も削除します。"
            },
            "lyricsWeb": {
                ro: "Orice clip din browser",
                en: "Any video in the browser",
                ja: "ブラウザのすべての動画"
            },
            "lyricsWebDesc": {
                ro: "Melodiile de pe YouTube, SoundCloud și Spotify se caută oricum. Cu asta pleacă titlul oricărui clip pe care îl deschizi, nu doar al celor care par melodii.",
                en: "Songs on YouTube, SoundCloud and Spotify are looked up anyway. With this the title of any video you play is sent, not only of those that look like songs.",
                ja: "YouTube、SoundCloud、Spotify の曲はもともと検索されます。オンにすると、曲らしくない動画のタイトルも送られます。"
            },
            "lyricsLine": {
                ro: "Un rând pe ecran",
                en: "A line on the screen",
                ja: "画面に一行表示"
            },
            "lyricsLineDesc": {
                ro: "Versul de acum, jos pe ecran. Click-urile trec prin el; dispare peste ecran complet și în gaming mode.",
                en: "The line sung now, at the foot of the screen. Clicks pass through it; it goes away under full screen and in game mode.",
                ja: "歌っている行を画面下に表示。クリックは透過し、全画面とゲームモードでは消えます。"
            },
            "lyLineOff": {
                ro: "Oprit",
                en: "Off",
                ja: "オフ"
            },
            "lyLineDesk": {
                ro: "Pe desktop",
                en: "On the desktop",
                ja: "デスクトップ"
            },
            "lyLineTop": {
                ro: "Peste ferestre",
                en: "Over windows",
                ja: "ウィンドウの上"
            },
            "lyricsSize": {
                ro: "Mărimea rândului",
                en: "The line's size",
                ja: "行の大きさ"
            },
            "lyricsSizeDesc": {
                ro: "Mărimea literelor pe ecran",
                en: "How large its letters are",
                ja: "文字の大きさ"
            },
            "lyricsShift": {
                ro: "Potrivire în timp",
                en: "Timing",
                ja: "タイミング"
            },
            "lyricsShiftDesc": {
                ro: "Dacă versurile vin prea devreme sau prea târziu, de exemplu pe căști Bluetooth",
                en: "If the words come too early or too late, on Bluetooth headphones for one",
                ja: "Bluetooth ヘッドホンなどで歌詞がずれるとき"
            },
            "lyHeard": {
                ro: "Subtitrări automate YouTube, pot greși",
                en: "Automatic YouTube captions, may be wrong",
                ja: "YouTube の自動字幕（誤りあり）"
            },
            "lySeen": {
                ro: "Citite de pe clip, pot avea greșeli",
                en: "Read off the video, may have mistakes",
                ja: "動画の文字を読み取り（誤りあり）"
            },
            "lyReading": {
                ro: "Citesc versurile scrise pe clip…",
                en: "Reading the words on the video…",
                ja: "動画の歌詞を読み取り中…"
            },
            "lyricsRead": {
                ro: "Citește versurile de pe clip",
                en: "Read the words on the video",
                ja: "動画の歌詞を読み取る"
            },
            "lyricsReadDesc": {
                ro: "Când lrclib nu are melodia sau o are pentru altă variantă: ia o copie mică a clipului, fără sunet, citește pe calculatorul tău ce scrie pe ea și o șterge. Are nevoie de yt-dlp, ffmpeg și tesseract; ține vreo jumătate de minut, o dată de melodie.",
                en: "When lrclib does not have the song, or has another cut of it: takes a small copy of the video, without sound, reads on your computer what is written on it and deletes it. Needs yt-dlp, ffmpeg and tesseract; takes about half a minute, once a song.",
                ja: "lrclib に曲がない、または別バージョンのとき：音なしの小さな動画を一時的に取得し、このパソコンで文字を読み取って削除します。yt-dlp、ffmpeg、tesseract が必要。1 曲につき一度、約 30 秒。"
            },
            "lySearch": {
                ro: "Caut versurile…",
                en: "Looking for the lyrics…",
                ja: "歌詞を検索中…"
            },
            "lyNone": {
                ro: "Nu am găsit versuri pentru melodia asta",
                en: "No lyrics found for this song",
                ja: "この曲の歌詞は見つかりません"
            },
            "lyInstrumental": {
                ro: "Instrumental",
                en: "Instrumental",
                ja: "インストゥルメンタル"
            },
            "lyOffline": {
                ro: "Serviciul de versuri nu răspunde",
                en: "The lyrics service does not answer",
                ja: "歌詞サービスに接続できません"
            },
            "lyRetry": {
                ro: "Încearcă din nou",
                en: "Try again",
                ja: "再試行"
            },
            "lyBrowser": {
                ro: "Titlurile din browser nu se caută",
                en: "Browser titles are not looked up",
                ja: "ブラウザのタイトルは検索しません"
            },
            "lyBrowserOn": {
                ro: "Permite și pentru browser",
                en: "Allow for the browser too",
                ja: "ブラウザも許可"
            },
            "lyPlain": {
                ro: "Fără sincronizare pentru înregistrarea asta",
                en: "Not timed for this recording",
                ja: "この音源には同期情報がありません"
            },
            "secLyrics": {
                ro: "Versuri",
                en: "Lyrics",
                ja: "歌詞"
            },
            "skyMoonDesc": {
                ro: "În faza ei adevărată de azi sau mereu o seceră",
                en: "In its true phase tonight, or always a crescent",
                ja: "今夜の本当の月齢、または常に三日月"
            },
            "moonReal": {
                ro: "Faza de azi",
                en: "Tonight's phase",
                ja: "今夜の月"
            },
            "moonCrescent": {
                ro: "Mereu seceră",
                en: "Always a crescent",
                ja: "常に三日月"
            },
            "skyMist": {
                ro: "Ceață dimineața",
                en: "Morning mist",
                ja: "朝霧"
            },
            "skyMistDesc": {
                ro: "Pe apă, în jurul răsăritului; mai deasă după o noapte umedă și fără vânt",
                en: "On the water round sunrise; thicker after a damp, still night",
                ja: "日の出の頃、水面に。湿って風のない夜の後は濃くなります"
            },
            "skyDays": {
                ro: "Zile speciale",
                en: "Special days",
                ja: "特別な日"
            },
            "skyDaysDesc": {
                ro: "Artificii de Anul Nou, luminițe de Crăciun, inimi pe 14 februarie, felinare pe 7 iulie, lilieci de Halloween",
                en: "Fireworks at New Year, lights at Christmas, hearts on 14 February, lanterns on 7 July, bats at Halloween",
                ja: "正月の花火、クリスマスの灯り、2月14日のハート、七夕の灯籠、ハロウィンのコウモリ"
            },
            "skyBirthday": {
                ro: "Ziua ta",
                en: "Your birthday",
                ja: "誕生日"
            },
            "skyBirthdayDesc": {
                ro: "Zi și lună, de exemplu 24.12. Atunci sunt artificii și felinare. Rămâne pe calculatorul tău.",
                en: "Day and month, 24.12 for one. That day has fireworks and lanterns. It stays on your computer.",
                ja: "日と月（例：24.12）。その日は花火と灯籠。このパソコンにだけ保存されます。"
            },
            "skyBirthdayBad": {
                ro: "Scrie ziua și luna așa: 24.12",
                en: "Write the day and the month like this: 24.12",
                ja: "日と月をこのように：24.12"
            },
            "skyDayTry": {
                ro: "Încearcă o zi specială",
                en: "Try a special day",
                ja: "特別な日を試す"
            },
            "skyDayTryDesc": {
                ro: "O arată 20 de secunde pe bară și pe doc",
                en: "Shows it on the bar and the dock for 20 seconds",
                ja: "バーとドックに20秒間表示します"
            },
            "day_midnight": {
                ro: "Anul Nou",
                en: "New Year",
                ja: "元日"
            },
            "day_christmas": {
                ro: "Crăciun",
                en: "Christmas",
                ja: "クリスマス"
            },
            "day_valentine": {
                ro: "14 februarie",
                en: "14 February",
                ja: "2月14日"
            },
            "day_tanabata": {
                ro: "7 iulie, felinare",
                en: "7 July, lanterns",
                ja: "七夕"
            },
            "day_halloween": {
                ro: "Halloween",
                en: "Halloween",
                ja: "ハロウィン"
            },
            "day_birthday": {
                ro: "Ziua ta",
                en: "Your birthday",
                ja: "誕生日"
            },
            "sunTimes": {
                ro: "Răsărit și apus",
                en: "Sunrise and sunset",
                ja: "日の出と日の入り"
            },
            "moon_new": {
                ro: "Lună nouă",
                en: "New moon",
                ja: "新月"
            },
            "moon_waxing": {
                ro: "Seceră în creștere",
                en: "Waxing crescent",
                ja: "三日月"
            },
            "moon_first": {
                ro: "Primul pătrar",
                en: "First quarter",
                ja: "上弦の月"
            },
            "moon_gibbous": {
                ro: "În creștere spre plină",
                en: "Waxing gibbous",
                ja: "十三夜頃の月"
            },
            "moon_full": {
                ro: "Lună plină",
                en: "Full moon",
                ja: "満月"
            },
            "moon_waning": {
                ro: "În descreștere",
                en: "Waning gibbous",
                ja: "更待月頃の月"
            },
            "moon_last": {
                ro: "Ultimul pătrar",
                en: "Last quarter",
                ja: "下弦の月"
            },
            "moon_old": {
                ro: "Seceră în descreștere",
                en: "Waning crescent",
                ja: "有明の月"
            },
            "importPreset": {
                ro: "Ia setările dintr-un fișier",
                en: "Take settings from a file",
                ja: "ファイルから読み込む"
            },
            "importPresetDesc": {
                ro: "Ce nu e în fișier rămâne cum ai acum",
                en: "What the file does not name stays as you have it",
                ja: "ファイルにない項目はそのままです"
            },
            "import": {
                ro: "Importă",
                en: "Import",
                ja: "読み込む"
            },
            "resetAll": {
                ro: "Resetează tot",
                en: "Reset everything",
                ja: "すべてリセット"
            },
            "resetAllDesc": {
                ro: "Revine la valorile implicite; întâi face o copie",
                en: "Back to the defaults, after making a copy",
                ja: "バックアップしてから初期値に戻します"
            },
            "mode_scene": {
                ro: "Undă tematică",
                en: "Themed wave",
                ja: "テーマ波形"
            },
            "wave_print": {
                ro: "Soare gravat",
                en: "Engraved sun",
                ja: "銅版の太陽"
            },
            "wave_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "wave_aurora": {
                ro: "Auroră",
                en: "Aurora",
                ja: "オーロラ"
            },
            "wave_ember": {
                ro: "Jar",
                en: "Ember",
                ja: "残り火"
            },
            "wave_astral": {
                ro: "Astral",
                en: "Astral",
                ja: "星界"
            },
            "barSky": {
                ro: "Cerul barei",
                en: "Bar sky",
                ja: "バーの夜空"
            },
            "barSkyDesc": {
                ro: "Stele și ceață vie în fundalul barei și în cioburi",
                en: "Stars and living mist in the bar and its shards",
                ja: "バーと結晶の中の星と霧"
            },
            "barJoin": {
                ro: "Peisaj legat de bară",
                en: "Landscape joined to the bar",
                ja: "風景をバーとつなぐ"
            },
            "barJoinDesc": {
                ro: "Marea, zăpada, vremea și gheața trec și pe sub ceas, spații de lucru și indicatori; oprit, fiecare stă la locul ei",
                en: "Sea, snow, weather and ice run on under the clock, workspaces and status; off, each keeps to its place",
                ja: "海、雪、天気、氷が時計やワークスペースの下まで続きます。オフにするとそれぞれの場所に留まります"
            },
            "barIce": {
                ro: "Gheața de pe bară",
                en: "Ice on the bar",
                ja: "バーの氷"
            },
            "barIceDesc": {
                ro: "Aurora care se mișcă pe muzică, țurțurii și cristalele",
                en: "The aurora that moves with the music, the icicles and the crystals",
                ja: "音楽に合わせて動くオーロラ、氷柱、結晶"
            },
            "barIceParts": {
                ro: "Ce are gheața",
                en: "What the ice has",
                ja: "氷の内容"
            },
            "barIcePartsDesc": {
                ro: "Pornește sau oprește fiecare parte",
                en: "Turn each part on or off",
                ja: "それぞれをオン・オフします"
            },
            "barIceSheet": {
                ro: "Auroră",
                en: "Aurora",
                ja: "オーロラ"
            },
            "barIcicles": {
                ro: "Țurțuri",
                en: "Icicles",
                ja: "氷柱"
            },
            "barCrystals": {
                ro: "Cristale",
                en: "Crystals",
                ja: "結晶"
            },
            "barEnds": {
                ro: "Cât de tare îngheață",
                en: "How hard it freezes",
                ja: "凍りぐあい"
            },
            "barEndsDesc": {
                ro: "Cât de mari și de vii sunt țurțurii, cristalele și gheața",
                en: "How large and how bright the icicles, crystals and ice are",
                ja: "氷柱、結晶、氷の大きさと鮮やかさ"
            },
            "secFrame": {
                ro: "Rama",
                en: "Frame",
                ja: "枠"
            },
            "frameMine": {
                ro: "Ramele tale",
                en: "Your frames",
                ja: "あなたの枠"
            },
            "frameClassic": {
                ro: "Clasic",
                en: "Classic",
                ja: "クラシック"
            },
            "frameTemplates": {
                ro: "Șabloane",
                en: "Templates",
                ja: "テンプレート"
            },
            "frameTemplatesDesc": {
                ro: "Un clic pe un șablon îl face rama ta, pe care o schimbi oricât. Rama clasică rămâne mereu neatinsă.",
                en: "Click a template to make it a frame of your own, then change it as much as you like. The classic frame always stays as it is.",
                ja: "テンプレートをクリックすると自分の枠になり、自由に変更できます。クラシックの枠は常にそのままです。"
            },
            "frameStyle": {
                ro: "Stilul",
                en: "Style",
                ja: "スタイル"
            },
            "frameStyleDesc": {
                ro: "Din ce e făcută rama",
                en: "What the frame is made of",
                ja: "枠の素材"
            },
            "frame_gilt": {
                ro: "Aur gravat",
                en: "Engraved gold",
                ja: "彫金"
            },
            "frame_frost": {
                ro: "Gheață",
                en: "Frost",
                ja: "霜"
            },
            "frame_ember": {
                ro: "Jar",
                en: "Ember",
                ja: "残り火"
            },
            "frame_aurora": {
                ro: "Auroră",
                en: "Aurora",
                ja: "オーロラ"
            },
            "frame_orbit": {
                ro: "Orbită",
                en: "Orbit",
                ja: "軌道"
            },
            "frame_blades": {
                ro: "Lame",
                en: "Blades",
                ja: "刃"
            },
            "frame_resonance": {
                ro: "Rezonanță",
                en: "Resonance",
                ja: "共鳴"
            },
            "frameBanner": {
                ro: "Forma bannerului",
                en: "Banner shape",
                ja: "バナーの形"
            },
            "frameBannerDesc": {
                ro: "Conturul imaginii mari",
                en: "The outline of the large picture",
                ja: "大きな画像の輪郭"
            },
            "banner_arch": {
                ro: "Arc",
                en: "Arch",
                ja: "アーチ"
            },
            "banner_round": {
                ro: "Rotunjit",
                en: "Rounded",
                ja: "角丸"
            },
            "banner_cut": {
                ro: "Tăiat",
                en: "Cut",
                ja: "角切り"
            },
            "banner_gate": {
                ro: "Poartă",
                en: "Gate",
                ja: "門"
            },
            "banner_shield": {
                ro: "Scut",
                en: "Shield",
                ja: "盾"
            },
            "frameAvatar": {
                ro: "Forma pozei de profil",
                en: "Portrait shape",
                ja: "アバターの形"
            },
            "frameAvatarDesc": {
                ro: "Conturul pozei de profil",
                en: "The outline of the profile picture",
                ja: "プロフィール画像の輪郭"
            },
            "avatar_circle": {
                ro: "Cerc",
                en: "Circle",
                ja: "円"
            },
            "avatar_diamond": {
                ro: "Romb",
                en: "Diamond",
                ja: "ひし形"
            },
            "avatar_hexagon": {
                ro: "Hexagon",
                en: "Hexagon",
                ja: "六角形"
            },
            "avatar_square": {
                ro: "Pătrat",
                en: "Square",
                ja: "四角"
            },
            "frameDeep": {
                ro: "Culoarea închisă",
                en: "Deep colour",
                ja: "濃い色"
            },
            "frameDeepDesc": {
                ro: "Umbrele și adâncimea ramei",
                en: "The frame's shadows and depth",
                ja: "枠の影と深み"
            },
            "frameLight": {
                ro: "Culoarea luminoasă",
                en: "Light colour",
                ja: "明るい色"
            },
            "frameLightDesc": {
                ro: "Marginile și luminile ramei",
                en: "The frame's edges and lights",
                ja: "枠の縁と光"
            },
            "frame_size": {
                ro: "Mărimea",
                en: "Size",
                ja: "大きさ"
            },
            "frame_sizeDesc": {
                ro: "Cât de mult iese rama în afară",
                en: "How far the frame reaches outward",
                ja: "枠が外へ広がる幅"
            },
            "frame_width": {
                ro: "Grosimea liniilor",
                en: "Line width",
                ja: "線の太さ"
            },
            "frame_widthDesc": {
                ro: "De la un fir subțire la o margine groasă",
                en: "From a thin thread to a heavy edge",
                ja: "細い糸から太い縁まで"
            },
            "frame_glow": {
                ro: "Strălucirea",
                en: "Glow",
                ja: "輝き"
            },
            "frame_glowDesc": {
                ro: "Lumina din jurul marginilor",
                en: "The light round the edges",
                ja: "縁のまわりの光"
            },
            "frame_gems": {
                ro: "Pietrele",
                en: "Stones",
                ja: "宝石"
            },
            "frame_gemsDesc": {
                ro: "Cele trei pietre fațetate; la 0 dispar",
                en: "The three faceted stones; none at 0",
                ja: "3つのカット石。0で消えます"
            },
            "frame_speed": {
                ro: "Viteza",
                en: "Speed",
                ja: "速さ"
            },
            "frame_speedDesc": {
                ro: "Cât de repede se mișcă totul pe ramă",
                en: "How fast everything on the frame moves",
                ja: "枠の動きの速さ"
            },
            "frameMusic": {
                ro: "Urmează muzica",
                en: "Follows the music",
                ja: "音楽に合わせる"
            },
            "frameMusicDesc": {
                ro: "Rama se aprinde pe bătăi cât cântă ceva",
                en: "The frame lights up on the beat while something plays",
                ja: "再生中、拍に合わせて枠が光る"
            },
            "avatarSize": {
                ro: "Mărimea pozei de profil",
                en: "Portrait size",
                ja: "アバターの大きさ"
            },
            "avatarSizeDesc": {
                ro: "Diametrul pozei de profil de pe banner",
                en: "The portrait's width over the banner",
                ja: "バナー上のアバターの幅"
            },
            "bannerFx": {
                ro: "Efect peste banner",
                en: "Banner effect",
                ja: "バナーの効果"
            },
            "bannerFxDesc": {
                ro: "Ce cade sau plutește peste imagine",
                en: "What falls or drifts over the picture",
                ja: "画像の上を舞うもの"
            },
            "veil_none": {
                ro: "Nimic",
                en: "None",
                ja: "なし"
            },
            "veil_snow": {
                ro: "Ninsoare",
                en: "Snow",
                ja: "雪"
            },
            "veil_embers": {
                ro: "Scântei",
                en: "Embers",
                ja: "火の粉"
            },
            "veil_stars": {
                ro: "Stele",
                en: "Stars",
                ja: "星"
            },
            "veil_rain": {
                ro: "Ploaie",
                en: "Rain",
                ja: "雨"
            },
            "veil_petals": {
                ro: "Petale",
                en: "Petals",
                ja: "花びら"
            },
            "veil_mist": {
                ro: "Ceață",
                en: "Mist",
                ja: "霧"
            },
            "bannerFxAmount": {
                ro: "Cât de mult",
                en: "How much",
                ja: "効果の量"
            },
            "bannerFxAmountDesc": {
                ro: "Desimea efectului de peste banner",
                en: "How dense the banner effect is",
                ja: "バナー効果の密度"
            },
            "bannerShade": {
                ro: "Umbra marginilor",
                en: "Shaded edges",
                ja: "縁の影"
            },
            "bannerShadeDesc": {
                ro: "Întunecă marginile bannerului",
                en: "Darkens the edges of the banner",
                ja: "バナーの縁を暗くする"
            },
            "shape_slant": {
                ro: "Înclinat",
                en: "Slant",
                ja: "斜め"
            },
            "shape_ticket": {
                ro: "Bilet",
                en: "Ticket",
                ja: "チケット"
            },
            "shape_crest": {
                ro: "Blazon",
                en: "Crest",
                ja: "紋章"
            },
            "fx_flame": {
                ro: "Flăcări",
                en: "Flames",
                ja: "炎"
            },
            "fx_flameDesc": {
                ro: "Focul urcă de pe marginea de sus",
                en: "Fire licks up from the top edge",
                ja: "上の縁から炎が上がる"
            },
            "fx_orbit": {
                ro: "Lumini pe contur",
                en: "Orbiting lights",
                ja: "周回する光"
            },
            "fx_orbitDesc": {
                ro: "Două lumini aleargă în jurul etichetei",
                en: "Two lights run round the tag",
                ja: "2つの光がタグを周回する"
            },
            "tagSize": {
                ro: "Mărimea",
                en: "Size",
                ja: "大きさ"
            },
            "tagSizeDesc": {
                ro: "Cât de mare e eticheta sub nume",
                en: "How large the tag is in your profile",
                ja: "プロフィールでのタグの大きさ"
            },
            "tagFont": {
                ro: "Fontul literelor",
                en: "The font",
                ja: "書体"
            },
            "tagFontDesc": {
                ro: "Fiecare e scris cu forma lui. Primele nouă vin cu shell-ul; restul sunt cele instalate la tine",
                en: "Each is written in itself. The first nine come with the shell; the rest are the ones you have installed",
                ja: "それぞれの書体で表示。最初の9つは付属、残りはインストール済みのもの"
            },
            "tagFontOwn": {
                ro: "Al shell-ului",
                en: "The shell's",
                ja: "シェルの書体"
            },
            "tagFontAll": {
                ro: "Fonturile din calculator",
                en: "Fonts on this computer",
                ja: "このPCのフォント"
            },
            "tagFontLess": {
                ro: "Ascunde lista",
                en: "Hide the list",
                ja: "一覧を隠す"
            },
            "tagFontFind": {
                ro: "Caută un font",
                en: "Find a font",
                ja: "フォントを検索"
            },
            "tagFontMore": {
                ro: "Mai multe",
                en: "More",
                ja: "もっと見る"
            },
            "tagWeight": {
                ro: "Grosimea literelor",
                en: "How heavy",
                ja: "太さ"
            },
            "tagWeightDesc": {
                ro: "Subțiri, obișnuite sau groase, drepte sau înclinate",
                en: "Light, usual or bold, upright or slanted",
                ja: "細い・標準・太い、斜体も"
            },
            "weight_light": {
                ro: "Subțiri",
                en: "Light",
                ja: "細い"
            },
            "weight_auto": {
                ro: "Obișnuite",
                en: "Usual",
                ja: "標準"
            },
            "weight_bold": {
                ro: "Groase",
                en: "Bold",
                ja: "太い"
            },
            "tagItalic": {
                ro: "Înclinate",
                en: "Slanted",
                ja: "斜体"
            },
            "tagSpread": {
                ro: "Distanța dintre litere",
                en: "Space between letters",
                ja: "文字の間隔"
            },
            "tagSpreadDesc": {
                ro: "Cât de depărtate stau",
                en: "How far apart they stand",
                ja: "文字同士の離れ具合"
            },
            "fx_koi": {
                ro: "Pești koi",
                en: "Koi fish",
                ja: "錦鯉"
            },
            "fx_koiDesc": {
                ro: "Doi pești înoată de la un capăt la altul",
                en: "Two fish swim from end to end",
                ja: "二匹の鯉が端から端へ泳ぎます"
            },
            "fx_lantern": {
                ro: "Lampioane",
                en: "Lanterns",
                ja: "提灯"
            },
            "fx_lanternDesc": {
                ro: "Atârnă sub etichetă și se leagănă",
                en: "Hang under the tag and sway",
                ja: "タグの下で揺れる提灯"
            },
            "fx_rain": {
                ro: "Ploaie",
                en: "Rain",
                ja: "雨"
            },
            "fx_rainDesc": {
                ro: "Cade înăuntru și stropește marginea",
                en: "Falls inside and splashes on the edge",
                ja: "中に降り、縁ではねます"
            },
            "fx_crystal": {
                ro: "Cristale",
                en: "Crystals",
                ja: "氷晶"
            },
            "fx_crystalDesc": {
                ro: "Cresc la colțuri și prind lumina",
                en: "Grow at the corners and catch the light",
                ja: "角に育ち、光を受けます"
            },
            "fx_bolt": {
                ro: "Fulger",
                en: "Lightning",
                ja: "稲妻"
            },
            "fx_boltDesc": {
                ro: "Trece prin etichetă la câteva secunde",
                en: "Runs through the tag every few seconds",
                ja: "数秒ごとにタグを走ります"
            },
            "fx_rockets": {
                ro: "Artificii",
                en: "Fireworks",
                ja: "花火"
            },
            "fx_rocketsDesc": {
                ro: "Urcă, se deschid și cad scântei",
                en: "Rise, open and fall as sparks",
                ja: "上がって開き、火の粉が散ります"
            },
            "fx_tint": {
                ro: "Culori curgătoare",
                en: "Running colours",
                ja: "流れる色"
            },
            "fx_tintDesc": {
                ro: "O culoare trece prin litere",
                en: "A colour runs through the letters",
                ja: "色が文字を流れます"
            },
            "fx_neon": {
                ro: "Neon",
                en: "Neon",
                ja: "ネオン"
            },
            "fx_neonDesc": {
                ro: "Litere luminoase; uneori una pâlpâie",
                en: "Letters of light; now and then one flickers",
                ja: "光る文字。時々ひとつ瞬きます"
            },
            "fx_typing": {
                ro: "Mașină de scris",
                en: "Typing",
                ja: "タイプ"
            },
            "fx_typingDesc": {
                ro: "Textul se scrie literă cu literă",
                en: "The words are written letter by letter",
                ja: "一文字ずつ書かれます"
            },
            "fx_hop": {
                ro: "Săritură",
                en: "Hop",
                ja: "ジャンプ"
            },
            "fx_hopDesc": {
                ro: "Literele sar pe rând",
                en: "The letters jump one by one",
                ja: "文字が順に跳ねます"
            },
            "tagInk": {
                ro: "Textul",
                en: "Lettering",
                ja: "文字"
            },
            "tagInkDesc": {
                ro: "Majuscule și culoarea literelor",
                en: "Capitals and the colour of the letters",
                ja: "大文字と文字の色"
            },
            "tagCaps": {
                ro: "MAJUSCULE",
                en: "CAPITALS",
                ja: "大文字"
            },
            "tagInkWhite": {
                ro: "Alb",
                en: "White",
                ja: "白"
            },
            "tagExtra": {
                ro: "Arată și",
                en: "Also show",
                ja: "一緒に表示"
            },
            "tagExtraDesc": {
                ro: "Până la patru etichete lângă cea aleasă",
                en: "Up to four more tags beside the one in use",
                ja: "選択中のタグの横に最大4つ"
            },
            "ribbonLook": {
                ro: "Panglica de sub poză",
                en: "The ribbon under the portrait",
                ja: "アバター下のリボン"
            },
            "frameLive": {
                ro: "RAMA TA, PE VIU",
                en: "YOUR FRAME, LIVE",
                ja: "あなたの枠・ライブ"
            },
            "frameDelete": {
                ro: "Șterge rama",
                en: "Delete the frame",
                ja: "枠を削除"
            },
            "secEdition": {
                ro: "Ediția",
                en: "Edition",
                ja: "版"
            },
            "edition_sparkfrost": {
                ro: "SparkFrost",
                en: "SparkFrost",
                ja: "SparkFrost"
            },
            "edition_sparkfrostDesc": {
                ro: "Gheață, aur și stele; revii exact la ce aveai",
                en: "Ice, gold and stars; brings back exactly what you had",
                ja: "氷と金と星。以前の設定に戻します"
            },
            "edition_ryoku": {
                ro: "Ediția Ryoku",
                en: "Ryoku edition",
                ja: "Ryoku 版"
            },
            "edition_ryokuDesc": {
                ro: "Gravură pe negru, soarele Hyperion și semnul lui, pentru Ryoku Linux",
                en: "Engraved on black, Hyperion's sun and its own sign, for Ryoku Linux",
                ja: "黒に彫られた線、ヒュペリオンの太陽、そして力。Ryoku Linux のために"
            },
            "sky": {
                ro: "Cerul",
                en: "Sky",
                ja: "空"
            },
            "skyDesc": {
                ro: "Ziua soarele, noaptea luna, după răsăritul și apusul din orașul tău",
                en: "The sun by day, the moon by night, at your city's sunrise and sunset",
                ja: "昼は太陽、夜は月。お住まいの街の日の出と日の入りに合わせます"
            },
            "skyAuto": {
                ro: "După oră",
                en: "By the hour",
                ja: "時刻に合わせる"
            },
            "skySun": {
                ro: "Soare",
                en: "Sun",
                ja: "太陽"
            },
            "skyMoon": {
                ro: "Lună",
                en: "Moon",
                ja: "月"
            },
            "skyShow": {
                ro: "O zi întreagă",
                en: "A whole day",
                ja: "一日を見る"
            },
            "skyShowDesc": {
                ro: "Arată în bară o zi și o noapte, în 20 de secunde",
                en: "Plays a day and a night in the bar, in 20 seconds",
                ja: "昼と夜を20秒でバーに映します"
            },
            "skyPlay": {
                ro: "Arată",
                en: "Play",
                ja: "再生"
            },
            "skyWeather": {
                ro: "Vremea pe cer",
                en: "Weather in the sky",
                ja: "空の天気"
            },
            "skyWeatherDesc": {
                ro: "Nori, ploaie, furtună, ninsoare sau ceață, ca afară",
                en: "Clouds, rain, storm, snow or fog, as it is outside",
                ja: "外の天気に合わせて雲・雨・嵐・雪・霧を描きます"
            },
            "skyTry": {
                ro: "Încearcă o vreme",
                en: "Try a weather",
                ja: "天気を試す"
            },
            "skyTryDesc": {
                ro: "O arată 15 secunde, apoi revine la cea de afară",
                en: "Shows it for 15 seconds, then goes back to the real one",
                ja: "15秒間表示し、実際の天気に戻ります"
            },
            "gameSky": {
                ro: "Cerul se mișcă în joc",
                en: "The sky moves in games",
                ja: "ゲーム中も空を動かす"
            },
            "gameSkyDesc": {
                ro: "Soarele, luna, norii și zăpada merg mai departe; ploaia dispare",
                en: "Sun, moon, clouds and snow go on; rain disappears",
                ja: "太陽・月・雲・雪は動き続けます。雨は消えます"
            },
            "langAuto": {
                ro: "Automat",
                en: "Automatic",
                ja: "自動"
            },
            "statSize": {
                ro: "Mărimea citirilor",
                en: "Size of the readings",
                ja: "数値の大きさ"
            },
            "statSizeDesc": {
                ro: "Procesor, memorie, placă video, discuri, rețea; mai mici, încap mai multe",
                en: "Processor, memory, graphics, drives, network; smaller, more of them fit",
                ja: "CPU・メモリ・GPU・ドライブ・通信。小さくすると多く入ります"
            },
            "statusSize": {
                ro: "Mărimea pictogramelor",
                en: "Size of the icons",
                ja: "アイコンの大きさ"
            },
            "statusSizeDesc": {
                ro: "Melodia, volumul, rețeaua, clopoțelul și centrul de control",
                en: "The song, volume, network, bell and control center",
                ja: "曲名・音量・ネットワーク・通知・コントロールセンター"
            },
            "skyFill": {
                ro: "Peisaj prelungit",
                en: "Wide landscape",
                ja: "風景を広げる"
            },
            "skyFillDesc": {
                ro: "Umple tot locul liber din bară; oprit, e la fel de lat de ambele părți ale ceasului",
                en: "Fills all the free room in the bar; off, it is as wide on both sides of the clock",
                ja: "バーの空きをすべて使います。オフにすると時計の両側が同じ幅になります"
            },
            "skySeason": {
                ro: "Anotimpul",
                en: "Season",
                ja: "季節"
            },
            "skySeasonDesc": {
                ro: "Automat urmează calendarul: flori de cireș, vară, arțar roșu, zăpadă",
                en: "Automatic follows the calendar: cherry blossom, summer, red maple, snow",
                ja: "自動は暦に合わせます：桜・夏・紅葉・雪"
            },
            "seasonAuto": {
                ro: "Automat",
                en: "Automatic",
                ja: "自動"
            },
            "seasonSpring": {
                ro: "Primăvară",
                en: "Spring",
                ja: "春"
            },
            "seasonSummer": {
                ro: "Vară",
                en: "Summer",
                ja: "夏"
            },
            "seasonAutumn": {
                ro: "Toamnă",
                en: "Autumn",
                ja: "秋"
            },
            "seasonWinter": {
                ro: "Iarnă",
                en: "Winter",
                ja: "冬"
            },
            "yearShow": {
                ro: "Un an întreg",
                en: "A whole year",
                ja: "一年を見る"
            },
            "yearShowDesc": {
                ro: "Trece prin cele patru anotimpuri în 28 de secunde",
                en: "Goes through the four seasons in 28 seconds",
                ja: "四季を28秒で巡ります"
            },
            "skySize": {
                ro: "Mărimea desenelor",
                en: "Size of the drawings",
                ja: "絵の大きさ"
            },
            "skySizeDesc": {
                ro: "Creanga, frunzele, norii, soarele și luna",
                en: "The branch, leaves, clouds, sun and moon",
                ja: "枝・葉・雲・太陽・月"
            },
            "barTitle": {
                ro: "Titlul ferestrei",
                en: "Window title",
                ja: "ウィンドウのタイトル"
            },
            "barTitleDesc": {
                ro: "Numele ferestrei din față, lângă spațiile de lucru",
                en: "The name of the window in front, beside the workspaces",
                ja: "前面のウィンドウ名をワークスペースの横に表示します"
            },
            "skyScene": {
                ro: "Fuji și torii",
                en: "Fuji and torii",
                ja: "富士山と鳥居"
            },
            "skySceneDesc": {
                ro: "Muntele în zare și poarta roșie de lângă ceas, când e loc",
                en: "The mountain far off and the red gate by the clock, where there is room",
                ja: "遠くの富士山と時計のそばの赤い鳥居。空きがある時に表示します"
            },
            "skyBranch": {
                ro: "Culoarea crengilor",
                en: "Colour of the branches",
                ja: "枝の色"
            },
            "skyBranchDesc": {
                ro: "Ale temei, sau apropiate de culorile fundalului",
                en: "The theme's, or close to the wallpaper's colours",
                ja: "テーマの色、または壁紙に近い色"
            },
            "branchTheme": {
                ro: "Temă",
                en: "Theme",
                ja: "テーマ"
            },
            "branchWall": {
                ro: "Fundal",
                en: "Wallpaper",
                ja: "壁紙"
            },
            "findTitle": {
                ro: "Caută o setare",
                en: "Search settings",
                ja: "設定を検索"
            },
            "findEnd": {
                ro: "Închide căutarea",
                en: "Close the search",
                ja: "検索を閉じる"
            },
            "findHint": {
                ro: "Scrie ce cauți, cu sau fără diacritice, sau alege o etichetă. Setările găsite se schimbă direct de aici",
                en: "Type what you are looking for, or pick a tag. What is found can be changed right here",
                ja: "探したい言葉を入力するか、タグを選んでください。見つかった設定はここで変更できます"
            },
            "findNone": {
                ro: "Nicio setare nu se potrivește. Încearcă un cuvânt mai scurt sau altă etichetă",
                en: "No setting matches. Try a shorter word or another tag",
                ja: "一致する設定がありません。短い言葉か別のタグをお試しください"
            },
            "findHidden": {
                ro: "Setarea există, dar nu se aplică la stilul sau modul de acum",
                en: "The setting exists, but does not apply to the current style or mode",
                ja: "設定はありますが、現在のスタイルやモードでは使えません"
            },
            "tag_visual": {
                ro: "Vizual",
                en: "Visual",
                ja: "見た目"
            },
            "tag_color": {
                ro: "Culori",
                en: "Colours",
                ja: "色"
            },
            "tag_motion": {
                ro: "Animații",
                en: "Motion",
                ja: "アニメーション"
            },
            "tag_sky": {
                ro: "Cer și vreme",
                en: "Sky and weather",
                ja: "空と天気"
            },
            "tag_sound": {
                ro: "Sunet",
                en: "Sound",
                ja: "サウンド"
            },
            "tag_info": {
                ro: "Citiri și ceas",
                en: "Readings and clock",
                ja: "数値と時計"
            },
            "tag_spaces": {
                ro: "Spații de lucru",
                en: "Workspaces",
                ja: "ワークスペース"
            },
            "tag_profile": {
                ro: "Profil",
                en: "Profile",
                ja: "プロフィール"
            },
            "tag_game": {
                ro: "Jocuri",
                en: "Games",
                ja: "ゲーム"
            },
            "tag_text": {
                ro: "Text și limbă",
                en: "Text and language",
                ja: "文字と言語"
            },
            "tag_perf": {
                ro: "Consum",
                en: "Performance",
                ja: "負荷"
            },
            "tag_system": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "secMiddle": {
                ro: "Mijloc și muzică",
                en: "Middle and music",
                ja: "中央と音楽"
            },
            "middle": {
                ro: "Ce apare la muzică",
                en: "What music does",
                ja: "音楽で現れるもの"
            },
            "middleDesc": {
                ro: "Alege din imagini ce trăiește între grupurile barei",
                en: "Pick from the pictures what lives between the bar's groups",
                ja: "バーの間に現れるものを絵から選びます"
            },
            "middle_stars": {
                ro: "Stele pe sunet",
                en: "Stars that hear",
                ja: "音に動く星"
            },
            "middle_waves": {
                ro: "Unde Wuthering Waves",
                en: "Wuthering Waves",
                ja: "鳴潮の波"
            },
            "middle_ice": {
                ro: "Gheață și frig",
                en: "Ice and frost",
                ja: "氷と霜"
            },
            "middle_land": {
                ro: "Peisajul Ryoku",
                en: "Ryoku landscape",
                ja: "力の風景"
            },
            "starMode": {
                ro: "Felul stelelor",
                en: "Kind of stars",
                ja: "星の種類"
            },
            "starModeDesc": {
                ro: "Toate se mișcă pe sunet",
                en: "All of them move to the sound",
                ja: "どれも音に合わせて動きます"
            },
            "waveLook": {
                ro: "Felul undei",
                en: "Kind of wave",
                ja: "波の種類"
            },
            "waveLookDesc": {
                ro: "Forma undei cât cântă ceva",
                en: "The shape of the wave while something plays",
                ja: "再生中の波の形"
            },
            "wave_tacet": {
                ro: "Rezonanță",
                en: "Resonance",
                ja: "共鳴"
            },
            "waveColor": {
                ro: "Culoarea",
                en: "Colour",
                ja: "色"
            },
            "waveColorDesc": {
                ro: "A temei sau una a ta",
                en: "The theme's, or one of your own",
                ja: "テーマの色か、自分の色"
            },
            "waveSize": {
                ro: "Înălțimea",
                en: "Height",
                ja: "高さ"
            },
            "waveSizeDesc": {
                ro: "Cât loc ocupă în bară",
                en: "How much of the bar it takes",
                ja: "バーに占める高さ"
            },
            "iceCold": {
                ro: "Reacționează la frig",
                en: "Reacts to the cold",
                ja: "寒さに反応"
            },
            "iceColdDesc": {
                ro: "Sub 6 grade afară cresc cristale și țurțuri, și fără muzică",
                en: "Below 6 °C outside crystals and icicles grow, even without music",
                ja: "外が6℃を下回ると、音楽がなくても氷が育ちます"
            },
            "barScene": {
                ro: "Când e liniște",
                en: "When it is quiet",
                ja: "静かなとき"
            },
            "barSceneDesc": {
                ro: "Ce rămâne în bară când nu cântă nimic",
                en: "What stays on the bar when nothing plays",
                ja: "何も再生していないときに残るもの"
            },
            "scene_auto": {
                ro: "Peisajul",
                en: "Landscape",
                ja: "風景"
            },
            "scene_sound": {
                ro: "Doar efectul",
                en: "The effect alone",
                ja: "効果のみ"
            },
            "scene_both": {
                ro: "Amândouă mereu",
                en: "Always both",
                ja: "常に両方"
            },
            "hue_theme": {
                ro: "A temei",
                en: "The theme's",
                ja: "テーマ"
            },
            "hue_gold": {
                ro: "Auriu",
                en: "Gold",
                ja: "金"
            },
            "hue_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "hue_jade": {
                ro: "Jad",
                en: "Jade",
                ja: "翡翠"
            },
            "hue_violet": {
                ro: "Violet",
                en: "Violet",
                ja: "紫"
            },
            "hue_rose": {
                ro: "Roz",
                en: "Rose",
                ja: "桃"
            },
            "hue_red": {
                ro: "Roșu",
                en: "Red",
                ja: "赤"
            },
            "hue_white": {
                ro: "Alb",
                en: "White",
                ja: "白"
            },
            "styleEngraved": {
                ro: "Gravură",
                en: "Engraved",
                ja: "彫刻"
            },
            "styleEngravedDesc": {
                ro: "O mare gravată, cu soare ziua și lună noaptea",
                en: "An engraved sea, the sun by day and the moon by night",
                ja: "彫られた海と、時刻どおりに昇る太陽"
            },
            "acc_sun": {
                ro: "Soare",
                en: "Sun",
                ja: "太陽"
            },
            "tone_sun": {
                ro: "Soare",
                en: "Sun",
                ja: "太陽"
            },
            "tone_bone": {
                ro: "Os",
                en: "Bone",
                ja: "骨"
            },
            "frame_burin": {
                ro: "Gravură",
                en: "Engraved",
                ja: "彫刻"
            },
            "banner_plate": {
                ro: "Placă",
                en: "Plate",
                ja: "版"
            },
            "veil_engrave": {
                ro: "Gravură vie",
                en: "Living engraving",
                ja: "生きた彫刻"
            },
            "mode_stardust": {
                ro: "Praf de stele",
                en: "Stardust",
                ja: "星屑"
            },
            "mode_wave": {
                ro: "Undă-semnătură",
                en: "Signature wave",
                ja: "シグネチャー波形"
            },
            "mode_constellation": {
                ro: "Constelație",
                en: "Constellation",
                ja: "星座"
            },
            "mode_rings": {
                ro: "Inele",
                en: "Rings",
                ja: "波紋"
            },
            "mode_rays": {
                ro: "Raze de lumină",
                en: "Light rays",
                ja: "光の筋"
            },
            "mode_crystals": {
                ro: "Cristale",
                en: "Crystals",
                ja: "結晶"
            },
            "mode_spectrum": {
                ro: "Spectru",
                en: "Spectrum",
                ja: "スペクトラム"
            },
            "mode_off": {
                ro: "Oprit",
                en: "Off",
                ja: "オフ"
            },
            "ambience": {
                ro: "Viață în repaus",
                en: "Life at rest",
                ja: "静止時の動き"
            },
            "ambienceDesc": {
                ro: "Cât se mișcă stelele și praful când nu cântă nimic",
                en: "How much the stars and dust move when nothing plays",
                ja: "音楽がないときの星と星屑の動き"
            },
            "lightSweep": {
                ro: "Rază prin sticlă",
                en: "Light through the glass",
                ja: "ガラスを横切る光"
            },
            "lightSweepDesc": {
                ro: "Din când în când o rază de lumină trece prin cristale",
                en: "Now and then a ray of light crosses the crystals",
                ja: "ときどき光が結晶を横切ります"
            },
            "font": {
                ro: "Font",
                en: "Font",
                ja: "フォント"
            },
            "fontDesc": {
                ro: "Orice font instalat. Gol înseamnă Noto Sans",
                en: "Any installed font. Empty means Noto Sans",
                ja: "インストール済みの任意のフォント。空欄なら Noto Sans"
            },
            "wsNumbers": {
                ro: "Numere sub stele",
                en: "Numbers under the stars",
                ja: "星の下に番号"
            },
            "wsNumbersDesc": {
                ro: "Numărul fiecărui spațiu de lucru sub steaua lui",
                en: "Each workspace number under its star",
                ja: "各ワークスペース番号を星の下に表示"
            },
            "reset": {
                ro: "Resetează",
                en: "Reset",
                ja: "リセット"
            },
            "position": {
                ro: "Poziția în melodie",
                en: "Position in the song",
                ja: "曲の再生位置"
            },
            "program": {
                ro: "Program",
                en: "Program",
                ja: "プログラム"
            },
            "programs": {
                ro: "Programe",
                en: "Programs",
                ja: "プログラム"
            },
            "output": {
                ro: "Ieșire",
                en: "Output",
                ja: "出力"
            },
            "input": {
                ro: "Intrare",
                en: "Input",
                ja: "入力"
            },
            "followDefault": {
                ro: "Implicit",
                en: "Default",
                ja: "既定"
            },
            "defaultDevice": {
                ro: "implicit",
                en: "default",
                ja: "既定"
            },
            "playsOn": {
                ro: "Cântă pe",
                en: "Plays on",
                ja: "出力先"
            },
            "noPrograms": {
                ro: "Niciun program nu redă sunet acum",
                en: "No program is playing sound right now",
                ja: "音を再生中のプログラムはありません"
            },
            "shuffle": {
                ro: "Amestecă",
                en: "Shuffle",
                ja: "シャッフル"
            },
            "repeat": {
                ro: "Repetă",
                en: "Repeat",
                ja: "リピート"
            },
            "sound": {
                ro: "Sunet",
                en: "Sound",
                ja: "サウンド"
            },
            "playback": {
                ro: "Redare",
                en: "Playback",
                ja: "再生"
            },
            "mixer": {
                ro: "Mixaj",
                en: "Mixer",
                ja: "ミキサー"
            },
            "toggles": {
                ro: "Comutatoare",
                en: "Toggles",
                ja: "切り替え"
            },
            "eqOnSystem": {
                ro: "Se aplică pe tot sistemul; din Mixaj poți scoate un program de sub el",
                en: "Applies to the whole system; take a program out of it from the Mixer",
                ja: "システム全体に適用。ミキサーで個別のプログラムを外せます"
            },
            "eqOffNote": {
                ro: "Oprit: sunetul trece neschimbat",
                en: "Off: sound passes through unchanged",
                ja: "オフ：音はそのまま出力されます"
            },
            "presets": {
                ro: "Presetări",
                en: "Presets",
                ja: "プリセット"
            },
            "players": {
                ro: "Playere",
                en: "Players",
                ja: "プレーヤー"
            },
            "nothingPlayingHint": {
                ro: "Pornește muzica într-un player și apare aici",
                en: "Start music in any player and it shows up here",
                ja: "プレーヤーで音楽を再生するとここに表示されます"
            },
            "mixerDesc": {
                ro: "Volumul fiecărui program și dispozitivul pe care cântă",
                en: "Each program's volume and the device it plays on",
                ja: "プログラムごとの音量と出力先"
            },
            "open": {
                ro: "Deschide",
                en: "Open",
                ja: "開く"
            },
            "bringToFront": {
                ro: "Adu fereastra în față",
                en: "Bring the window to the front",
                ja: "ウィンドウを前面に表示"
            },
            "pickArt": {
                ro: "Alege o imagine sau un GIF pentru program (click dreapta o șterge)",
                en: "Pick a picture or GIF for this program (right click removes it)",
                ja: "このプログラムの画像やGIFを選ぶ（右クリックで削除）"
            },
            "programArt": {
                ro: "Imaginile programelor",
                en: "Programs' pictures",
                ja: "プログラムの画像"
            },
            "programArtDesc": {
                ro: "În Mixaj, un click pe miniatura unui program fără poză îi alege o imagine sau un GIF",
                en: "In the Mixer, click the thumbnail of a program with no picture to give it a picture or GIF",
                ja: "ミキサーで画像のないプログラムのサムネイルをクリックすると画像やGIFを設定できます"
            },
            "clearAllArt": {
                ro: "Șterge-le",
                en: "Remove them",
                ja: "すべて削除"
            },
            "eq_shooter": {
                ro: "Shootere",
                en: "Shooters",
                ja: "シューター"
            },
            "eq_moba": {
                ro: "MOBA",
                en: "MOBA",
                ja: "MOBA"
            },
            "eq_rpg": {
                ro: "RPG / lume deschisă",
                en: "RPG / open world",
                ja: "RPG・オープンワールド"
            },
            "eq_racing": {
                ro: "Curse",
                en: "Racing",
                ja: "レース"
            },
            "eq_horror": {
                ro: "Horror",
                en: "Horror",
                ja: "ホラー"
            },
            "eq_fighting": {
                ro: "Luptă",
                en: "Fighting",
                ja: "格闘"
            },
            "eq_rhythm": {
                ro: "Ritm",
                en: "Rhythm",
                ja: "リズム"
            },
            "eq_mmo": {
                ro: "MMO",
                en: "MMO",
                ja: "MMO"
            },
            "eq_strategy": {
                ro: "Strategie",
                en: "Strategy",
                ja: "ストラテジー"
            },
            "eq_survival": {
                ro: "Supraviețuire",
                en: "Survival",
                ja: "サバイバル"
            },
            "eq_voice": {
                ro: "Voce / chat",
                en: "Voice / chat",
                ja: "ボイス・チャット"
            },
            "eq_custom": {
                ro: "Personalizat",
                en: "Custom",
                ja: "カスタム"
            },
            "presetsMusic": {
                ro: "Muzică",
                en: "Music",
                ja: "音楽"
            },
            "presetsGames": {
                ro: "Jocuri",
                en: "Games",
                ja: "ゲーム"
            },
            "resetCustom": {
                ro: "Resetează",
                en: "Reset",
                ja: "リセット"
            },
            "customHint": {
                ro: "Mută o bară și curba devine a ta",
                en: "Move a band and the curve becomes yours",
                ja: "バンドを動かすと自分のカーブになります"
            },
            "game": {
                ro: "Joc",
                en: "Game",
                ja: "ゲーム"
            },
            "nothingRunning": {
                ro: "Nimic nu rulează",
                en: "Nothing running",
                ja: "何も実行されていません"
            },
            "nothingRunningHint": {
                ro: "Pornește un joc sau muzica și apare aici",
                en: "Start a game or music and it shows here",
                ja: "ゲームか音楽を始めるとここに表示されます"
            },
            "unknownKind": {
                ro: "Tip necunoscut: alege-l mai jos",
                en: "Unknown kind: pick it below",
                ja: "種類不明：下で選んでください"
            },
            "gameKind": {
                ro: "Tip",
                en: "Kind",
                ja: "種類"
            },
            "recommended": {
                ro: "Recomandat",
                en: "Recommended",
                ja: "おすすめ"
            },
            "headroom": {
                ro: "Rezervă",
                en: "Headroom",
                ja: "ヘッドルーム"
            },
            "equalLoud": {
                ro: "tărie egală",
                en: "equal loudness",
                ja: "音量そろえ"
            },
            "eqSubBass": {
                ro: "sub-bas",
                en: "sub-bass",
                ja: "サブベース"
            },
            "eqAir": {
                ro: "aer",
                en: "air",
                ja: "エア"
            },
            "eqHarsh": {
                ro: "Peste +4 dB la 2–5 kHz, unde urechea e cea mai sensibilă: ai grijă la volum",
                en: "Over +4 dB at 2–5 kHz, where the ear is most sensitive: mind the volume",
                ja: "2–5 kHz が +4 dB を超えています。耳が最も敏感な帯域なので音量に注意"
            },
            "secBackdrop": {
                ro: "Fundal",
                en: "Background",
                ja: "背景"
            },
            "wallMotion": {
                ro: "Fundal animat",
                en: "Moving wallpaper",
                ja: "動く壁紙"
            },
            "wallMotionDesc": {
                ro: "SparkFrost desenează singur fundalul: un GIF sau un WebP animat. Stă pe loc în modul joc și cât o fereastră e pe tot ecranul. Oprit, fundalul e al programului tău de wallpaper.",
                en: "SparkFrost draws the wallpaper itself: a GIF or animated WebP. It stands still in game mode and while a window is full screen. Off, your wallpaper tool keeps the desktop.",
                ja: "SparkFrost が壁紙を描きます（GIF・アニメWebP）。ゲームモード中と全画面表示中は止まります。オフなら壁紙ツールのまま。"
            },
            "wallMotionPath": {
                ro: "Imaginea fundalului",
                en: "Wallpaper picture",
                ja: "壁紙の画像"
            },
            "wallMotionPathDesc": {
                ro: "Culoarea de accent „din wallpaper” se ia din primul cadru.",
                en: "The “from wallpaper” accent comes from its first frame.",
                ja: "「壁紙から」のアクセントは最初のフレームから取ります。"
            },
            "pickGif": {
                ro: "Alege un GIF",
                en: "Pick a GIF",
                ja: "GIFを選ぶ"
            },
            "wallMotionFit": {
                ro: "Încadrare",
                en: "Fit",
                ja: "表示"
            },
            "fitCover": {
                ro: "Umple",
                en: "Fill",
                ja: "全面"
            },
            "fitContain": {
                ro: "Întreg",
                en: "Whole",
                ja: "全体"
            },
            "panelArt": {
                ro: "Imagine pe panouri",
                en: "Picture on the panels",
                ja: "パネルの画像"
            },
            "panelArtDesc": {
                ro: "O imagine sau un GIF pe sticla panourilor, sub conținut. Se mișcă doar cât panoul e deschis.",
                en: "A picture or GIF on the panels' glass, under their contents. It moves only while the panel is open.",
                ja: "パネルのガラスに、内容の下に画像やGIF。開いている間だけ動きます。"
            },
            "none": {
                ro: "Niciuna",
                en: "None",
                ja: "なし"
            },
            "remove": {
                ro: "Scoate",
                en: "Remove",
                ja: "外す"
            },
            "panelArtOpacity": {
                ro: "Cât se vede imaginea",
                en: "Picture strength",
                ja: "画像の濃さ"
            },
            "panelArtOpacityDesc": {
                ro: "Mai puțin lasă textul mai ușor de citit.",
                en: "Less keeps the text easier to read.",
                ja: "低いほど文字が読みやすくなります。"
            },
            "secOutput": {
                ro: "Căști și boxe",
                en: "Headphones and speakers",
                ja: "ヘッドホンとスピーカー"
            },
            "eqLayer": {
                ro: "Corecție pentru ieșire",
                en: "Output correction",
                ja: "出力の補正"
            },
            "noDevice": {
                ro: "Nicio ieșire",
                en: "No output",
                ja: "出力なし"
            },
            "eqLayerChosen": {
                ro: "aleasă de tine pentru ieșirea asta",
                en: "your choice for this output",
                ja: "この出力用に選択済み"
            },
            "eqLayerAuto": {
                ro: "după nume:",
                en: "from its name:",
                ja: "名前から："
            },
            "layer_auto": {
                ro: "Automat",
                en: "Automatic",
                ja: "自動"
            },
            "layer_off": {
                ro: "Fără",
                en: "None",
                ja: "なし"
            },
            "layer_headphones": {
                ro: "Căști",
                en: "Headphones",
                ja: "ヘッドホン"
            },
            "layer_nova7": {
                ro: "Nova 7",
                en: "Nova 7",
                ja: "Nova 7"
            },
            "layer_speakers": {
                ro: "Boxe",
                en: "Speakers",
                ja: "スピーカー"
            },
            "eqNovaFix": {
                ro: "Corecția de bază pentru Nova 7",
                en: "Base correction for the Nova 7",
                ja: "Nova 7 の基本補正"
            },
            "eqNovaFixDesc": {
                ro: "Jumătate din corecția AutoEq, sub orice presetare: mai puțin bas la 125 Hz, umple gaurile de la 250–400 Hz și 4 kHz. O estimare: verific-o după ureche. Egalizatorul din căști rămâne pe Flat.",
                en: "Half of AutoEq's correction under every preset: less bass at 125 Hz, the dips at 250–400 Hz and 4 kHz filled. An estimate: check it by ear. Keep the headset's own EQ on Flat.",
                ja: "全プリセットの下に AutoEq 補正の半分。推定値なので耳で確認を。ヘッドセット側のEQはFlatのまま。"
            },
            "eqDeskDip": {
                ro: "Boxe pe birou",
                en: "Speakers on a desk",
                ja: "机の上のスピーカー"
            },
            "eqDeskDipDesc": {
                ro: "−2 dB la 125 și 250 Hz, pentru basul în plus pe care îl adaugă biroul.",
                en: "−2 dB at 125 and 250 Hz, for the extra bass a desk adds.",
                ja: "机が足す低音のため125・250 Hzを−2 dB。"
            },
            "eqLoudness": {
                ro: "Bas la volum mic",
                en: "Bass at low volume",
                ja: "小音量で低音を補う"
            },
            "eqLoudnessDesc": {
                ro: "Când dai mai încet, urechea pierde întâi basul. Egalizatorul îl dă înapoi treptat (până la +10 dB), ca muzica să sune la fel de plină. Oprit implicit.",
                en: "Turned down, the ear loses the bass first. The equalizer gives it back gradually (up to +10 dB), so music sounds as full. Off by default.",
                ja: "音量を下げると低音から聞こえにくくなります。最大+10 dBまで徐々に補います。既定はオフ。"
            },
            "eqLoudRef": {
                ro: "Unde sună corect",
                en: "Where it sounds right",
                ja: "基準の音量"
            },
            "eqLoudRefDesc": {
                ro: "Referința: %1. Acum: %2, bas %3 dB.",
                en: "Reference: %1. Now: %2, bass %3 dB.",
                ja: "基準：%1。現在：%2、低音 %3 dB。"
            },
            "eqLoudHere": {
                ro: "Aici sună corect",
                en: "It sounds right here",
                ja: "ここが基準"
            },
            "eqLoudNow": {
                ro: "Bas la volum mic",
                en: "Low-volume bass",
                ja: "小音量の低音"
            },
            "secHearing": {
                ro: "Auz",
                en: "Hearing",
                ja: "聴覚"
            },
            "hearOn": {
                ro: "Doza de sunet",
                en: "Sound dose",
                ja: "音のばく露量"
            },
            "hearOnDesc": {
                ro: "Estimează cât sunet asculți pe săptămână, după standardul OMS–UIT pentru ascultare sigură, și te anunță la 100%.",
                en: "Estimates how much sound you listen to in a week, after the WHO-ITU safe listening standard, and tells you at 100%.",
                ja: "WHO–ITU の安全な聴取基準で週の音量を推定し、100%で知らせます。"
            },
            "hearDose": {
                ro: "Ultimele 7 zile",
                en: "Last 7 days",
                ja: "直近7日間"
            },
            "hearDoseDesc": {
                ro: "O estimare din ce ajunge la căști sau boxe, după egalizator și volum. Tinde să fie mai mare decât realitatea, niciodată mai mică.",
                en: "An estimate from what reaches the headphones or speakers, after the equalizer and the volume. It errs high, never low.",
                ja: "イコライザーと音量の後で機器に届く音からの推定。実際より高めに出ます。"
            },
            "hearNoMeter": {
                ro: "Contorul de sunet nu e disponibil în această versiune de Quickshell.",
                en: "The sound meter is not available in this Quickshell version.",
                ja: "このQuickshellではメーターを使えません。"
            },
            "hearLower": {
                ro: "Redu volumul",
                en: "Lower the volume",
                ja: "音量を下げる"
            },
            "hearMode": {
                ro: "Pentru cine",
                en: "For whom",
                ja: "対象"
            },
            "hearModeDesc": {
                ro: "Adult: 80 dB(A) timp de 40 de ore pe săptămână. Sensibil (copii, urechi obosite): 75 dB(A).",
                en: "Adult: 80 dB(A) for 40 hours a week. Sensitive (children, tired ears): 75 dB(A).",
                ja: "大人：週40時間80 dB(A)。敏感：75 dB(A)。"
            },
            "hearAdult": {
                ro: "Adult",
                en: "Adult",
                ja: "大人"
            },
            "hearSensitive": {
                ro: "Sensibil",
                en: "Sensitive",
                ja: "敏感"
            },
            "hearMaxSpl": {
                ro: "Cât de tare e la maxim",
                en: "How loud at maximum",
                ja: "最大音量の大きさ"
            },
            "hearMaxSplDesc": {
                ro: "Nivelul unui sunet maxim la volum 100%. Căștile obișnuite dau 95–105 dB(A); dacă nu știi, lasă 100.",
                en: "The level of a full-scale sound at 100% volume. Typical headphones give 95–105 dB(A); if unsure, leave 100.",
                ja: "音量100%で最大の音のレベル。一般的なヘッドホンは95–105 dB(A)。不明なら100のまま。"
            },
            "volCap": {
                ro: "Volum maxim",
                en: "Highest volume",
                ja: "最大音量"
            },
            "volCapDesc": {
                ro: "Volumul nu poate trece de aici, nici din tastatură, nici din programe. 100% înseamnă fără limită.",
                en: "The volume cannot go above this, from keys or programs. 100% means no limit.",
                ja: "キーやアプリからもこれ以上にはなりません。100%で制限なし。"
            },
            "volCapLocked": {
                ro: "Blocat cu PIN.",
                en: "Locked with a PIN.",
                ja: "PINでロック中。"
            },
            "volLock": {
                ro: "Blochează volumul maxim",
                en: "Lock the highest volume",
                ja: "最大音量をロック"
            },
            "volUnlock": {
                ro: "Deblochează volumul maxim",
                en: "Unlock the highest volume",
                ja: "最大音量のロック解除"
            },
            "volLockDesc": {
                ro: "Un PIN de cel puțin 4 cifre; fără el, limita nu se mai poate schimba.",
                en: "A PIN of at least 4 digits; without it the limit cannot be changed.",
                ja: "4桁以上のPIN。これがないと上限を変えられません。"
            },
            "unlock": {
                ro: "Deblochează",
                en: "Unlock",
                ja: "解除"
            },
            "pinWrong": {
                ro: "PIN greșit.",
                en: "Wrong PIN.",
                ja: "PINが違います。"
            },
            "pinShort": {
                ro: "PIN-ul are nevoie de cel puțin 4 cifre.",
                en: "The PIN needs at least 4 digits.",
                ja: "PINは4桁以上必要です。"
            },
            "hearDoseTitle": {
                ro: "Doza de sunet a săptămânii: 100%",
                en: "This week's sound dose: 100%",
                ja: "今週の音の量：100%"
            },
            "hearDoseBody": {
                ro: "Ai ascultat cât recomandă OMS pentru o săptămână la acest volum (estimare). Poți continua, dar urechile se odihnesc dacă dai mai încet.",
                en: "You have listened to what the WHO suggests for a week at this volume (an estimate). You can go on, but your ears rest if you turn it down.",
                ja: "この音量で1週間分を聞きました（推定）。続けられますが、下げると耳が休まります。"
            },
            "hearOverCc": {
                ro: "Doza de sunet a săptămânii a ajuns la %1%",
                en: "This week's sound dose is at %1%",
                ja: "今週の音の量：%1%"
            },
            "tab_game": {
                ro: "Mod joc",
                en: "Game mode",
                ja: "ゲームモード"
            },
            "gameDesc": {
                ro: "Cât joci, SparkFrost se oprește din tot ce nu ți-ar lipsi, ca jocul să aibă tot procesorul și placa video.",
                en: "While you play, SparkFrost stops everything you would not miss, so the game gets the whole CPU and GPU.",
                ja: "プレイ中は不要な処理を止め、CPUとGPUをゲームに渡します。"
            },
            "secGameWhen": {
                ro: "Mod joc",
                en: "Game mode",
                ja: "ゲームモード"
            },
            "gameNow": {
                ro: "Mod joc acum",
                en: "Game mode now",
                ja: "今のゲームモード"
            },
            "gameNowAuto": {
                ro: "Pornit singur: %1 rulează.",
                en: "On by itself: %1 is running.",
                ja: "自動でオン：%1 が実行中。"
            },
            "gameNowManual": {
                ro: "Pornit de tine.",
                en: "Turned on by you.",
                ja: "手動でオン。"
            },
            "gameNowOff": {
                ro: "Oprit.",
                en: "Off.",
                ja: "オフ。"
            },
            "gameAuto": {
                ro: "Pornește singur cu un joc",
                en: "On by itself with a game",
                ja: "ゲームで自動オン"
            },
            "gameAutoDesc": {
                ro: "Cât e deschisă fereastra unui joc (Steam, Proton, Wine sau unul cunoscut). Dacă îl oprești în timpul jocului, rămâne oprit până închizi jocul.",
                en: "While a game's window is open (Steam, Proton, Wine or a known game). Turned off during a game, it stays off until the game closes.",
                ja: "ゲームのウィンドウが開いている間。途中で切るとゲーム終了までオフ。"
            },
            "gameShell": {
                ro: "Efectele SparkFrost",
                en: "SparkFrost's effects",
                ja: "SparkFrost の演出"
            },
            "gameShellDesc": {
                ro: "Praful de stele, inelele care se rotesc, sclipirile, unda barei, analiza sunetului, GIF-urile și secundele ceasului. Un panou pe care îl deschizi se deschide ca de obicei.",
                en: "The stardust, the turning rings, glints, the bar's wave, the sound analysis, GIFs and the clock's seconds. A panel you open opens as usual.",
                ja: "星くず・回るリング・きらめき・波形・音声解析・GIF・秒表示。開いたパネルは通常どおり。"
            },
            "always": {
                ro: "mereu",
                en: "always",
                ja: "常に"
            },
            "gameHyprFx": {
                ro: "Animațiile, blur-ul și umbrele Hyprland",
                en: "Hyprland's animations, blur and shadows",
                ja: "Hyprland のアニメ・ぼかし・影"
            },
            "gameHyprFxDesc": {
                ro: "Revin exact cum erau din configurația ta când jocul se termină.",
                en: "They come back exactly as your config has them when the game ends.",
                ja: "終了時に設定どおり戻ります。"
            },
            "gameHyprFxRyoku": {
                ro: "În Ryoku pornește, pentru joc, modul joc al Ryoku, care se ocupă de ele; se oprește odată cu jocul.",
                en: "In Ryoku it turns on Ryoku's own game mode for the game, which handles them; it ends with the game.",
                ja: "Ryoku ではゲーム中だけ Ryoku のゲームモードをオンにします（終了で戻ります）。"
            },
            "gameDnd": {
                ro: "Doar notificările urgente",
                en: "Only urgent notifications",
                ja: "緊急の通知のみ"
            },
            "gameDndDesc": {
                ro: "Restul te așteaptă în centrul de control.",
                en: "The rest wait for you in the control center.",
                ja: "他はコントロールセンターで待ちます。"
            },
            "gameHideBar": {
                ro: "Ascunde bara",
                en: "Hide the bar",
                ja: "バーを隠す"
            },
            "gameHideBarDesc": {
                ro: "Cât e pornit modul joc. Combinațiile de taste și panourile merg în continuare.",
                en: "While game mode is on. Keybinds and panels still work.",
                ja: "ゲームモード中。キーとパネルは使えます。"
            },
            "gameStats": {
                ro: "Procesor, temperaturi, GPU",
                en: "CPU, temperatures, GPU",
                ja: "CPU・温度・GPU"
            },
            "gameStatsDesc": {
                ro: "Cât de des se citesc cât joci (normal: la 1–2 s). Un panou deschis le citește normal.",
                en: "How often they are read while you play (normally every 1–2 s). An open panel reads them as usual.",
                ja: "プレイ中の読み取り間隔（通常1–2秒）。開いたパネルは通常どおり。"
            },
            "gameStatsSlow": {
                ro: "La 10 s",
                en: "Every 10 s",
                ja: "10秒ごと"
            },
            "gameStatsOff": {
                ro: "Oprite",
                en: "Off",
                ja: "オフ"
            },
            "gameCost": {
                ro: "SparkFrost acum",
                en: "SparkFrost now",
                ja: "現在の SparkFrost"
            },
            "gameCostDesc": {
                ro: "Procesorul folosit de shell, măsurat cât e deschisă pagina asta (pagina însăși costă puțin).",
                en: "The CPU the shell uses, measured while this page is open (the page itself costs a little).",
                ja: "このページ表示中に測ったシェルのCPU使用率（ページ自体も少し使います）。"
            },
            "ofCore": {
                ro: "dintr-un nucleu",
                en: "of one core",
                ja: "1コア中"
            },
            "tray": {
                ro: "Aplicații în fundal",
                en: "Background apps",
                ja: "バックグラウンドのアプリ"
            },
            "trayEmpty": {
                ro: "Nicio aplicație în fundal.",
                en: "No apps in the background.",
                ja: "バックグラウンドのアプリはありません。"
            },
            "trayHint": {
                ro: "Clic: deschide · clic dreapta: meniul aplicației · clic mijlociu: a doua acțiune.",
                en: "Click: open · right click: the app's menu · middle click: its second action.",
                ja: "クリック：開く・右クリック：アプリのメニュー・中クリック：第2の操作。"
            },
            "trayMenu": {
                ro: "Meniu",
                en: "Menu",
                ja: "メニュー"
            },
            "trayAttention": {
                ro: "Cere atenție",
                en: "Needs attention",
                ja: "要確認"
            },
            "trayIdle": {
                ro: "Inactivă",
                en: "Idle",
                ja: "待機中"
            },
            "trayBack": {
                ro: "Înapoi",
                en: "Back",
                ja: "戻る"
            },
            "trayButton": {
                ro: "Aplicații în fundal",
                en: "Background apps",
                ja: "バックグラウンドのアプリ"
            },
            "trayButtonDesc": {
                ro: "Un buton în bară care deschide lista programelor din fundal (Vesktop, Steam, …).",
                en: "A bar button that opens the list of programs in the background (Vesktop, Steam, …).",
                ja: "バックグラウンドのプログラム（Vesktop、Steam など）の一覧を開くバーのボタン。"
            },
            "trayPassive": {
                ro: "Și cele inactive",
                en: "Idle ones too",
                ja: "待機中も表示"
            },
            "trayPassiveDesc": {
                ro: "Arată și programele care se declară inactive.",
                en: "Also list programs that report themselves idle.",
                ja: "待機中と申告するプログラムも表示します。"
            },
            "chooseImage": {
                ro: "Alege o imagine",
                en: "Choose an image",
                ja: "画像を選択"
            },
            "images": {
                ro: "Imagini",
                en: "Images",
                ja: "画像"
            },
            "eqGameAuto": {
                ro: "Presetul jocului, singur",
                en: "The game's preset, by itself",
                ja: "ゲームのプリセットを自動で"
            },
            "eqGameAutoDesc": {
                ro: "Când e recunoscut un joc, egalizatorul trece pe presetul genului lui; la închiderea jocului revine presetul tău.",
                en: "When a game is recognized, the equalizer switches to its kind's preset; when the game closes, yours comes back.",
                ja: "ゲームを認識するとそのジャンルのプリセットに切り替え、終了すると元に戻します。"
            },
            "cable": {
                ro: "Cablu",
                en: "Cable",
                ja: "有線"
            },
            "vpn": {
                ro: "VPN",
                en: "VPN",
                ja: "VPN"
            },
            "colors_theme": {
                ro: "Ale temei",
                en: "The theme's",
                ja: "テーマの色"
            },
            "colors_themeDesc": {
                ro: "Gheață sau soare roșu, cu un accent",
                en: "Ice or red sun, with one accent",
                ja: "氷か赤い太陽、アクセント付き"
            },
            "colors_mine": {
                ro: "Culorile mele",
                en: "My colours",
                ja: "自分の色"
            },
            "colors_mineDesc": {
                ro: "Tu alegi, separat pentru gheață și Ryoku",
                en: "You pick, apart for ice and Ryoku",
                ja: "氷と Ryoku を別々に選ぶ"
            },
            "colors_wallpaper": {
                ro: "Din wallpaper",
                en: "From the wallpaper",
                ja: "壁紙から"
            },
            "colors_wallpaperDesc": {
                ro: "Automat, la fiecare wallpaper nou",
                en: "By itself, with every new wallpaper",
                ja: "壁紙が変わるたび自動で"
            },
            "myMain": {
                ro: "Culoarea principală",
                en: "Main colour",
                ja: "メインカラー"
            },
            "myMainIceDesc": {
                ro: "Gheața, aurora, valurile și selecția",
                en: "The ice, the aurora, the waves and the selection",
                ja: "氷、オーロラ、波、選択"
            },
            "myMainRyokuDesc": {
                ro: "Soarele, katana, focul și selecția",
                en: "The sun, the katana, the fire and the selection",
                ja: "太陽、刀、炎、選択"
            },
            "myMetal": {
                ro: "Metalul",
                en: "Metal",
                ja: "金属の色"
            },
            "myMetalIceDesc": {
                ro: "Auriul stelei, al titlurilor și al ramelor",
                en: "The gold of the star, the titles and the rims",
                ja: "星、見出し、縁の金色"
            },
            "myMetalRyokuDesc": {
                ro: "Osul liniilor gravate, al titlurilor și al ramelor",
                en: "The bone of the engraved lines, titles and rims",
                ja: "彫り線、見出し、縁の骨色"
            },
            "myPlate": {
                ro: "Panourile",
                en: "Panels",
                ja: "パネル"
            },
            "myPlateIceDesc": {
                ro: "Nuanța din spate; rămâne închisă, ca textul să se citească",
                en: "The tint behind; it stays dark so text can be read",
                ja: "背景の色味。文字が読めるよう暗いまま"
            },
            "myPlateRyokuDesc": {
                ro: "Nuanța din spate; rămâne închisă, ca textul să se citească",
                en: "The tint behind; it stays dark so text can be read",
                ja: "背景の色味。文字が読めるよう暗いまま"
            },
            "myReset": {
                ro: "Culorile de la început",
                en: "Original colours",
                ja: "元の色"
            },
            "myResetDesc": {
                ro: "Doar pentru ediția de acum",
                en: "Only for the edition on now",
                ja: "今のエディションだけ"
            },
            "myResetDo": {
                ro: "Pune-le înapoi",
                en: "Put them back",
                ja: "元に戻す"
            },
            "pickHue": {
                ro: "nuanță",
                en: "hue",
                ja: "色相"
            },
            "pickStrength": {
                ro: "intensitate",
                en: "strength",
                ja: "彩度"
            },
            "pickLight": {
                ro: "luminozitate",
                en: "lightness",
                ja: "明度"
            },
            "wallPick": {
                ro: "Pipeta",
                en: "Eyedropper",
                ja: "スポイト"
            },
            "wallPickDesc": {
                ro: "Totul se alege singur. Dacă o culoare nu-ți place, alege ce schimbi și apasă pe poză; ține minte pentru fiecare wallpaper",
                en: "It all chooses itself. Where you don't like a colour, say which and click the picture; kept for each wallpaper",
                ja: "すべて自動。気に入らない色は、対象を選んで画像をクリック。壁紙ごとに記憶します"
            },
            "wallPickAuto": {
                ro: "Toate automat",
                en: "All automatic",
                ja: "すべて自動に"
            },
            "wallPickScreen": {
                ro: "De pe ecran",
                en: "From the screen",
                ja: "画面から"
            },
            "wallPickSelf": {
                ro: "automat",
                en: "automatic",
                ja: "自動"
            },
            "wallPickHand": {
                ro: "ales de tine",
                en: "picked by you",
                ja: "手動"
            },
            "wallPickNone": {
                ro: "Nu găsesc poza wallpaperului. Poți lua culoarea de pe ecran sau scrie mai jos calea ei.",
                en: "The wallpaper's picture was not found. Take the colour from the screen, or give its path below.",
                ja: "壁紙の画像が見つかりません。画面から色を取るか、下に場所を入力してください。"
            },
            "wallPickWait": {
                ro: "Se pregătește poza…",
                en: "Getting the picture ready…",
                ja: "画像を準備中…"
            },
            "paletteFollow": {
                ro: "Cât preia din wallpaper",
                en: "How much of the wallpaper",
                ja: "壁紙の色をどれだけ使うか"
            },
            "paletteFollowDesc": {
                ro: "Tot shell-ul se mulează pe culorile wallpaperului: panouri, text, iconițe, titluri, rame și linii. 0 păstrează culorile jocului.",
                en: "The whole shell takes the wallpaper's colours: panels, text, icons, titles, rims and lines. 0 keeps the game's colours.",
                ja: "パネル、文字、アイコン、見出し、縁と線まで壁紙の色に合わせます。0でゲームの色のまま。"
            },
            "paletteWaiting": {
                ro: "Se așteaptă paleta wallpaperului (Ryoku sau matugen).",
                en: "Waiting for the wallpaper's palette (Ryoku or matugen).",
                ja: "壁紙のパレットを待っています（Ryoku または matugen）。"
            },
            "secStar": {
                ro: "Steaua",
                en: "Star",
                ja: "星"
            },
            "secSpaces": {
                ro: "Spații de lucru",
                en: "Workspaces",
                ja: "ワークスペース"
            },
            "lively": {
                ro: "Cât de viu",
                en: "How lively",
                ja: "にぎやかさ"
            },
            "livelyDesc": {
                ro: "O singură alegere pentru toate efectele de mai jos. Schimbi ceva de mână și devine „Personalizat”.",
                en: "One choice for all the effects below. Change any of them by hand and it reads “Custom”.",
                ja: "下のすべての効果をまとめて選びます。個別に変えると「カスタム」になります。"
            },
            "lvCalm": {
                ro: "Liniștit",
                en: "Calm",
                ja: "静か"
            },
            "lvLively": {
                ro: "Viu",
                en: "Lively",
                ja: "いきいき"
            },
            "lvVivid": {
                ro: "Spectaculos",
                en: "Vivid",
                ja: "華やか"
            },
            "lvCustom": {
                ro: "Personalizat",
                en: "Custom",
                ja: "カスタム"
            },
            "starLook": {
                ro: "Culoare",
                en: "Colour",
                ja: "色"
            },
            "starLookDesc": {
                ro: "Prima urmează culorile din Aspect: aurie, ale tale sau ale wallpaperului. Aurul, gheața și argintul rămân mereu la fel; accentul e culoarea principală a temei; aurora curge încet.",
                en: "The first follows the colours in Appearance: gold, your own or the wallpaper's. Gold, ice and silver never change; accent is the theme's main colour; aurora drifts slowly.",
                ja: "最初のものは「外観」の色に従います（金、自分の色、壁紙の色）。金・氷・銀は常に同じ色、アクセントはテーマの主色、オーロラはゆっくり移ろいます。"
            },
            "lookAuto": {
                ro: "Auto",
                en: "Auto",
                ja: "自動"
            },
            "lookMine": {
                ro: "Ale tale",
                en: "Your own",
                ja: "自分の色"
            },
            "lookWall": {
                ro: "Wallpaper",
                en: "Wallpaper",
                ja: "壁紙"
            },
            "lookGold": {
                ro: "Aur",
                en: "Gold",
                ja: "金"
            },
            "lookIce": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "lookSilver": {
                ro: "Argint",
                en: "Silver",
                ja: "銀"
            },
            "lookAccent": {
                ro: "Accent",
                en: "Accent",
                ja: "アクセント"
            },
            "lookAurora": {
                ro: "Auroră",
                en: "Aurora",
                ja: "オーロラ"
            },
            "starSize": {
                ro: "Mărime",
                en: "Size",
                ja: "大きさ"
            },
            "starSizeDesc": {
                ro: "Diametrul stelei din bară, în pixeli.",
                en: "The star's diameter in the bar, in pixels.",
                ja: "バーの星の直径（ピクセル）。"
            },
            "starRings": {
                ro: "Inele",
                en: "Rings",
                ja: "リング"
            },
            "starRingsDesc": {
                ro: "Inelul de puncte fine, inelul subțire, amândouă sau niciunul.",
                en: "The ring of fine dots, the thin ring, both or neither.",
                ja: "細かな点の輪、細い輪、両方、またはなし。"
            },
            "ringsBoth": {
                ro: "Amândouă",
                en: "Both",
                ja: "両方"
            },
            "ringsDots": {
                ro: "Puncte",
                en: "Dots",
                ja: "点"
            },
            "ringsLine": {
                ro: "Linie",
                en: "Line",
                ja: "線"
            },
            "ringsNone": {
                ro: "Fără",
                en: "None",
                ja: "なし"
            },
            "starDisc": {
                ro: "Disc întunecat",
                en: "Dark disc",
                ja: "暗い円盤"
            },
            "starDiscDesc": {
                ro: "Discul din spatele stelei, ca la emblema din joc.",
                en: "The disc behind the star, as on the game's emblem.",
                ja: "ゲームの紋章のような、星の後ろの円盤。"
            },
            "starTails": {
                ro: "Cozi în spirală",
                en: "Swirling tails",
                ja: "渦巻く尾"
            },
            "starTailsDesc": {
                ro: "Cele două cozi care se răsucesc pe lângă brațele stelei.",
                en: "The two tails that curl along the star's arms.",
                ja: "星の腕に沿って巻く二本の尾。"
            },
            "starMotes": {
                ro: "Scântei în jur",
                en: "Circling sparks",
                ja: "周りを回る火花"
            },
            "starMotesDesc": {
                ro: "Câte scântei se rotesc în jurul stelei. La 0 se oprește și lumina care aleargă pe inelul de puncte.",
                en: "How many sparks circle the star. At 0 the light running round the ring of dots stops too.",
                ja: "星の周りを回る火花の数。0 にすると点の輪を走る光も止まります。"
            },
            "starGlow": {
                ro: "Strălucire",
                en: "Glow",
                ja: "輝き"
            },
            "starGlowDesc": {
                ro: "Cât de tare strălucește haloul stelei și al spațiului de lucru activ.",
                en: "How strongly the halo of the star and of the workspace in front shines.",
                ja: "星と前面のワークスペースの光輪の強さ。"
            },
            "starSpeed": {
                ro: "Viteză",
                en: "Speed",
                ja: "速さ"
            },
            "starSpeedDesc": {
                ro: "Cât de repede se mișcă inelele, luna, scânteile și lumina de pe fir.",
                en: "How fast the rings, the moon, the sparks and the light on the thread move.",
                ja: "輪、月、火花、糸の光が動く速さ。"
            },
            "starGlint": {
                ro: "Sclipiri",
                en: "Glints",
                ja: "きらめき"
            },
            "starGlintDesc": {
                ro: "Din când în când trece o sclipire albă peste stea.",
                en: "Now and then a white glint flares across the star.",
                ja: "ときどき白いきらめきが星を横切ります。"
            },
            "starMusic": {
                ro: "Bate pe muzică",
                en: "Beats with the music",
                ja: "音楽に合わせて脈打つ"
            },
            "starMusicDesc": {
                ro: "Haloul, punctele și steaua pulsează pe basul a ce asculți.",
                en: "The halo, the dots and the star pulse on the bass of what plays.",
                ja: "光輪、点、星が再生中の低音に合わせて脈打ちます。"
            },
            "wsLook": {
                ro: "Aspect",
                en: "Look",
                ja: "見た目"
            },
            "wsLookDesc": {
                ro: "Stele pe un fir de lumină sau tab-uri cu cifre. „Automat” ia ce are stilul barei.",
                en: "Stars on a thread of light, or tabs with numerals. “Automatic” follows the bar style.",
                ja: "光の糸の上の星、または数字のタブ。「自動」はバーのスタイルに従います。"
            },
            "wsAuto": {
                ro: "Automat",
                en: "Automatic",
                ja: "自動"
            },
            "wsStars": {
                ro: "Stele",
                en: "Stars",
                ja: "星"
            },
            "wsTabs": {
                ro: "Tab-uri",
                en: "Tabs",
                ja: "タブ"
            },
            "wsMin": {
                ro: "Câte se văd",
                en: "How many show",
                ja: "表示する数"
            },
            "wsMinDesc": {
                ro: "Spațiile de la 1 până la acesta se văd chiar și goale.",
                en: "Workspaces from 1 up to this one show even when empty.",
                ja: "1 からこの番号までのワークスペースは空でも表示されます。"
            },
            "wsNumerals": {
                ro: "Cifre",
                en: "Numerals",
                ja: "数字"
            },
            "wsNumeralsDesc": {
                ro: "Sub fiecare spațiu: cifre obișnuite, romane, japoneze sau deloc.",
                en: "Under each workspace: ordinary, Roman or Japanese numerals, or none.",
                ja: "各ワークスペースの下に：算用数字、ローマ数字、漢数字、またはなし。"
            },
            "wsWindows": {
                ro: "Ferestre",
                en: "Windows",
                ja: "ウィンドウ"
            },
            "wsWindowsDesc": {
                ro: "Un punct sub fiecare spațiu pentru fiecare fereastră de pe el; la cel activ, ferestrele se rotesc pe inel.",
                en: "A dot under each workspace for every window on it; on the one in front the windows ride round the ring.",
                ja: "各ワークスペースの下にウィンドウごとの点。前面のものは輪の上を回ります。"
            },
            "wsApps": {
                ro: "Iconițele programelor",
                en: "Program icons",
                ja: "アプリのアイコン"
            },
            "wsAppsDesc": {
                ro: "În locul stelei, iconița programului de pe acel spațiu.",
                en: "The icon of the program on that workspace in place of the star.",
                ja: "星の代わりに、そのワークスペースのアプリのアイコン。"
            },
            "wsTrail": {
                ro: "Coadă de cometă",
                en: "Comet's tail",
                ja: "彗星の尾"
            },
            "wsTrailDesc": {
                ro: "La schimbare, inelul alunecă pe fir cu o coadă de lumină, iar steaua nouă se aprinde.",
                en: "When you switch, the ring glides along the thread with a tail of light and the new star flares up.",
                ja: "切り替えると輪が光の尾を引いて糸を滑り、新しい星が輝きます。"
            },
            "wsFlow": {
                ro: "Lumină pe fir",
                en: "Light on the thread",
                ja: "糸を走る光"
            },
            "wsFlowDesc": {
                ro: "Din când în când trece o lumină de-a lungul firului.",
                en: "Now and then a light travels along the thread.",
                ja: "ときどき光が糸を走ります。"
            },
            "wsTwinkle": {
                ro: "Sclipire",
                en: "Twinkle",
                ja: "瞬き"
            },
            "wsTwinkleDesc": {
                ro: "Stelele și romburile sclipesc încet, fiecare în ritmul ei.",
                en: "The stars and diamonds twinkle softly, each at its own pace.",
                ja: "星とひし形がそれぞれの速さで静かに瞬きます。"
            },
            "wsMusic": {
                ro: "Firul bate pe muzică",
                en: "The thread beats with the music",
                ja: "糸が音楽に合わせて光る"
            },
            "wsMusicDesc": {
                ro: "Firul strălucește pe basul a ce asculți.",
                en: "The thread glows on the bass of what plays.",
                ja: "糸が再生中の低音に合わせて光ります。"
            },
            "pbTitle": {
                ro: "Alege o poză sau un GIF de pe calculator",
                en: "Choose a picture or a GIF from the computer",
                ja: "パソコンから画像または GIF を選択"
            },
            "turn": {
                ro: "Rotire",
                en: "Angle",
                ja: "角度"
            },
            "mirror": {
                ro: "Oglindit",
                en: "Mirrored",
                ja: "左右反転"
            },
            "pbFind": {
                ro: "Caută un wallpaper după nume",
                en: "Find a wallpaper by name",
                ja: "壁紙を名前で探す"
            },
            "pbPreparing": {
                ro: "Pregătesc imaginea… durează câteva secunde, o singură dată",
                en: "Preparing the picture… a few seconds, only once",
                ja: "画像を準備中… 初回のみ数秒かかります"
            },
            "pbNoVideo": {
                ro: "Videoclipul nu a putut fi pregătit. E nevoie de ffmpeg.",
                en: "The video could not be prepared. It needs ffmpeg.",
                ja: "動画を準備できませんでした。ffmpegが必要です。"
            },
            "pbScene": {
                ro: "Din scenă",
                en: "From the scene",
                ja: "シーンから"
            },
            "pbSceneArt": {
                ro: "Imaginea",
                en: "Picture",
                ja: "画像"
            },
            "pbSceneCover": {
                ro: "Coperta",
                en: "Cover",
                ja: "カバー"
            },
            "pbEngineHint": {
                ro: "Wallpaperele tale descărcate. VIDEO se mișcă întregi; SCENE dau imaginea din ele, fără scrisul de pe copertă; WEB, previzualizarea.",
                en: "Your downloaded wallpapers. VIDEO ones move whole; SCENE ones give the picture inside, without the cover's writing; WEB ones their preview.",
                ja: "ダウンロード済みの壁紙。VIDEOはそのまま、SCENEは中の画像、WEBはプレビューを使います。"
            },
            "weFolder": {
                ro: "Folderul Wallpaper Engine",
                en: "Wallpaper Engine folder",
                ja: "Wallpaper Engineのフォルダー"
            },
            "weFolderDesc": {
                ro: "Gol, se găsește singur: din Ryogami sau din bibliotecile Steam. Altfel scrie unde descarcă Steam wallpaperele. Merge și cu folderul bibliotecii Lively. Se citesc doar fișierele de pe calculator; nu e nevoie de cont Steam.",
                en: "Empty, it is found by itself: from Ryogami or Steam's libraries. Otherwise write where Steam downloads the wallpapers. Lively's library folder works too. Only files on this computer are read; no Steam account is needed.",
                ja: "空欄ならRyogamiやSteamライブラリから自動で見つけます。別の場所なら、Steamのダウンロード先を入力してください。Livelyのライブラリも使えます。PC内のファイルを読むだけで、Steamアカウントは不要です。"
            },
            "pbPictures": {
                ro: "Imagini",
                en: "Pictures",
                ja: "ピクチャ"
            },
            "pbDownloads": {
                ro: "Descărcări",
                en: "Downloads",
                ja: "ダウンロード"
            },
            "pbVideos": {
                ro: "Videoclipuri",
                en: "Videos",
                ja: "ビデオ"
            },
            "pbDesktop": {
                ro: "Birou",
                en: "Desktop",
                ja: "デスクトップ"
            },
            "pbWallpapers": {
                ro: "Wallpapere",
                en: "Wallpapers",
                ja: "壁紙"
            },
            "pbScreenshots": {
                ro: "Capturi",
                en: "Screenshots",
                ja: "スクリーンショット"
            },
            "pbHome": {
                ro: "Acasă",
                en: "Home",
                ja: "ホーム"
            },
            "pbSort": {
                ro: "Ordine",
                en: "Order",
                ja: "並び順"
            },
            "pbNewest": {
                ro: "Cele mai noi",
                en: "Newest",
                ja: "新しい順"
            },
            "pbSystem": {
                ro: "Fereastra sistemului",
                en: "System window",
                ja: "システムのウィンドウ"
            },
            "pbUp": {
                ro: "Un dosar mai sus",
                en: "Up a folder",
                ja: "上のフォルダー"
            },
            "pbPath": {
                ro: "Calea unui dosar sau a unei poze",
                en: "The path of a folder or a picture",
                ja: "フォルダーまたは画像のパス"
            },
            "pbEmpty": {
                ro: "Nicio poză sau dosar aici",
                en: "No pictures or folders here",
                ja: "ここには画像もフォルダーもありません"
            },
            "pbHint": {
                ro: "Un clic alege poza, dublu clic sau „Alege” o folosește. GIF-urile se mișcă sub mouse.",
                en: "A click selects a picture; a double click or “Choose” uses it. GIFs move under the pointer.",
                ja: "クリックで選択、ダブルクリックか「選択」で使用。GIF はポインターの下で動きます。"
            },
            "drivesBtn": {
                ro: "Discuri",
                en: "Drives",
                ja: "ドライブ"
            },
            "sysDrive": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "barDrives": {
                ro: "Discurile din bară",
                en: "Drives in the bar",
                ja: "バーのドライブ"
            },
            "barDrivesDesc": {
                ro: "Ce discuri apar în bară, fiecare cu cât e de plin, și cum se numesc: după tip (SSD, NVMe, HDD) sau după numele lor. De la 90% în sus procentul apare în roșu.",
                en: "Which drives show in the bar, each with how full it is, and how they are named: by kind (SSD, NVMe, HDD) or by their own name. From 90% up the figure turns red.",
                ja: "バーに表示するドライブと使用率、名前の付け方（種類：SSD、NVMe、HDD、または固有の名前）。90% 以上は赤で表示。"
            },
            "labelKind": {
                ro: "Tip",
                en: "Kind",
                ja: "種類"
            },
            "labelName": {
                ro: "Nume",
                en: "Name",
                ja: "名前"
            },
            "artEdge": {
                ro: "Marginile pozei din egalizator",
                en: "Edges of the equalizer picture",
                ja: "イコライザーの画像の縁"
            },
            "artEdgeDesc": {
                ro: "Ce se mișcă cu sunetul pe poza jocului sau a melodiei: rama, efectul din bară sau o undă doar a ei",
                en: "What moves with the sound on the game or song picture: the frame, the bar effect or a wave of its own",
                ja: "ゲームや曲の画像で音に合わせて動くもの：枠、バーと同じ効果、または専用の波"
            },
            "edge_auto": {
                ro: "După temă",
                en: "By theme",
                ja: "テーマに合わせる"
            },
            "edge_frame": {
                ro: "Ramă gravată",
                en: "Engraved frame",
                ja: "彫刻の枠"
            },
            "edge_wave": {
                ro: "Efectul din bară",
                en: "The bar effect",
                ja: "バーと同じ効果"
            },
            "edge_none": {
                ro: "Fără efect",
                en: "No effect",
                ja: "なし"
            },
            "webCovers": {
                ro: "Coperte clare din browser",
                en: "Sharp covers from the browser",
                ja: "ブラウザの鮮明なカバー"
            },
            "webCoversDesc": {
                ro: "Browserele ca Chrome trimit o copertă cât un timbru. Cu asta, pagina piesei se caută după titlu în istoricul browserului, doar pe calculatorul tău, iar imaginea mare se cere de la YouTube sau SoundCloud. Nimic din istoric nu se păstrează.",
                en: "Browsers like Chrome send a cover the size of a stamp. With this, the song's page is looked up by its title in the browser's history, only on your computer, and the large picture is asked from YouTube or SoundCloud. Nothing of the history is kept.",
                ja: "Chrome系ブラウザは小さなカバーしか送りません。オンにすると、曲のページをこのPC内のブラウザ履歴からタイトルで探し、大きな画像をYouTubeやSoundCloudから取得します。履歴は保存しません。"
            },
            "peakMeters": {
                ro: "Contoare de nivel",
                en: "Level meters",
                ja: "レベルメーター"
            },
            "peakMetersDesc": {
                ro: "Un contor viu pentru fiecare program în mixer și în centrul de control. Fiecare deschide un flux de captură; cu Quickshell 0.3.2 pot face shell-ul să cadă când apar și dispar des, de aceea sunt oprite de la început.",
                en: "A live meter for each program in the mixer and the control center. Each one opens a capture stream; with Quickshell 0.3.2 they can crash the shell when they come and go often, so they start off.",
                ja: "ミキサーとコントロールセンターのプログラムごとのライブメーター。それぞれがキャプチャーストリームを開くため、Quickshell 0.3.2 では頻繁に出入りするとシェルが落ちることがあり、初期設定ではオフです。"
            },
            "alTimer": {
                ro: "Cronometru",
                en: "Timer",
                ja: "タイマー"
            },
            "alAlarm": {
                ro: "Alarmă",
                en: "Alarm",
                ja: "アラーム"
            },
            "alUp": {
                ro: "Timpul a trecut",
                en: "Time is up",
                ja: "時間です"
            },
            "alDaily": {
                ro: "zilnic",
                en: "every day",
                ja: "毎日"
            },
            "alWork": {
                ro: "luni–vineri",
                en: "weekdays",
                ja: "平日"
            },
            "alRingsAt": {
                ro: "sună la %1",
                en: "rings at %1",
                ja: "%1に鳴ります"
            },
            "alRingsTomorrow": {
                ro: "sună în altă zi, la %1",
                en: "rings another day, at %1",
                ja: "別の日の%1に鳴ります"
            },
            "alMissed": {
                ro: "Trebuia să sune la %1, cât PC-ul era oprit",
                en: "It was due at %1, while the PC was off",
                ja: "PCがオフの間、%1の予定でした"
            },
            "alStop": {
                ro: "Oprește",
                en: "Stop",
                ja: "止める"
            },
            "alLater": {
                ro: "Încă %1 min",
                en: "%1 more min",
                ja: "あと%1分"
            },
            "alStart": {
                ro: "Pornește",
                en: "Start",
                ja: "開始"
            },
            "alDrop": {
                ro: "Șterge",
                en: "Remove",
                ja: "削除"
            },
            "alSet": {
                ro: "Puse deja",
                en: "Already set",
                ja: "設定済み"
            },
            "secAlarms": {
                ro: "Alarme",
                en: "Alarms",
                ja: "アラーム"
            },
            "alHint": {
                ro: "20 min pizza · alarmă 7:30 zilnic",
                en: "20 min pizza · alarm 7:30 daily",
                ja: "20分 ピザ · アラーム 7:30 毎日"
            },
            "alAdd": {
                ro: "Adaugă",
                en: "Add",
                ja: "追加"
            },
            "alFull": {
                ro: "Ai deja 50 de alarme. Șterge una ca să pui alta.",
                en: "You have 50 alarms already. Delete one to add another.",
                ja: "アラームは50件までです。追加するには1件削除してください。"
            },
            "alNone": {
                ro: "Nicio alarmă. Scrie una aici sau direct în lansator.",
                en: "None set. Write one here, or straight in the launcher.",
                ja: "未設定です。ここかランチャーに入力してください。"
            },
            "alBad": {
                ro: "Nu înțeleg ora. Încearcă „20 min pizza” sau „alarmă 7:30”.",
                en: "That is not a time I know. Try “20 min pizza” or “alarm 7:30”.",
                ja: "時刻が読み取れません。「20分 ピザ」や「アラーム 7:30」と入力してください。"
            },
            "alarmSound": {
                ro: "Soneria",
                en: "Ringtone",
                ja: "着信音"
            },
            "alarmSoundDesc": {
                ro: "A noastră sau orice fișier de pe PC: mp3, video, orice. Fiecare alarmă poate avea alta.",
                en: "One of ours, or any file on your PC: mp3, video, anything. Each alarm can have its own.",
                ja: "内蔵の音、またはPC内の好きな音声ファイル（mp3、動画など）。アラームごとに変えられます。"
            },
            "snd_auto": {
                ro: "Ca ediția",
                en: "As the edition",
                ja: "エディションに合わせる"
            },
            "snd_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "snd_bell": {
                ro: "Clopot de templu",
                en: "Temple bell",
                ja: "寺の鐘"
            },
            "snd_soft": {
                ro: "Blând",
                en: "Soft",
                ja: "やさしい"
            },
            "snd_custom": {
                ro: "Al meu",
                en: "My own",
                ja: "自分の音"
            },
            "snd_none": {
                ro: "Fără sunet",
                en: "Silent",
                ja: "無音"
            },
            "alTry": {
                ro: "Ascultă",
                en: "Listen",
                ja: "試聴"
            },
            "alPick": {
                ro: "Alege fișierul",
                en: "Choose a file",
                ja: "ファイルを選ぶ"
            },
            "alarmVolume": {
                ro: "Volumul alarmei",
                en: "Alarm volume",
                ja: "アラームの音量"
            },
            "alarmVolumeDesc": {
                ro: "Peste el rămâne volumul general al PC-ului.",
                en: "The PC's own volume still applies on top.",
                ja: "PC全体の音量も適用されます。"
            },
            "popSide": {
                ro: "Unde apar notificările",
                en: "Where notifications appear",
                ja: "通知の位置"
            },
            "popSideDesc": {
                ro: "Sub bară, pe ecranul pe care lucrezi.",
                en: "Under the bar, on the screen you are using.",
                ja: "使用中の画面のバーの下に表示します。"
            },
            "sideLeft": {
                ro: "Stânga",
                en: "Left",
                ja: "左"
            },
            "sideCenter": {
                ro: "Mijloc",
                en: "Centre",
                ja: "中央"
            },
            "sideRight": {
                ro: "Dreapta",
                en: "Right",
                ja: "右"
            },
            "popStay": {
                ro: "Cât stau pe ecran",
                en: "How long they stay",
                ja: "表示時間"
            },
            "popStayDesc": {
                ro: "Timpul stă pe loc cât ții mouse-ul pe ele. Cele urgente rămân până le închizi.",
                en: "Time stands still while the pointer is on one. Urgent ones stay until you close them.",
                ja: "マウスを重ねている間は時間が止まります。緊急の通知は閉じるまで残ります。"
            },
            "secWindows": {
                ro: "Ferestre deschise",
                en: "Open windows",
                ja: "開いているウィンドウ"
            },
            "wlTitle": {
                ro: "Wallpapere",
                en: "Wallpapers",
                ja: "壁紙"
            },
            "wlAll": {
                ro: "Toate",
                en: "All",
                ja: "すべて"
            },
            "wlStill": {
                ro: "Imagini",
                en: "Pictures",
                ja: "画像"
            },
            "wlVideo": {
                ro: "Video",
                en: "Videos",
                ja: "動画"
            },
            "wlEngine": {
                ro: "Wallpaper Engine",
                en: "Wallpaper Engine",
                ja: "Wallpaper Engine"
            },
            "wlLoved": {
                ro: "Favorite",
                en: "Favourites",
                ja: "お気に入り"
            },
            "wlOneStill": {
                ro: "Imagine",
                en: "Picture",
                ja: "画像"
            },
            "wlOneVideo": {
                ro: "Video",
                en: "Video",
                ja: "動画"
            },
            "wlWorn": {
                ro: "Pe ecran acum",
                en: "On your screen now",
                ja: "使用中"
            },
            "wlPut": {
                ro: "Aplică",
                en: "Apply",
                ja: "適用"
            },
            "wlPutting": {
                ro: "Se aplică…",
                en: "Applying…",
                ja: "適用中…"
            },
            "wlLove": {
                ro: "Favorit",
                en: "Favourite",
                ja: "お気に入り"
            },
            "wlChance": {
                ro: "La întâmplare",
                en: "Random",
                ja: "ランダム"
            },
            "wlLook": {
                ro: "Vezi pe birou",
                en: "See on desktop",
                ja: "デスクトップで見る"
            },
            "wlEvery": {
                ro: "Toate ecranele",
                en: "All screens",
                ja: "全画面"
            },
            "wlSound": {
                ro: "Sunet pornit",
                en: "Sound on",
                ja: "音あり"
            },
            "wlMuted": {
                ro: "Fără sunet",
                en: "Muted",
                ja: "消音"
            },
            "wlDiscover": {
                ro: "Descoperă altele",
                en: "Discover more",
                ja: "もっと探す"
            },
            "wlKeyMove": {
                ro: "Mută",
                en: "Move",
                ja: "移動"
            },
            "wlKeyKind": {
                ro: "Alt fel",
                en: "Next kind",
                ja: "種類"
            },
            "wlKeyFind": {
                ro: "Caută",
                en: "Search",
                ja: "検索"
            },
            "wlLoading": {
                ro: "Se încarcă wallpaperele…",
                en: "Loading wallpapers…",
                ja: "壁紙を読み込み中…"
            },
            "wlNoRyogami": {
                ro: "Ryogami nu răspunde. Pornește-l, apoi deschide din nou.",
                en: "Ryogami is not answering. Start it, then open this again.",
                ja: "Ryogami が応答しません。起動してから開き直してください。"
            },
            "wlNoMatch": {
                ro: "Niciun wallpaper cu numele ăsta",
                en: "No wallpaper with that name",
                ja: "その名前の壁紙はありません"
            },
            "wlNoLoved": {
                ro: "Niciun favorit încă. Ctrl D adaugă unul.",
                en: "No favourites yet. Ctrl D adds one.",
                ja: "お気に入りはまだありません。Ctrl D で追加。"
            },
            "wlNone": {
                ro: "Niciun wallpaper de felul ăsta",
                en: "No wallpapers of this kind",
                ja: "この種類の壁紙はありません"
            },
            "wlMoves": {
                ro: "Animat",
                en: "Moving",
                ja: "動く"
            },
            "wlStays": {
                ro: "Nemișcat",
                en: "Still",
                ja: "静止"
            },
            "wlFailed": {
                ro: "Nu s-a putut aplica.",
                en: "Could not apply it.",
                ja: "適用できませんでした。"
            },
            "winAll": {
                ro: "Ferestre",
                en: "Windows",
                ja: "ウィンドウ"
            },
            "winOverview": {
                ro: "Toate ferestrele",
                en: "All windows",
                ja: "すべてのウィンドウ"
            },
            "winHere": {
                ro: "aici ești",
                en: "you are here",
                ja: "現在地"
            },
            "winNone": {
                ro: "Nicio fereastră deschisă",
                en: "No open windows",
                ja: "開いているウィンドウはありません"
            },
            "winClose": {
                ro: "Închide fereastra",
                en: "Close window",
                ja: "ウィンドウを閉じる"
            },
            "winKeyGo": {
                ro: "mergi la ea",
                en: "go to it",
                ja: "移動"
            },
            "winKeyNext": {
                ro: "următoarea",
                en: "next",
                ja: "次へ"
            },
            "winKeyClose": {
                ro: "închide fereastra",
                en: "close window",
                ja: "ウィンドウを閉じる"
            },
            "winKeySpace": {
                ro: "spațiul de lucru",
                en: "workspace",
                ja: "ワークスペース"
            },
            "winEffect": {
                ro: "Curg ca gheața sau cerneala",
                en: "Run down as ice or ink",
                ja: "氷や墨のように流れる"
            },
            "winEffectDesc": {
                ro: "Toate ferestrele deodată, cu SUPER + Tab în Ryoku. În gaming mode apar simplu, fără efect.",
                en: "Every window at once, with SUPER + Tab in Ryoku. In game mode they appear plainly, with no effect.",
                ja: "力ではSUPER + Tabで全ウィンドウを表示。ゲームモードでは演出なしです。"
            },
            "winShots": {
                ro: "Imaginea fiecărei ferestre",
                en: "A picture of each window",
                ja: "各ウィンドウの画像"
            },
            "winShotsDesc": {
                ro: "Doar pe Hyprland; în rest, iconița și titlul. Când titlurile sunt ascunse, nici imaginile nu apar.",
                en: "Only on Hyprland; elsewhere, the icon and the title. While titles are hidden, no pictures appear either.",
                ja: "Hyprlandのみ。他ではアイコンと題名だけ。題名を隠している間は画像も出ません。"
            },
            "winLive": {
                ro: "Fereastra aleasă se mișcă",
                en: "The picked window moves",
                ja: "選んだウィンドウを動かす"
            },
            "winLiveDesc": {
                ro: "Celelalte sunt câte o poză, ca să nu încarce placa video.",
                en: "The others are a single picture each, to spare the graphics card.",
                ja: "他はGPUの負担を避けるため静止画です。"
            },
            "winDim": {
                ro: "Cât de întunecat e fundalul",
                en: "How dark the background is",
                ja: "背景の暗さ"
            },
            "winDimDesc": {
                ro: "În spatele ferestrelor.",
                en: "Behind the windows.",
                ja: "ウィンドウの後ろ。"
            },
            "popEffect": {
                ro: "Îngheață și se sparg",
                en: "Freeze in and shatter",
                ja: "凍って砕ける"
            },
            "popEffectDesc": {
                ro: "La Ryoku: o trăsătură de pensulă, apoi tăietura katanei. În gaming mode apar simplu, fără efect.",
                en: "In the Ryoku edition: a brush stroke, then the katana's cut. In game mode they appear plainly, with no effect.",
                ja: "力エディションでは筆の一筆と刀の一閃。ゲームモードでは演出なしで表示します。"
            },
            "lnKind_alarm": {
                ro: "Alarmă",
                en: "Alarm",
                ja: "アラーム"
            },
            "lnKind_alarmOn": {
                ro: "Pusă",
                en: "Set",
                ja: "設定済み"
            },
            "easeOff": {
                ro: "Mai ușor când PC-ul e ocupat",
                en: "Ease off when the PC is busy",
                ja: "PCが忙しい時は軽く"
            },
            "easeOffDesc": {
                ro: "Când procesorul sau placa video e aproape la maxim câteva secunde, ori laptopul merge pe baterie, efectele trec la 30 de cadre. Revin singure la cât ai ales tu.",
                en: "When the processor or the graphics card is nearly full for a few seconds, or a laptop runs on its battery, the effects move at 30 frames. They return to your rate by themselves.",
                ja: "CPUやGPUが数秒間ほぼ最大の時、またはバッテリー駆動中は、演出が30fpsになります。落ち着くと自動で元に戻ります。"
            },
            "idleRest": {
                ro: "Pauză când nu ești la PC",
                en: "Rest when you are away",
                ja: "離席中は止める"
            },
            "idleRestDesc": {
                ro: "După un minut fără mouse și tastatură (sau cu ecranul blocat ori stins) și cât fiecare ecran are o fereastră pe tot ecranul, stelele, praful și inelele stau pe loc. Pornesc din nou la prima mișcare. Bara nu mai consumă aproape nimic cât nu o vezi.",
                en: "After a minute without mouse or keyboard (or with the screen locked or off), and while every screen shows a window full screen, the stars, the dust and the rings stand still. They move again at your first touch. The bar costs next to nothing while nobody sees it.",
                ja: "マウスとキーボードが1分間使われない時（画面ロックや消灯中も）、またはすべての画面が全画面表示の時は、星やちり、輪が止まります。操作すると再び動きます。"
            },
            "secUpdates": {
                ro: "Versiune",
                en: "Version",
                ja: "バージョン"
            },
            "updates": {
                ro: "Versiuni noi",
                en: "New versions",
                ja: "新しいバージョン"
            },
            "updatesDesc": {
                ro: "Automat: se instalează singure când nu te joci și nu ai nimic pe tot ecranul. Dacă versiunea nouă nu pornește, revine cea dinainte.",
                en: "Automatic: they install themselves when you are not in a game and nothing is full screen. If the new version does not start, the one before comes back.",
                ja: "自動: ゲーム中や全画面でないときに自動で入ります。新しい版が起動しなければ、前の版に戻ります。"
            },
            "updatesTell": {
                ro: "Te anunță o dată când apare o versiune nouă pe GitHub, cu un buton de instalare. Nu se instalează nimic singur. Dacă versiunea nouă nu pornește, revine cea dinainte.",
                en: "Tells you once when there is a new version on GitHub, with a button to install it. Nothing installs by itself. If the new version does not start, the one before comes back.",
                ja: "GitHub に新しい版が出ると、入れるボタン付きで一度だけ知らせます。勝手には入りません。新しい版が起動しなければ、前の版に戻ります。"
            },
            "updatesStore": {
                ro: "Această copie nu e instalată dintr-un dosar luat cu git, așa că versiunile noi vin de unde ai luat-o. Din magazinul Ryoku: butonul Update din Ryostore.",
                en: "This copy was not installed from a folder cloned with git, so new versions come from where you got it. From Ryoku's store: the Update button in Ryostore.",
                ja: "このコピーは git のフォルダーから入れたものではないため、新しい版は入手元から届きます。Ryoku ストアなら Ryostore の Update ボタンです。"
            },
            "upAuto": {
                ro: "Automat",
                en: "Automatic",
                ja: "自動"
            },
            "upTell": {
                ro: "Doar anunță",
                en: "Only tell me",
                ja: "知らせるだけ"
            },
            "upOff": {
                ro: "Oprit",
                en: "Off",
                ja: "オフ"
            },
            "upRow": {
                ro: "Versiunea ta",
                en: "Your version",
                ja: "今のバージョン"
            },
            "upNone": {
                ro: "Ai cea mai nouă versiune.",
                en: "You have the newest version.",
                ja: "最新バージョンです。"
            },
            "upNotYet": {
                ro: "Încă nu am verificat.",
                en: "Not checked yet.",
                ja: "まだ確認していません。"
            },
            "upBusy": {
                ro: "Se instalează. Bara dispare câteva secunde și revine.",
                en: "Installing. The bar goes away for a few seconds and comes back.",
                ja: "インストール中です。バーは数秒消えてから戻ります。"
            },
            "upThere": {
                ro: "SparkFrost %1 e gata de instalat",
                en: "SparkFrost %1 is ready to install",
                ja: "SparkFrost %1 をインストールできます"
            },
            "upFresh": {
                ro: "Totul e la zi",
                en: "All up to date",
                ja: "すべて最新です"
            },
            "upGo": {
                ro: "Actualizează",
                en: "Update",
                ja: "更新する"
            },
            "upDone": {
                ro: "SparkFrost %1 e instalat",
                en: "SparkFrost %1 is installed",
                ja: "SparkFrost %1 をインストールしました"
            },
            "upBack": {
                ro: "SparkFrost %1 nu a pornit",
                en: "SparkFrost %1 did not start",
                ja: "SparkFrost %1 は起動しませんでした"
            },
            "upBackBody": {
                ro: "Am pus înapoi versiunea %1. Nu trebuie să faci nimic.",
                en: "Version %1 is back. There is nothing you need to do.",
                ja: "バージョン %1 に戻しました。何もする必要はありません。"
            },
            "upHeld_nogit": {
                ro: "Nu pot verifica: lipsește git sau dosarul nu mai e legat de GitHub.",
                en: "Cannot check: git is missing, or the folder is no longer tied to its repository.",
                ja: "確認できません: git がないか、フォルダーがリポジトリとつながっていません。"
            },
            "upHeld_offline": {
                ro: "Nu am ajuns la GitHub. Încerc din nou mai târziu.",
                en: "Could not reach GitHub. It will try again later.",
                ja: "GitHub に接続できませんでした。あとで再試行します。"
            },
            "upHeld_own": {
                ro: "Dosarul SparkFrost are schimbări făcute de tine, așa că nu îl ating. Actualizează-l de mână.",
                en: "The SparkFrost folder holds changes of your own, so it is left alone. Update it by hand.",
                ja: "SparkFrost のフォルダーに自分の変更があるため、触れません。手動で更新してください。"
            },
            "upHeld_bad": {
                ro: "Versiunea nouă nu a pornit aici, așa că aștept următoarea.",
                en: "The new version did not start here, so it waits for the next one.",
                ja: "新しい版はここで起動しなかったため、次の版を待ちます。"
            },
            "winKeyNew": {
                ro: "desktop nou",
                en: "new desktop",
                ja: "新しいデスクトップ"
            },
            "winKeyMove": {
                ro: "mut-o pe desktop nou",
                en: "move it to a new desktop",
                ja: "新しいデスクトップへ移動"
            },
            "winKeySend": {
                ro: "mut-o acolo",
                en: "move it there",
                ja: "そこへ移動"
            },
            "winFresh": {
                ro: "desktop nou",
                en: "new desktop",
                ja: "新しいデスクトップ"
            },
            "winFreshHint": {
                ro: "Trage aici o fereastră",
                en: "Drag a window here",
                ja: "ここへウィンドウをドラッグ"
            },
            "healthRow": {
                ro: "Quickshell și Qt",
                en: "Quickshell and Qt",
                ja: "Quickshell と Qt"
            },
            "healthOk": {
                ro: "În regulă. Quickshell e compilat pentru Qt-ul instalat, iar shell-ul rulează pe fișierele de acum. Se verifică singur după fiecare actualizare.",
                en: "All good. Quickshell is built for the installed Qt and the shell runs on the current files. It checks again by itself after every update.",
                ja: "正常です。Quickshell はインストール済みの Qt 用にビルドされ、シェルは現在のファイルで動いています。更新のたびに自動で確認します。"
            },
            "healthChecking": {
                ro: "Se verifică…",
                en: "Checking…",
                ja: "確認中…"
            },
            "healthCheck": {
                ro: "Verifică",
                en: "Check",
                ja: "確認"
            },
            "healthRestart": {
                ro: "Repornește shell-ul",
                en: "Restart the shell",
                ja: "シェルを再起動"
            },
            "healthQtTitle": {
                ro: "Quickshell nu se mai potrivește cu Qt",
                en: "Quickshell no longer matches Qt",
                ja: "Quickshell と Qt が合っていません"
            },
            "healthQtBody": {
                ro: "Quickshell e compilat pentru Qt %1, iar sistemul are acum Qt %2. Shell-ul poate cădea oricând până se recompilează pachetul quickshell: rulează tools/rebuild-quickshell.sh din SparkFrost sau așteaptă pachetul nou din depozit, apoi repornește shell-ul.",
                en: "Quickshell is built for Qt %1 and the system now has Qt %2. The shell can crash at any moment until the quickshell package is rebuilt: run tools/rebuild-quickshell.sh from SparkFrost or wait for the new package from the repository, then restart the shell.",
                ja: "Quickshell は Qt %1 用にビルドされていますが、システムは Qt %2 です。quickshell パッケージを再ビルドするまでシェルが落ちることがあります。SparkFrost の tools/rebuild-quickshell.sh を実行するか新しいパッケージを待ち、シェルを再起動してください。"
            },
            "healthBrokenTitle": {
                ro: "Quickshell nu mai pornește",
                en: "Quickshell no longer starts",
                ja: "Quickshell が起動しません"
            },
            "healthBrokenBody": {
                ro: "Quickshell-ul instalat nu mai poate porni (de obicei după o actualizare de Qt). Shell-ul de acum merge mai departe: nu-l reporni și nu te deconecta până nu se recompilează pachetul quickshell (tools/rebuild-quickshell.sh din SparkFrost).",
                en: "The installed Quickshell can no longer start (usually after a Qt update). The running shell carries on: do not restart it or log out until the quickshell package is rebuilt (tools/rebuild-quickshell.sh from SparkFrost).",
                ja: "インストール済みの Quickshell が起動できません（多くは Qt の更新後）。今のシェルは動き続けます。quickshell パッケージを再ビルドするまで（SparkFrost の tools/rebuild-quickshell.sh）、再起動やログアウトはしないでください。"
            },
            "healthStaleTitle": {
                ro: "O actualizare a schimbat Qt sub shell",
                en: "An update changed Qt under the shell",
                ja: "更新でシェルの Qt が変わりました"
            },
            "healthStaleBody": {
                ro: "Qt sau Quickshell s-au actualizat cât rula shell-ul. Repornește-l ca să încarce fișierele noi; altfel poate cădea când deschide ceva nou.",
                en: "Qt or Quickshell was updated while the shell ran. Restart it so it loads the new files; otherwise it can crash when it opens something new.",
                ja: "シェルの実行中に Qt または Quickshell が更新されました。新しいファイルを読み込むよう再起動してください。そのままだと、新しいものを開いた時に落ちることがあります。"
            },
            "tagLive": {
                ro: "ETICHETA TA, PE VIU",
                en: "YOUR TAG, LIVE",
                ja: "あなたのタグ（ライブ）"
            },
            "tagMine": {
                ro: "Etichetele tale",
                en: "Your tags",
                ja: "あなたのタグ"
            },
            "tagPlain": {
                ro: "Simplă",
                en: "Plain",
                ja: "シンプル"
            },
            "tagTemplates": {
                ro: "Șabloane",
                en: "Templates",
                ja: "テンプレート"
            },
            "tagTemplatesDesc": {
                ro: "Un clic pe un șablon face din el o etichetă a ta, pe care o poți schimba oricât.",
                en: "Click a template to make it one of your tags, then change it as much as you like.",
                ja: "テンプレートをクリックすると自分のタグになり、自由に変更できます。"
            },
            "tagShape": {
                ro: "Forma",
                en: "Shape",
                ja: "形"
            },
            "tagScene": {
                ro: "Peisajul",
                en: "The scene",
                ja: "情景"
            },
            "tagSceneDesc": {
                ro: "Ce e pictat în etichetă, viu; ce stă în stânga trece puțin peste margine",
                en: "What is painted inside, alive; what stands at the left rises over the edge",
                ja: "タグの中の動く絵。左の主役は縁から少しはみ出します"
            },
            "scene_none": {
                ro: "Fără",
                en: "None",
                ja: "なし"
            },
            "scene_torii": {
                ro: "Poarta torii",
                en: "Torii gate",
                ja: "鳥居"
            },
            "scene_redsun": {
                ro: "Soare și valuri",
                en: "Sun and waves",
                ja: "日の出と波"
            },
            "scene_bamboo": {
                ro: "Bambus în ceață",
                en: "Misty bamboo",
                ja: "霧の竹林"
            },
            "scene_polar": {
                ro: "Noapte polară",
                en: "Polar night",
                ja: "極夜"
            },
            "scene_galaxy": {
                ro: "Galaxie",
                en: "Galaxy",
                ja: "銀河"
            },
            "scene_moon": {
                ro: "Lună peste brazi",
                en: "Moon over pines",
                ja: "月と松林"
            },
            "tagTrim": {
                ro: "Cât de bogată",
                en: "How rich",
                ja: "枠の濃さ"
            },
            "tagTrimDesc": {
                ro: "Cât se vede din ramă și cât crește",
                en: "How much of the frame shows and grows",
                ja: "枠の見え方と広がり"
            },
            "tagYours": {
                ro: "Textul tău",
                en: "Your words",
                ja: "あなたの言葉"
            },
            "tagShelf_ryoku": {
                ro: "În stilul Ryoku",
                en: "In the Ryoku style",
                ja: "Ryokuスタイル"
            },
            "tagShelf_sparkfrost": {
                ro: "În stilul SparkFrost",
                en: "In the SparkFrost style",
                ja: "SparkFrostスタイル"
            },
            "tagShelf_simple": {
                ro: "Mai simple",
                en: "Simpler ones",
                ja: "シンプル"
            },
            "tagShelf_blank": {
                ro: "Ale tale: apasă una și scrie ce vrei în căsuța de sus. Prima e Ryoku, a doua SparkFrost",
                en: "Yours: click one and write what you want in the box above. The first is Ryoku, the second SparkFrost",
                ja: "自由に作るタグ。言葉も効果もお好みで。1つ目はRyoku、2つ目はSparkFrost"
            },
            "fxgRyoku": {
                ro: "Pădurea roșie",
                en: "The red forest",
                ja: "紅の森"
            },
            "fxgFrost": {
                ro: "Cerul de nord",
                en: "The northern sky",
                ja: "北の空"
            },
            "fxgLight": {
                ro: "Lumină și muzică",
                en: "Light and music",
                ja: "光と音楽"
            },
            "fxgWords": {
                ro: "Literele",
                en: "The letters",
                ja: "文字"
            },
            "fx_rays": {
                ro: "Raze de lumină",
                en: "Rays of light",
                ja: "光芒"
            },
            "fx_raysDesc": {
                ro: "Fâșii de lumină printre copaci",
                en: "Shafts of light through trees",
                ja: "木漏れ日の光の筋"
            },
            "fx_maple": {
                ro: "Frunze de arțar",
                en: "Maple leaves",
                ja: "紅葉"
            },
            "fx_mapleDesc": {
                ro: "Cad și se rotesc în jurul etichetei",
                en: "They fall and turn round the tag",
                ja: "タグの周りを舞い落ちます"
            },
            "fx_petals": {
                ro: "Petale",
                en: "Petals",
                ja: "花びら"
            },
            "fx_petalsDesc": {
                ro: "Petale de cireș duse de vânt",
                en: "Cherry petals on the wind",
                ja: "風に舞う桜の花びら"
            },
            "fx_water": {
                ro: "Apă",
                en: "Water",
                ja: "水面"
            },
            "fx_waterDesc": {
                ro: "Sclipiri pe o apă la baza etichetei",
                en: "Glints on water at its foot",
                ja: "足元の水面のきらめき"
            },
            "fx_embers": {
                ro: "Jar",
                en: "Embers",
                ja: "火の粉"
            },
            "fx_embersDesc": {
                ro: "Scântei calde care urcă",
                en: "Warm sparks that rise",
                ja: "立ちのぼる火の粉"
            },
            "fx_slash": {
                ro: "Tăietură",
                en: "Slash",
                ja: "斬撃"
            },
            "fx_slashDesc": {
                ro: "O lamă trece prin etichetă din când în când",
                en: "A blade cuts across now and then",
                ja: "ときどき刃が走ります"
            },
            "fx_ink": {
                ro: "Pensulă",
                en: "Brush",
                ja: "筆"
            },
            "fx_inkDesc": {
                ro: "O urmă de pensulă uscată în jur",
                en: "A dry brush stroke round it",
                ja: "周りにかすれた筆の跡"
            },
            "fx_veil": {
                ro: "Perdele de auroră",
                en: "Aurora curtains",
                ja: "オーロラの幕"
            },
            "fx_veilDesc": {
                ro: "Aurora stă deasupra etichetei",
                en: "Aurora stands over the tag",
                ja: "タグの上に立つオーロラ"
            },
            "fx_stars": {
                ro: "Cer înstelat",
                en: "Starry sky",
                ja: "星空"
            },
            "fx_starsDesc": {
                ro: "Steluțe care pâlpâie înăuntru",
                en: "Small stars that twinkle inside",
                ja: "中で瞬く小さな星"
            },
            "fx_meteor": {
                ro: "Stea căzătoare",
                en: "Falling star",
                ja: "流れ星"
            },
            "fx_meteorDesc": {
                ro: "Trece cu coadă, la câteva secunde",
                en: "Crosses with its tail every few seconds",
                ja: "数秒ごとに尾を引いて流れます"
            },
            "fx_snow": {
                ro: "Ninsoare",
                en: "Snow",
                ja: "雪"
            },
            "fx_snowDesc": {
                ro: "Fulgi moi care coboară",
                en: "Soft flakes coming down",
                ja: "やわらかく降る雪"
            },
            "fx_constel": {
                ro: "Constelație",
                en: "Constellation",
                ja: "星座"
            },
            "fx_constelDesc": {
                ro: "Stele legate una câte una",
                en: "Stars joined one by one",
                ja: "星を一つずつ結びます"
            },
            "fx_mist": {
                ro: "Ceață",
                en: "Mist",
                ja: "霧"
            },
            "fx_mistDesc": {
                ro: "Plutește la baza etichetei",
                en: "Drifts along its foot",
                ja: "足元を漂う霧"
            },
            "fx_beat": {
                ro: "Pe bas",
                en: "On the bass",
                ja: "低音"
            },
            "fx_beatDesc": {
                ro: "Se umflă și luminează cu muzica",
                en: "Swells and lights with the music",
                ja: "音楽の低音で膨らみ光ります"
            },
            "fx_shine": {
                ro: "Lumină pe litere",
                en: "Light on the letters",
                ja: "文字の光"
            },
            "fx_shineDesc": {
                ro: "O lumină trece literă cu literă",
                en: "A light runs letter by letter",
                ja: "光が一文字ずつ走ります"
            },
            "fx_decode": {
                ro: "Descifrare",
                en: "Decoding",
                ja: "解読"
            },
            "fx_decodeDesc": {
                ro: "Literele se refac din semne japoneze",
                en: "The letters form out of kana",
                ja: "カナから文字が現れます"
            },
            "tagFrame": {
                ro: "Rama",
                en: "The frame",
                ja: "枠"
            },
            "tagFrameDesc": {
                ro: "Toate ramele, chiar pe eticheta ta. Un clic o pune",
                en: "Every frame, shown on your own tag. Click one to put it on",
                ja: "すべての枠を今のタグで表示。クリックで付けます"
            },
            "frame_none": {
                ro: "Fără",
                en: "None",
                ja: "なし"
            },
            "frame_line": {
                ro: "Linie fină",
                en: "Fine line",
                ja: "細線"
            },
            "frame_corners": {
                ro: "Colțuri de metal",
                en: "Metal ends",
                ja: "金属の角"
            },
            "frame_brush": {
                ro: "Pensulă",
                en: "Brush",
                ja: "筆"
            },
            "frame_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "frame_gold": {
                ro: "Aur crăpat",
                en: "Gold cracks",
                ja: "金継ぎ"
            },
            "frame_blossom": {
                ro: "Creangă înflorită",
                en: "Blossom twig",
                ja: "花の枝"
            },
            "frame_rope": {
                ro: "Sfoară",
                en: "Rope",
                ja: "縄"
            },
            "frame_neon": {
                ro: "Neon",
                en: "Neon",
                ja: "ネオン"
            },
            "frame_lacquer": {
                ro: "Lac",
                en: "Lacquer",
                ja: "漆"
            },
            "frame_dial": {
                ro: "Astrolab",
                en: "Astrolabe",
                ja: "天文盤"
            },
            "frame_lava": {
                ro: "Lavă",
                en: "Lava",
                ja: "溶岩"
            },
            "frame_wings": {
                ro: "Aripi",
                en: "Wings",
                ja: "翼"
            },
            "tagTab_look": {
                ro: "Modele",
                en: "Looks",
                ja: "見本"
            },
            "tagTab_colour": {
                ro: "Culori",
                en: "Colours",
                ja: "色"
            },
            "tagTab_form": {
                ro: "Formă și ramă",
                en: "Shape and frame",
                ja: "形と枠"
            },
            "tagTab_text": {
                ro: "Scris",
                en: "Writing",
                ja: "文字"
            },
            "tagTab_fx": {
                ro: "Efecte",
                en: "Effects",
                ja: "効果"
            },
            "tagMore": {
                ro: "Mai multe reglaje",
                en: "More settings",
                ja: "詳しい設定"
            },
            "tagLess": {
                ro: "Mai puține",
                en: "Fewer",
                ja: "閉じる"
            },
            "tagOther": {
                ro: "Arată și celălalt stil",
                en: "Show the other style too",
                ja: "もう一方のスタイルも表示"
            },
            "tagMany": {
                ro: "Mai multe etichete deodată, copiere, ștergere",
                en: "Several tags at once, copy, delete",
                ja: "複数のタグ・複製・削除"
            },
            "tagFxOn": {
                ro: "Pornite acum",
                en: "On now",
                ja: "現在オン"
            },
            "tagFxNone": {
                ro: "Niciun efect pornit",
                en: "No effect is on",
                ja: "効果はオフです"
            },
            "tagFxHint": {
                ro: "Un clic pe un efect îl pornește sau îl oprește. Ține mouse-ul pe el ca să-l vezi în mișcare.",
                en: "A click turns an effect on or off. Hold the mouse over one to see it move.",
                ja: "クリックでオン・オフ。マウスを重ねると動きを確認できます。"
            },
            "tagFrameColor": {
                ro: "Culoarea ramei",
                en: "The frame's colour",
                ja: "枠の色"
            },
            "tagFrameColorDesc": {
                ro: "Aleasă de tine sau singură, după etichetă",
                en: "Picked by you, or by itself after the tag",
                ja: "自分で選ぶか、タグに合わせて自動"
            },
            "tagColorAuto2": {
                ro: "Automată",
                en: "Automatic",
                ja: "自動"
            },
            "tagThird": {
                ro: "Lumina peisajului",
                en: "The scene's light",
                ja: "情景の光"
            },
            "tagFile": {
                ro: "Etichetele tale, într-un fișier",
                en: "Your tags, in a file",
                ja: "タグをファイルに"
            },
            "tagFileDesc": {
                ro: "Salvează tot ce ai ales aici: etichetele, efectele, cele de alături și panglica. Le încarci oricând, pe orice calculator",
                en: "Saves all you chose here: tags, effects, the ones beside and the ribbon. Load it any time, on any computer",
                ja: "ここで選んだタグ、効果、並べるタグ、リボンを保存。いつでも、どのパソコンでも読み込めます"
            },
            "tagFileLoad": {
                ro: "Încarcă",
                en: "Load",
                ja: "読み込む"
            },
            "tagFileTaken": {
                ro: "Încărcate: arată ca în fișier",
                en: "Loaded: it looks as in the file",
                ja: "読み込みました"
            },
            "tagFileNo": {
                ro: "Nu s-a putut: fișierul lipsește sau nu are etichete",
                en: "That did not work: the file is missing or holds no tags",
                ja: "ファイルがないか、タグがありません"
            },
            "tagFileNone": {
                ro: "Încă niciun fișier salvat. Dacă ai unul în altă parte, scrie aici unde e",
                en: "No saved file yet. If you have one elsewhere, write here where it is",
                ja: "保存したファイルはまだありません。別の場所にある場合はここに入力"
            },
            "tagExtraNone": {
                ro: "Aici apar celelalte etichete ale tale, când ai mai multe diferite",
                en: "Your other tags appear here once you have more, each different",
                ja: "別のタグを作るとここに表示されます"
            },
            "tagThirdOff": {
                ro: "Pentru etichetele cu peisaj; a ta nu are acum",
                en: "For tags with a scene; yours has none now",
                ja: "情景のある札用です（今は情景なし）"
            },
            "tagThirdDesc": {
                ro: "Aurora, soarele, nebuloasa, luna: de aici își ia culoarea",
                en: "Aurora, sun, nebula, moon: this gives them their colour",
                ja: "オーロラ、太陽、星雲、月の色"
            },
            "tone_auto": {
                ro: "Automat: se ia după culorile shell-ului și wallpaper",
                en: "Automatic: follows the shell's colours and the wallpaper",
                ja: "自動:シェルと壁紙の色に合わせる"
            },
            "tagShapeDesc": {
                ro: "Conturul etichetei: opt forme",
                en: "The tag's outline: eight shapes",
                ja: "タグの輪郭、8種類"
            },
            "shape_capsule": {
                ro: "Capsulă",
                en: "Capsule",
                ja: "カプセル"
            },
            "shape_ribbon": {
                ro: "Panglică",
                en: "Ribbon",
                ja: "リボン"
            },
            "shape_diamond": {
                ro: "Romb",
                en: "Diamond",
                ja: "ひし形"
            },
            "shape_shard": {
                ro: "Ciob",
                en: "Shard",
                ja: "欠片"
            },
            "shape_cut": {
                ro: "Colțuri tăiate",
                en: "Cut corners",
                ja: "角切り"
            },
            "tagColors": {
                ro: "Culorile",
                en: "Colours",
                ja: "色"
            },
            "tagColorsDesc": {
                ro: "Automat (merge după tema și wallpaperul tău), un ton gata făcut sau culorile tale de mai jos",
                en: "Automatic (goes with your theme and wallpaper), a ready tone, or your own colours below",
                ja: "自動(テーマと壁紙に合わせる)、用意された色、または下で自分の色"
            },
            "tone_custom": {
                ro: "Proprii",
                en: "Your own",
                ja: "カスタム"
            },
            "tone_wallpaper": {
                ro: "Din wallpaper",
                en: "From the wallpaper",
                ja: "壁紙から"
            },
            "tagLeft": {
                ro: "Culoarea umbrelor",
                en: "The shadows",
                ja: "影の色"
            },
            "tagLeftDesc": {
                ro: "Partea adâncă; alegi una și restul rămân cum le vezi",
                en: "The deep part; pick one and the others stay as they are",
                ja: "深い部分。一つ選んでも他はそのまま"
            },
            "tagRight": {
                ro: "Culoarea principală",
                en: "The main colour",
                ja: "主な色"
            },
            "tagRightDesc": {
                ro: "Partea luminoasă; dă și strălucirea și frunzele",
                en: "The bright part; also the glow and the leaves",
                ja: "明るい部分。光や葉の色にも"
            },
            "tagIcon": {
                ro: "Iconița",
                en: "Icon",
                ja: "アイコン"
            },
            "tagIconDesc": {
                ro: "Steaua jocului, un emoji sau o poză ori un GIF mic",
                en: "The game's star, an emoji, or a small picture or GIF",
                ja: "星、絵文字、または小さな画像・GIF"
            },
            "icon_star": {
                ro: "Stea",
                en: "Star",
                ja: "星"
            },
            "icon_emoji": {
                ro: "Emoji",
                en: "Emoji",
                ja: "絵文字"
            },
            "icon_image": {
                ro: "Poză",
                en: "Picture",
                ja: "画像"
            },
            "icon_none": {
                ro: "Fără",
                en: "None",
                ja: "なし"
            },
            "tagImageHint": {
                ro: "O poză sau un GIF",
                en: "A picture or a GIF",
                ja: "画像またはGIF"
            },
            "tagOutline": {
                ro: "Contur",
                en: "Outline",
                ja: "輪郭"
            },
            "tagOutlineDesc": {
                ro: "Linia albă de pe margine",
                en: "The white line on the edge",
                ja: "縁の白い線"
            },
            "tagGlow": {
                ro: "Strălucire",
                en: "Glow",
                ja: "光彩"
            },
            "tagGlowDesc": {
                ro: "Lumina din jurul etichetei",
                en: "The light round the tag",
                ja: "タグの周りの光"
            },
            "tagEffects": {
                ro: "Efecte, pe straturi",
                en: "Effects, in layers",
                ja: "エフェクト（重ねがけ）"
            },
            "tagEffectsDesc": {
                ro: "Pornește oricâte deodată; fiecare are viteza, puterea și culoarea lui (A: culoarea etichetei). Se mișcă doar cât eticheta se vede.",
                en: "Turn on as many as you like; each has its own speed, strength and colour (A: the tag's colour). They move only while the tag is seen.",
                ja: "いくつでも重ねられます。速さ・強さ・色は個別（A：タグの色）。タグが見えている間だけ動きます。"
            },
            "tagSpeed": {
                ro: "Viteză",
                en: "Speed",
                ja: "速さ"
            },
            "tagAmount": {
                ro: "Putere",
                en: "Strength",
                ja: "強さ"
            },
            "tagColorAuto": {
                ro: "Culoarea etichetei",
                en: "The tag's colour",
                ja: "タグの色"
            },
            "tagDuplicate": {
                ro: "Duplică",
                en: "Duplicate",
                ja: "複製"
            },
            "tagDelete": {
                ro: "Șterge eticheta",
                en: "Delete the tag",
                ja: "タグを削除"
            },
            "fx_frost": {
                ro: "Gheață pe margini",
                en: "Frost on the edges",
                ja: "縁の霜"
            },
            "fx_frostDesc": {
                ro: "Cristale care cresc și se retrag",
                en: "Crystals that grow and recede",
                ja: "伸び縮みする結晶"
            },
            "fx_sweep": {
                ro: "Lumină care trece",
                en: "Passing light",
                ja: "走る光"
            },
            "fx_sweepDesc": {
                ro: "O rază peste etichetă, din când în când",
                en: "A beam over the tag now and then",
                ja: "時々タグを横切る光"
            },
            "fx_sparks": {
                ro: "Scântei",
                en: "Sparks",
                ja: "きらめき"
            },
            "fx_sparksDesc": {
                ro: "Stele mici care sclipesc în jur",
                en: "Small stars twinkling round it",
                ja: "周りで瞬く小さな星"
            },
            "fx_pulse": {
                ro: "Puls",
                en: "Pulse",
                ja: "脈動"
            },
            "fx_pulseDesc": {
                ro: "Eticheta și lumina ei respiră",
                en: "The tag and its light breathe",
                ja: "タグと光が呼吸する"
            },
            "fx_flow": {
                ro: "Degrade care curge",
                en: "Flowing gradient",
                ja: "流れるグラデーション"
            },
            "fx_flowDesc": {
                ro: "Culorile curg de-a lungul ei",
                en: "The colours flow along it",
                ja: "色がタグに沿って流れる"
            },
            "fx_aurora": {
                ro: "Aurora",
                en: "Aurora",
                ja: "オーロラ"
            },
            "fx_auroraDesc": {
                ro: "Benzi de auroră trec prin ea",
                en: "Bands of aurora drift through",
                ja: "オーロラの帯が漂う"
            },
            "fx_wave": {
                ro: "Text în val",
                en: "Waving text",
                ja: "波打つ文字"
            },
            "fx_waveDesc": {
                ro: "Literele urcă și coboară pe rând",
                en: "The letters rise and fall in turn",
                ja: "文字が順に上下する"
            },
            "fx_glitch": {
                ro: "Glitch",
                en: "Glitch",
                ja: "グリッチ"
            },
            "fx_glitchDesc": {
                ro: "Textul se rupe o clipă în culori",
                en: "The text tears into colours for a moment",
                ja: "文字が一瞬色ずれする"
            },
            "secPlates": {
                ro: "Panouri",
                en: "Panels",
                ja: "パネル"
            },
            "plateFlare": {
                ro: "Steaua de la deschidere",
                en: "The opening flare",
                ja: "開く時の星"
            },
            "plateFlareDesc": {
                ro: "Steaua în patru raze care se aprinde de unde s-a deschis panoul",
                en: "The four-point star that lights up where the panel opened from",
                ja: "パネルが開いた場所に灯る四芒星"
            },
            "plateGrow": {
                ro: "Gheața care crește",
                en: "Frost growing in",
                ja: "伸びる霜"
            },
            "plateGrowDesc": {
                ro: "La deschidere, gheața crește dinspre margini și colțuri",
                en: "When a panel opens, frost grows in from its edges and corners",
                ja: "開く時に縁と角から霜が伸びる"
            },
            "plateRunners": {
                ro: "Lumini pe contur",
                en: "Lights round the outline",
                ja: "縁を走る光"
            },
            "plateRunnersDesc": {
                ro: "Două puncte de lumină aleargă pe margine la deschidere",
                en: "Two points of light run round the edge as it opens",
                ja: "開く時に二つの光が縁を走る"
            },
            "plateOpenSpeed": {
                ro: "Viteza deschiderii",
                en: "Opening speed",
                ja: "開く速さ"
            },
            "plateOpenSpeedDesc": {
                ro: "Cât de repede se joacă efectele de deschidere, peste viteza generală",
                en: "How fast the opening effects play, on top of the general speed",
                ja: "開く演出の速さ（全体の速さに加えて）"
            },
            "sweepEvery": {
                ro: "Fasciculul, cam la câte secunde",
                en: "Beam about every",
                ja: "光の間隔"
            },
            "sweepEveryDesc": {
                ro: "În medie; trece mai des sau mai rar, ca să nu pară mecanic",
                en: "On average; it comes a little sooner or later so it never feels mechanical",
                ja: "平均。機械的に見えないよう少し前後します"
            },
            "sweepStrength": {
                ro: "Puterea fasciculului",
                en: "Beam strength",
                ja: "光の強さ"
            },
            "sweepStrengthDesc": {
                ro: "Cât de luminos trece prin geam",
                en: "How bright it passes through the glass",
                ja: "ガラスを通る光の明るさ"
            },
            "sweepColor": {
                ro: "Culoarea fasciculului",
                en: "Beam colour",
                ja: "光の色"
            },
            "sweepColorDesc": {
                ro: "Alb dacă nu alegi alta",
                en: "White unless you pick another",
                ja: "選ばなければ白"
            },
            "plateRim": {
                ro: "Lumina de pe muchie",
                en: "Edge light",
                ja: "縁の光"
            },
            "plateRimDesc": {
                ro: "Linia luminoasă de pe muchia de sus a fiecărui panou",
                en: "The bright line on the top edge of every panel",
                ja: "各パネル上端の明るい線"
            },
            "white": {
                ro: "Alb",
                en: "White",
                ja: "白"
            },
            "crashRow": {
                ro: "Căderi în ultimele 14 zile",
                en: "Crashes in the last 14 days",
                ja: "直近14日のクラッシュ"
            },
            "crashNone": {
                ro: "Niciuna. Rapoartele Quickshell de cădere sunt citite la pornire și după fiecare actualizare.",
                en: "None. Quickshell's crash reports are read at start and after every update.",
                ja: "なし。Quickshell のクラッシュ報告は起動時と更新のたびに確認します。"
            },
            "crashLast": {
                ro: "%1 în total; ultima pe %2 (%3). Raportul e în ~/.cache/quickshell/crashes.",
                en: "%1 in all; the last on %2 (%3). The report is in ~/.cache/quickshell/crashes.",
                ja: "合計 %1 回。最後は %2（%3）。報告は ~/.cache/quickshell/crashes にあります。"
            },
            "clockFlourish": {
                ro: "Clipa minutului",
                en: "The minute turning",
                ja: "分の切り替わり"
            },
            "clockFlourishDesc": {
                ro: "La fiecare minut nou, o lumină scurtă în spatele orei și o sclipire pe semilune",
                en: "Each new minute, a brief light behind the time and a glint on the crescents",
                ja: "毎分、時刻の後ろに短い光と三日月のきらめき"
            },
            "scenes": {
                ro: "Scena vie",
                en: "Living scene",
                ja: "動く情景"
            },
            "scenesDesc": {
                ro: "Cerul din spatele panourilor, al Setărilor și al notificărilor; se înclină puțin după cursor",
                en: "The sky behind the panels, the settings and the notifications; it leans a little after the pointer",
                ja: "パネル・設定・通知の背後の空。ポインターに少し寄り添います"
            },
            "sceneStars": {
                ro: "Stele și praf",
                en: "Stars and dust",
                ja: "星とちり"
            },
            "sceneStarsDesc": {
                ro: "Stele pe trei adâncimi, care sclipesc, și praf de lumină",
                en: "Twinkling stars at three depths, and motes of light",
                ja: "三層の瞬く星と光のちり"
            },
            "sceneOrbits": {
                ro: "Constelația",
                en: "The constellation",
                ja: "星座"
            },
            "sceneOrbitsDesc": {
                ro: "Stelele de metal și orbitele de pe margine",
                en: "The metal stars and the orbits along the edge",
                ja: "縁の金属の星と軌道"
            },
            "sceneHaze": {
                ro: "Nebuloasa",
                en: "The nebula",
                ja: "星雲"
            },
            "sceneHazeDesc": {
                ro: "Norii care plutesc în culoarea de accent",
                en: "Clouds that drift in the accent colour",
                ja: "アクセント色で漂う雲"
            },
            "statDials": {
                ro: "Cadrane la cifre",
                en: "Ring gauges",
                ja: "リングゲージ"
            },
            "statDialsDesc": {
                ro: "Procesorul, memoria, placa video și temperatura, în inele care se umplu",
                en: "Processor, memory, GPU and temperature in rings that fill",
                ja: "CPU・メモリ・GPU・温度を満ちるリングで"
            },
            "secThemes": {
                ro: "Teme",
                en: "Themes",
                ja: "テーマ"
            },
            "themeIce": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "themeRyoku": {
                ro: "Ryoku",
                en: "Ryoku",
                ja: "力"
            },
            "themeAurora": {
                ro: "Auroră",
                en: "Aurora",
                ja: "オーロラ"
            },
            "themeWinter": {
                ro: "Iarnă",
                en: "Winter",
                ja: "冬"
            },
            "themeAstral": {
                ro: "Astral",
                en: "Astral",
                ja: "星界"
            },
            "themeQuiet": {
                ro: "Liniștit",
                en: "Quiet",
                ja: "静寂"
            },
            "themeMine": {
                ro: "Tema mea",
                en: "My theme",
                ja: "マイテーマ"
            },
            "themeName": {
                ro: "Nume",
                en: "Name",
                ja: "名前"
            },
            "themeSave": {
                ro: "Salvează aspectul de acum",
                en: "Save this look",
                ja: "今の見た目を保存"
            },
            "themeSaveDesc": {
                ro: "Culori, forme, efecte și mișcare, sub un nume al tău",
                en: "Colours, shapes, effects and motion, under a name of yours",
                ja: "色・形・効果・動きを名前を付けて保存"
            },
            "themeUndo": {
                ro: "Cum era",
                en: "Undo",
                ja: "元に戻す"
            },
            "themeFetch": {
                ro: "Temă dintr-un fișier",
                en: "Theme from a file",
                ja: "ファイルからテーマ"
            },
            "themeFetchDesc": {
                ro: "Un fișier de temă schimbă doar aspectul și nu conține date despre tine",
                en: "A theme file changes only the look and holds nothing about you",
                ja: "テーマファイルは見た目だけを変え、個人情報は含みません"
            },
            "themeGiven": {
                ro: "Salvată în %1",
                en: "Saved to %1",
                ja: "%1 に保存しました"
            },
            "themeTaken": {
                ro: "Adăugată la temele tale",
                en: "Added to your themes",
                ja: "テーマに追加しました"
            },
            "themeFull": {
                ro: "Ai deja %1 teme salvate; scoate una ca să intre alta",
                en: "You already keep %1 themes; remove one to make room",
                ja: "保存できるテーマは %1 個までです。どれかを削除してください"
            },
            "themeFailed": {
                ro: "Nu s-a putut: fișierul lipsește sau nu e o temă",
                en: "That did not work: the file is missing or is not a theme",
                ja: "ファイルがないか、テーマではありません"
            },
            "secGameLog": {
                ro: "Jurnal și consum",
                en: "Journal and cost",
                ja: "記録と負荷"
            },
            "gameLog": {
                ro: "Ține minte cât joci",
                en: "Keep play time",
                ja: "プレイ時間を記録"
            },
            "gameLogDesc": {
                ro: "Numără cât timp jocul e în față; rămâne doar pe calculatorul ăsta",
                en: "Counts while the game is in front; stays on this computer only",
                ja: "ゲームが前面にある間だけ計測し、このパソコンにのみ保存"
            },
            "gameLogEmpty": {
                ro: "Încă nimic: pornește un joc",
                en: "Nothing yet: start a game",
                ja: "まだありません。ゲームを始めましょう"
            },
            "gameLogWeek": {
                ro: "%1 în ultimele șapte zile",
                en: "%1 in the last seven days",
                ja: "過去7日間で %1"
            },
            "gameLogClear": {
                ro: "Șterge jurnalul",
                en: "Clear the journal",
                ja: "記録を消去"
            },
            "lnHours": {
                ro: "Jucat %1",
                en: "Played %1",
                ja: "プレイ時間 %1"
            },
            "clipKeep": {
                ro: "Lucruri copiate",
                en: "Copied things",
                ja: "コピー履歴"
            },
            "clipKeepDesc": {
                ro: "Ultimele 40 de texte și imagini, pe o pagină a lansatorului. Stau doar în memorie; ce marchează un program de parole ca secret nu se reține",
                en: "The last 40 texts and pictures, on a launcher page. Kept in memory only; what a password manager marks as secret is left out",
                ja: "直近40件の文字と画像をランチャーに表示。メモリ内のみに保持し、パスワード管理ソフトの秘密は除外"
            },
            "clipMissing": {
                ro: "Lipsește programul wl-clipboard; instalează-l și pornește din nou",
                en: "The wl-clipboard program is missing; install it and turn this on again",
                ja: "wl-clipboard がありません。インストールして再度オンに"
            },
            "clipPicture": {
                ro: "Imagine",
                en: "Picture",
                ja: "画像"
            },
            "clipEmpty": {
                ro: "Nimic copiat încă",
                en: "Nothing copied yet",
                ja: "まだ何もコピーされていません"
            },
            "clipClear": {
                ro: "Uită tot",
                en: "Forget everything",
                ja: "すべて消去"
            },
            "clipAgain": {
                ro: "Copiază din nou",
                en: "Copy again",
                ja: "もう一度コピー"
            },
            "clipDrop": {
                ro: "Uită",
                en: "Forget",
                ja: "消去"
            },
            "lnTab_copied": {
                ro: "Copiate",
                en: "Copied",
                ja: "コピー"
            },
            "lnKind_copy": {
                ro: "copiat",
                en: "copied",
                ja: "コピー"
            },
            "save": {
                ro: "Salvează",
                en: "Save",
                ja: "保存"
            },
            "lockAsk": {
                ro: "Parola",
                en: "Password",
                ja: "パスワード"
            },
            "lockBusy": {
                ro: "Se verifică…",
                en: "Checking…",
                ja: "確認中…"
            },
            "lockOther": {
                ro: "Alt utilizator",
                en: "Another user",
                ja: "別のユーザー"
            },
            "lockWrong": {
                ro: "Parola nu e bună",
                en: "Wrong password",
                ja: "パスワードが違います"
            },
            "lockBroken": {
                ro: "Verificarea parolei nu merge; încearcă din nou",
                en: "The password cannot be checked; try again",
                ja: "パスワードを確認できません。もう一度お試しください"
            },
            "lockOwn": {
                ro: "Ecranul de blocare SparkFrost",
                en: "SparkFrost's lock screen",
                ja: "SparkFrostのロック画面"
            },
            "lockOwnDesc": {
                ro: "Blocarea din panou și din lansator îl folosește pe al nostru în locul celui instalat",
                en: "Locking from the panel and the launcher uses ours instead of the one installed",
                ja: "パネルとランチャーからのロックに専用画面を使用"
            },
            "lockBreak": {
                ro: "Ecranul de blocare se sparge",
                en: "The lock screen breaks open",
                ja: "ロック画面が砕ける"
            },
            "lockBreakDesc": {
                ro: "După parola bună: gheață spartă și valuri care se dau la o parte, sau patru tăieturi de katana în ediția Ryoku",
                en: "After the right password: breaking ice and parting waves, or four cuts of a katana in the Ryoku edition",
                ja: "解除後、氷が砕けて波が左右に開く。Ryoku版では刀が四度斬る"
            },
            "lockName": {
                ro: "Numele tău la intrare",
                en: "Your name when you enter",
                ja: "入るときに名前を表示"
            },
            "lockNameDesc": {
                ro: "Un logo cu numele din Identitate, pe tema ediției alese",
                en: "A logo with the name from Identity, in the chosen edition's look",
                ja: "「プロフィール」の名前をテーマに合わせたロゴで表示"
            },
            "lockTry": {
                ro: "Vezi",
                en: "Play",
                ja: "再生"
            },
            "welcomeBack": {
                ro: "Bine ai revenit",
                en: "Welcome back",
                ja: "おかえりなさい"
            },
            "lockRyokuDesc": {
                ro: "Se alege în Ryoku Settings → Lock screen",
                en: "Chosen in Ryoku Settings → Lock screen",
                ja: "Ryoku Settings → Lock screen で選択"
            },
            "hkFailed": {
                ro: "%1 nu a pornit",
                en: "%1 did not start",
                ja: "%1 を起動できません"
            },
            "hkGame": {
                ro: "Jocul",
                en: "The game",
                ja: "ゲーム"
            },
            "hkStop": {
                ro: "Oprește jocul",
                en: "Stop the game",
                ja: "ゲームを終了"
            },
            "hkStarts": {
                ro: "Pornește…",
                en: "Starting…",
                ja: "起動中…"
            },
            "hkPlaying": {
                ro: "Se joacă",
                en: "Playing",
                ja: "プレイ中"
            },
            "dkLauncher": {
                ro: "Lansator",
                en: "Launcher",
                ja: "ランチャー"
            },
            "dkGames": {
                ro: "Jocuri",
                en: "Games",
                ja: "ゲーム"
            },
            "dkNoGames": {
                ro: "Aici apar jocurile instalate din Steam, Epic, GOG, Lutris și Hikari",
                en: "Games installed from Steam, Epic, GOG, Lutris and Hikari appear here",
                ja: "Steam、Epic、GOG、Lutris、Hikari のゲームがここに並びます"
            },
            "dkAgain": {
                ro: "Fereastră nouă",
                en: "New window",
                ja: "新しいウィンドウ"
            },
            "dkPin": {
                ro: "Ține în dock",
                en: "Keep in the dock",
                ja: "Dockに追加"
            },
            "dkUnpin": {
                ro: "Scoate din dock",
                en: "Remove from the dock",
                ja: "Dockから外す"
            },
            "dkCloseAll": {
                ro: "Închide toate ferestrele",
                en: "Close all windows",
                ja: "すべてのウィンドウを閉じる"
            },
            "dock": {
                ro: "Dock",
                en: "Dock",
                ja: "Dock"
            },
            "dockDesc": {
                ro: "Programele fixate și cele deschise, pe marginea ecranului",
                en: "Your pinned and open programs along the edge of the screen",
                ja: "固定したアプリと開いているアプリを画面の端に表示"
            },
            "dockEdge": {
                ro: "Unde stă",
                en: "Where it stands",
                ja: "位置"
            },
            "dockEdgeDesc": {
                ro: "Marginea ecranului",
                en: "The edge of the screen",
                ja: "画面のどの端に置くか"
            },
            "dkNever": {
                ro: "Niciodată",
                en: "Never",
                ja: "隠さない"
            },
            "dkWindows": {
                ro: "La ferestre",
                en: "With windows",
                ja: "ウィンドウ時"
            },
            "dkAlways": {
                ro: "Mereu",
                en: "Always",
                ja: "常に"
            },
            "dkBottom": {
                ro: "Jos",
                en: "Bottom",
                ja: "下"
            },
            "dkLeft": {
                ro: "Stânga",
                en: "Left",
                ja: "左"
            },
            "dkRight": {
                ro: "Dreapta",
                en: "Right",
                ja: "右"
            },
            "dkAuto": {
                ro: "Automat",
                en: "Auto",
                ja: "自動"
            },
            "dkTop": {
                ro: "Sus",
                en: "Top",
                ja: "上"
            },
            "dockSize": {
                ro: "Mărimea iconițelor",
                en: "Icon size",
                ja: "アイコンの大きさ"
            },
            "dockSizeDesc": {
                ro: "Se micșorează singure când nu mai încap",
                en: "They shrink by themselves when the row is full",
                ja: "入りきらないときは自動で縮小"
            },
            "dockHide": {
                ro: "Se ascunde singur",
                en: "Hides by itself",
                ja: "自動で隠す"
            },
            "dockHideDesc": {
                ro: "Revine când duci mouse-ul la margine. „La ferestre” îl lasă pe loc unde nu e nimic deschis",
                en: "Back when the pointer reaches the edge. “With windows” leaves it up where nothing is open",
                ja: "端にポインターを当てると戻ります。「ウィンドウ時」は何も開いていない画面では出たままです"
            },
            "dockMagnify": {
                ro: "Iconițele cresc sub mouse",
                en: "Icons grow under the pointer",
                ja: "ポインターの下でアイコンを拡大"
            },
            "dockMagnifyDesc": {
                ro: "Cea de sub mouse și vecinele ei",
                en: "The one under it and its neighbours",
                ja: "選んだアイコンとその隣を拡大"
            },
            "hikari": {
                ro: "Jocurile din Hikari",
                en: "Games from Hikari",
                ja: "Hikari のゲーム"
            },
            "hikariDesc": {
                ro: "Hikari pornește și oprește jocurile pe care le are, din lansator și din dock",
                en: "Hikari starts and stops the games it has, from the launcher and the dock",
                ja: "ランチャーとDockから Hikari のゲームを起動・終了"
            },
            "hikariOn": {
                ro: "Conectat: %1 jocuri",
                en: "Connected: %1 games",
                ja: "接続中：%1 本"
            },
            "tab_dock": {
                ro: "Dock și ferestre",
                en: "Dock & windows",
                ja: "Dockとウィンドウ"
            },
            "dockPageDesc": {
                ro: "Bara de aplicații și ecranul cu toate ferestrele",
                en: "The row of apps and the view of every window",
                ja: "アプリの並ぶDockと、全ウィンドウの一覧"
            },
            "secDock": {
                ro: "Dock",
                en: "Dock",
                ja: "Dock"
            },
            "tab_region": {
                ro: "Limbă și loc",
                en: "Language & place",
                ja: "言語と地域"
            },
            "regionDesc": {
                ro: "Limba interfeței, locul pentru vreme și unitățile",
                en: "The interface's language, where the weather is for, and its units",
                ja: "表示言語、天気の地域と単位"
            },
            "grpLook": {
                ro: "Cum arată",
                en: "Look",
                ja: "見た目"
            },
            "grpParts": {
                ro: "Părțile lui",
                en: "Parts",
                ja: "構成"
            },
            "grpDaily": {
                ro: "Al tău",
                en: "Yours",
                ja: "あなた"
            },
            "grpSystem": {
                ro: "Calculator",
                en: "Computer",
                ja: "パソコン"
            },
            "moreRows": {
                ro: "Mai multe",
                en: "More",
                ja: "詳細"
            },
            "lessRows": {
                ro: "Mai puține",
                en: "Fewer",
                ja: "閉じる"
            },
            "ckSunset": {
                ro: "Apus",
                en: "Sunset",
                ja: "日の入り"
            },
            "ckSunrise": {
                ro: "Răsărit",
                en: "Sunrise",
                ja: "日の出"
            },
            "tab_desk": {
                ro: "Pe ecran",
                en: "On screen",
                ja: "画面"
            },
            "deskPageDesc": {
                ro: "Ceas, GitHub, noutăți și bannerul tău cu notițe, plus playerul peste jocuri",
                en: "Clock, GitHub, news and your banner with notes, and the player over games",
                ja: "時計・GitHub・ニュース・メモ付きバナーと、ゲーム上のプレーヤー"
            },
            "secDesk": {
                ro: "Desktop",
                en: "Desktop",
                ja: "デスクトップ"
            },
            "secGit": {
                ro: "GitHub",
                en: "GitHub",
                ja: "GitHub"
            },
            "secNews": {
                ro: "Noutăți",
                en: "News",
                ja: "ニュース"
            },
            "secPlayer": {
                ro: "Player",
                en: "Player",
                ja: "プレーヤー"
            },
            "wgClock": {
                ro: "Ceas",
                en: "Clock",
                ja: "時計"
            },
            "wgClockDesc": {
                ro: "Cu anotimpul și vremea",
                en: "With season and weather",
                ja: "季節と天気つき"
            },
            "wgClockShape": {
                ro: "Forma ceasului",
                en: "The clock's shape",
                ja: "時計の形"
            },
            "wgClockShapeDesc": {
                ro: "Își ia culorile din temă sau din wallpaper",
                en: "Takes its colours from the theme or the wallpaper",
                ja: "色はテーマか壁紙に合わせます"
            },
            "wgShape_day": {
                ro: "Ziua",
                en: "Day",
                ja: "一日"
            },
            "wgShape_dial": {
                ro: "Cadran",
                en: "Dial",
                ja: "文字盤"
            },
            "wgShape_plate": {
                ro: "Placă",
                en: "Plate",
                ja: "札"
            },
            "wgGit": {
                ro: "GitHub",
                en: "GitHub",
                ja: "GitHub"
            },
            "wgGitDesc": {
                ro: "Anul tău în pătrățele",
                en: "Your year in squares",
                ja: "一年の活動"
            },
            "wgMe": {
                ro: "Banner și poză",
                en: "Banner and portrait",
                ja: "バナーと肖像"
            },
            "wgMeDesc": {
                ro: "Clic: notițe și știri",
                en: "Press: notes and news",
                ja: "押すとメモとニュース"
            },
            "secMe": {
                ro: "Bannerul de pe desktop",
                en: "The banner on the desktop",
                ja: "デスクトップのバナー"
            },
            "meBanner": {
                ro: "Imaginea bannerului",
                en: "The banner's picture",
                ja: "バナーの画像"
            },
            "meBannerDesc": {
                ro: "Gol: bannerul din profil; fără unul, peisajul ceasului.",
                en: "Empty: the profile's banner; without one, the clock's landscape.",
                ja: "空欄ならプロフィールのバナー、なければ時計の風景。"
            },
            "meBannerHint": {
                ro: "Bannerul din profil",
                en: "The profile's banner",
                ja: "プロフィールのバナー"
            },
            "meBannerY": {
                ro: "Ce se vede din imagine",
                en: "What part of it shows",
                ja: "見せる位置"
            },
            "meBannerYDesc": {
                ro: "0% partea de sus, 100% partea de jos.",
                en: "0% is its top, 100% its foot.",
                ja: "0% は上端、100% は下端。"
            },
            "meFrame": {
                ro: "Rama bannerului",
                en: "The banner's frame",
                ja: "バナーの枠"
            },
            "meFrameDesc": {
                ro: "Merge în jurul bannerului și al pozei.",
                en: "It goes round the banner and the portrait.",
                ja: "バナーと肖像を囲みます。"
            },
            "meFirst": {
                ro: "Ce apare la clic",
                en: "What a press opens",
                ja: "押すと開くもの"
            },
            "meFirstDesc": {
                ro: "La restul ajungi din butoanele de lângă poză.",
                en: "The buttons beside the portrait go to the rest.",
                ja: "ほかは肖像の横のボタンから。"
            },
            "meLast": {
                ro: "Ultima",
                en: "The last one",
                ja: "前回"
            },
            "me_notes": {
                ro: "Notițe",
                en: "Notes",
                ja: "メモ"
            },
            "me_news": {
                ro: "Știri",
                en: "News",
                ja: "ニュース"
            },
            "me_sites": {
                ro: "Site-uri",
                en: "Sites",
                ja: "サイト"
            },
            "meNew": {
                ro: "Notiță nouă",
                en: "New note",
                ja: "新しいメモ"
            },
            "meNotesHint": {
                ro: "Aici stau notițele tale. Fiecare are culoarea, hârtia și literele ei.",
                en: "Your notes live here, each with its own colour, paper and letters.",
                ja: "ここにメモが並びます。色も紙も文字もそれぞれに。"
            },
            "meSealed": {
                ro: "Fișierul cu notițe nu poate fi citit, așa că nu scriu peste el.",
                en: "The notes' file cannot be read, so nothing is written over it.",
                ja: "メモのファイルを読めないため、上書きしません。"
            },
            "meHidden": {
                ro: "Notițele sunt ascunse cât ești în direct.",
                en: "Notes are hidden while you stream.",
                ja: "配信中はメモを隠しています。"
            },
            "meFull": {
                ro: "Lista de notițe e plină. Șterge una ca să mai încapă.",
                en: "The list of notes is full. Delete one to make room.",
                ja: "メモがいっぱいです。1つ削除すると追加できます。"
            },
            "meLong": {
                ro: "Notița e plină: ce e în plus nu s-a scris.",
                en: "The note is full: the rest was not written.",
                ja: "メモの上限です。超えた分は書き込まれていません。"
            },
            "meNoted": {
                ro: "Pusă în notițe.",
                en: "Put in the notes.",
                ja: "メモに入れました。"
            },
            "meGone": {
                ro: "Notița a fost ștearsă.",
                en: "The note was deleted.",
                ja: "メモを削除しました。"
            },
            "meBack": {
                ro: "Adu-o înapoi",
                en: "Bring it back",
                ja: "元に戻す"
            },
            "meWrite": {
                ro: "Scrie aici…",
                en: "Write here…",
                ja: "ここに書く…"
            },
            "ghCopy": {
                ro: "Copiază",
                en: "Copy",
                ja: "コピー"
            },
            "mePin": {
                ro: "Ține-o sus",
                en: "Keep it on top",
                ja: "上に固定"
            },
            "meTodo": {
                ro: "Rând de bifat",
                en: "A line to tick",
                ja: "チェック項目"
            },
            "meSmaller": {
                ro: "Litere mai mici",
                en: "Smaller letters",
                ja: "文字を小さく"
            },
            "meLarger": {
                ro: "Litere mai mari",
                en: "Larger letters",
                ja: "文字を大きく"
            },
            "meAlign": {
                ro: "Alinierea",
                en: "Alignment",
                ja: "文字揃え"
            },
            "meBright": {
                ro: "Hârtie deschisă sau închisă",
                en: "Light or dark paper",
                ja: "明るい紙・暗い紙"
            },
            "meLook": {
                ro: "Culoare, hârtie, litere",
                en: "Colour, paper, letters",
                ja: "色・紙・文字"
            },
            "meCopyLink": {
                ro: "Copiază adresa",
                en: "Copy the address",
                ja: "アドレスをコピー"
            },
            "meToNotes": {
                ro: "Pune în notițe",
                en: "Put in the notes",
                ja: "メモに入れる"
            },
            "meSiteField": {
                ro: "Adresa unui site, de ex. ryoku.dev",
                en: "A site's address, e.g. ryoku.dev",
                ja: "サイトのアドレス 例 ryoku.dev"
            },
            "meSitesHint": {
                ro: "Lipește adresa unui site și noutățile lui apar aici.",
                en: "Paste a site's address and its news show up here.",
                ja: "サイトのアドレスを貼ると、その新着がここに出ます。"
            },
            "meSiteNone": {
                ro: "Nu am găsit noutăți la adresa asta. Încearcă pagina de știri sau de blog a site-ului.",
                en: "No news found at this address. Try the site's news or blog page.",
                ja: "このアドレスに新着が見つかりません。ニュースやブログのページを試してください。"
            },
            "nwEvery": {
                ro: "Toate",
                en: "All",
                ja: "すべて"
            },
            "paper_plain": {
                ro: "Simplă",
                en: "Plain",
                ja: "無地"
            },
            "paper_lines": {
                ro: "Cu linii",
                en: "Lined",
                ja: "罫線"
            },
            "paper_grid": {
                ro: "Cu pătrățele",
                en: "Squared",
                ja: "方眼"
            },
            "paper_dots": {
                ro: "Cu puncte",
                en: "Dotted",
                ja: "点"
            },
            "paper_aurora": {
                ro: "Auroră",
                en: "Aurora",
                ja: "オーロラ"
            },
            "paper_sea": {
                ro: "Mare și soare",
                en: "Sea and sun",
                ja: "海と日"
            },
            "paper_petals": {
                ro: "Petale",
                en: "Petals",
                ja: "花びら"
            },
            "paper_snow": {
                ro: "Fulgi",
                en: "Snow",
                ja: "雪"
            },
            "wgNews": {
                ro: "Noutăți",
                en: "News",
                ja: "ニュース"
            },
            "wgNewsDesc": {
                ro: "Din sursele alese",
                en: "From chosen sources",
                ja: "選んだ配信元から"
            },
            "wgSize": {
                ro: "Mărime",
                en: "Size",
                ja: "大きさ"
            },
            "wgSizeDesc": {
                ro: "Pentru toate. Pe desktop le muți cu mouse-ul.",
                en: "For all of them. On the desktop, drag them with the mouse.",
                ja: "すべて共通。デスクトップではマウスで動かせます。"
            },
            "wgHome": {
                ro: "Locul lor",
                en: "Their place",
                ja: "位置"
            },
            "wgHomeDesc": {
                ro: "Înapoi unde au fost la început",
                en: "Back to where they first were",
                ja: "最初の位置に戻します"
            },
            "wgHomeDo": {
                ro: "Pune la loc",
                en: "Put back",
                ja: "戻す"
            },
            "ghName": {
                ro: "Cont",
                en: "Account",
                ja: "アカウント"
            },
            "ghNameDesc": {
                ro: "Numele de pe GitHub: arată doar ce e public. Cu contul conectat vezi și ce te așteaptă, proiectele private și notificările.",
                en: "The name on GitHub shows only what is public. With the account linked you also see what waits for you, private projects and notifications.",
                ja: "名前だけなら公開情報のみ。アカウントを接続すると、待っているもの・非公開・通知も表示します。"
            },
            "ghByGh": {
                ro: "Conectat ca %1 prin programul gh. SparkFrost nu vede cheia ta.",
                en: "Signed in as %1 through the gh program. SparkFrost never sees your key.",
                ja: "gh 経由で %1 として接続中。鍵は SparkFrost には渡りません。"
            },
            "gh_you": {
                ro: "Pentru tine",
                en: "For you",
                ja: "あなた宛"
            },
            "ghNone_you": {
                ro: "Nimic nu te așteaptă",
                en: "Nothing waits for you",
                ja: "待っているものはありません"
            },
            "ghBack": {
                ro: "ți s-au cerut schimbări",
                en: "changes were asked for",
                ja: "修正を求められています"
            },
            "ghFailedChecks": {
                ro: "verificările au picat",
                en: "its checks failed",
                ja: "チェックが失敗しました"
            },
            "ghReady": {
                ro: "aprobată, o poți uni",
                en: "approved, ready to merge",
                ja: "承認済み、マージできます"
            },
            "ghBroken": {
                ro: "verificările au picat pe ramura principală",
                en: "checks fail on the main branch",
                ja: "メインブランチのチェックが失敗しています"
            },
            "ghGiven": {
                ro: "ți-a fost dată ție",
                en: "assigned to you",
                ja: "あなたの担当"
            },
            "ghActions": {
                ro: "Rulări",
                en: "Actions",
                ja: "アクション"
            },
            "ghClone": {
                ro: "Copiază adresa pentru clonat",
                en: "Copy the clone address",
                ja: "クローン用アドレスをコピー"
            },
            "ghCopied": {
                ro: "Copiat",
                en: "Copied",
                ja: "コピーしました"
            },
            "ghFiles": {
                ro: "Fișierele schimbate",
                en: "Changed files",
                ja: "変更されたファイル"
            },
            "ghChecks": {
                ro: "Verificările",
                en: "Checks",
                ja: "チェック"
            },
            "ghNew": {
                ro: "Repo nou",
                en: "New repo",
                ja: "新規リポジトリ"
            },
            "ghStars": {
                ro: "Stele",
                en: "Stars",
                ja: "スター"
            },
            "ghConnect": {
                ro: "Conectează contul",
                en: "Link account",
                ja: "アカウントを接続"
            },
            "ghJustName": {
                ro: "Doar cu numele",
                en: "By name only",
                ja: "名前だけで"
            },
            "ghAsking": {
                ro: "Cer un cod de la GitHub…",
                en: "Asking GitHub for a code…",
                ja: "GitHub にコードを要求中…"
            },
            "ghCodeDo": {
                ro: "Lipește codul pe pagina GitHub. Aici se leagă singur.",
                en: "Paste the code on GitHub's page. This links by itself.",
                ja: "GitHub のページにコードを貼り付けると、自動で接続します。"
            },
            "ghEnter": {
                ro: "Copiază codul și deschide GitHub",
                en: "Copy the code and open GitHub",
                ja: "コードをコピーして GitHub を開く"
            },
            "ghFailed": {
                ro: "Contul nu s-a legat. Verifică internetul și încearcă din nou.",
                en: "The account was not linked. Check the network and try again.",
                ja: "接続できませんでした。ネットワークを確認して再試行してください。"
            },
            "ghMissing": {
                ro: "Contul se leagă prin programul gh, care lipsește. Instalează pachetul github-cli (uneori se numește gh), apoi încearcă din nou.",
                en: "Accounts are linked by the gh program, which is missing. Install the package github-cli (sometimes called gh), then try again.",
                ja: "接続には gh が必要です。パッケージ github-cli（gh という名前の場合もあります）を入れてから再試行してください。"
            },
            "ghTryAgain": {
                ro: "Încearcă din nou",
                en: "Try again",
                ja: "再試行"
            },
            "ghGiveUp": {
                ro: "Renunță",
                en: "Cancel",
                ja: "キャンセル"
            },
            "ghPic": {
                ro: "Poza",
                en: "Picture",
                ja: "写真"
            },
            "ghPicDesc": {
                ro: "Gol: cea de pe GitHub",
                en: "Empty: the one on GitHub",
                ja: "空欄なら GitHub の写真"
            },
            "ghPicHint": {
                ro: "cea de pe GitHub",
                en: "the one on GitHub",
                ja: "GitHub の写真"
            },
            "ghFrame": {
                ro: "Rama",
                en: "Frame",
                ja: "フレーム"
            },
            "ghFrameDesc": {
                ro: "În jurul tabelului și al pozei; apar și cele făcute de tine",
                en: "Round the card and the picture; your own are here too",
                ja: "カードと写真を囲みます。自作のものも選べます"
            },
            "ghFrame_auto": {
                ro: "A ediției",
                en: "Edition's",
                ja: "標準"
            },
            "ghFrame_none": {
                ro: "Fără",
                en: "None",
                ja: "なし"
            },
            "ghFrame_own": {
                ro: "A ta",
                en: "Yours",
                ja: "自作"
            },
            "ghFrameMake": {
                ro: "Fă una",
                en: "Make one",
                ja: "作る"
            },
            "ghNameHint": {
                ro: "nume",
                en: "name",
                ja: "名前"
            },
            "ghAgain": {
                ro: "Citește din nou",
                en: "Read again",
                ja: "再読み込み"
            },
            "ghReadingShort": {
                ro: "Citesc…",
                en: "Reading…",
                ja: "読込中…"
            },
            "gh_projects": {
                ro: "Proiecte",
                en: "Projects",
                ja: "プロジェクト"
            },
            "gh_asks": {
                ro: "Cereri",
                en: "Requests",
                ja: "依頼"
            },
            "gh_issues": {
                ro: "Probleme",
                en: "Issues",
                ja: "課題"
            },
            "gh_news": {
                ro: "Notificări",
                en: "Notifications",
                ja: "通知"
            },
            "ghNone_projects": {
                ro: "Niciun proiect încă",
                en: "No projects yet",
                ja: "プロジェクトはまだありません"
            },
            "ghNone_asks": {
                ro: "Nicio cerere deschisă",
                en: "No open requests",
                ja: "未処理の依頼はありません"
            },
            "ghNone_issues": {
                ro: "Nicio problemă deschisă",
                en: "No open issues",
                ja: "未解決の課題はありません"
            },
            "ghNone_news": {
                ro: "Nimic nou pe GitHub",
                en: "Nothing new on GitHub",
                ja: "新しい通知はありません"
            },
            "ghWaitsYou": {
                ro: "așteaptă verificarea ta",
                en: "waits for your review",
                ja: "あなたの確認待ち"
            },
            "ghDraft": {
                ro: "ciornă",
                en: "draft",
                ja: "下書き"
            },
            "ghGood": {
                ro: "aprobată",
                en: "approved",
                ja: "承認済み"
            },
            "ghOffline": {
                ro: "Nu ajung la GitHub. Încerc din nou în două minute.",
                en: "GitHub cannot be reached. Trying again in two minutes.",
                ja: "GitHub に接続できません。2分後に再試行します。"
            },
            "ghNobody": {
                ro: "Leagă-ți contul și vezi aici anul tău, proiectele și ce te așteaptă.",
                en: "Link your account to see your year, your projects and what waits for you here.",
                ja: "アカウントを接続すると、一年の記録、プロジェクト、待っているものがここに表示されます。"
            },
            "ghReading": {
                ro: "Citesc de pe GitHub…",
                en: "Reading from GitHub…",
                ja: "GitHub から読込中…"
            },
            "ghStreak": {
                ro: "%1 zile la rând",
                en: "%1 days in a row",
                ja: "%1日連続"
            },
            "ghNothing": {
                ro: "nimic",
                en: "nothing",
                ja: "なし"
            },
            "ghOne": {
                ro: "o contribuție",
                en: "1 contribution",
                ja: "1件"
            },
            "ghMany": {
                ro: "%1 contribuții",
                en: "%1 contributions",
                ja: "%1件"
            },
            "agoMin": {
                ro: "%1 min",
                en: "%1 min",
                ja: "%1分"
            },
            "agoHour": {
                ro: "%1 h",
                en: "%1 h",
                ja: "%1時間"
            },
            "agoDay": {
                ro: "%1 z",
                en: "%1 d",
                ja: "%1日"
            },
            "agoMonth1": {
                ro: "1 lună",
                en: "1 mo",
                ja: "1か月"
            },
            "agoYear1": {
                ro: "1 an",
                en: "1 y",
                ja: "1年"
            },
            "agoMonth": {
                ro: "%1 luni",
                en: "%1 mo",
                ja: "%1か月"
            },
            "agoYear": {
                ro: "%1 ani",
                en: "%1 y",
                ja: "%1年"
            },
            "nwTitle": {
                ro: "Noutăți",
                en: "News",
                ja: "ニュース"
            },
            "nwAll": {
                ro: "Toate",
                en: "All",
                ja: "すべて"
            },
            "nwPick": {
                ro: "Alege surse",
                en: "Pick sources",
                ja: "配信元を選ぶ"
            },
            "nwNoFeeds": {
                ro: "Nicio sursă aleasă",
                en: "No source chosen",
                ja: "配信元が選ばれていません"
            },
            "nwReading": {
                ro: "Citesc noutățile…",
                en: "Reading the news…",
                ja: "読込中…"
            },
            "nwNone": {
                ro: "Nu ajung la surse acum. Încerc din nou în câteva minute.",
                en: "The sources cannot be reached now. Trying again in a few minutes.",
                ja: "配信元に接続できません。数分後に再試行します。"
            },
            "newsFrom": {
                ro: "Surse",
                en: "Sources",
                ja: "配信元"
            },
            "newsFromDesc": {
                ro: "Citite la o jumătate de oră, doar cât noutățile sunt pe ecran. GitHub aduce notificările tale.",
                en: "Read every half an hour, only while the news are on the screen. GitHub brings your notifications.",
                ja: "ニュース表示中のみ30分ごとに読込。GitHub は通知を表示します。"
            },
            "newsOwn": {
                ro: "Site-urile tale",
                en: "Your own sites",
                ja: "自分の配信元"
            },
            "newsOwnDesc": {
                ro: "Adresa oricărui site. Noutățile lui le găsesc singur.",
                en: "The address of any site. Its news are found by themselves.",
                ja: "どのサイトのアドレスでも。新着は自動で見つけます。"
            },
            "mpOn": {
                ro: "Player peste jocuri",
                en: "Player over games",
                ja: "ゲーム上のプレーヤー"
            },
            "mpOnDesc": {
                ro: "Vine din margine peste orice, și peste un joc pe tot ecranul. Rotița pe el trece la următorul, iar jos, pe volum, dă volumul.",
                en: "Comes from the edge over anything, a full-screen game too. The wheel over it goes to the next one, and low, over the volume, turns the volume.",
                ja: "全画面のゲーム上にも画面端から現れます。上でホイールを回すと次へ、下の音量の上では音量が変わります。"
            },
            "mpTry": {
                ro: "Arată",
                en: "Show",
                ja: "表示"
            },
            "mpButtons": {
                ro: "Butoane",
                en: "Buttons",
                ja: "ボタン"
            },
            "mpButtonsDesc": {
                ro: "Pe lângă înapoi, pauză și înainte: amestecă, repetă, volum, alt player",
                en: "Besides back, pause and next: shuffle, repeat, volume, other player",
                ja: "戻る・再生・次へに加えて：シャッフル・リピート・音量・切替"
            },
            "mpVolume": {
                ro: "Volum",
                en: "Volume",
                ja: "音量"
            },
            "mpPlayers": {
                ro: "Alt player",
                en: "Other player",
                ja: "プレーヤー切替"
            },
            "mpSide": {
                ro: "Vine din",
                en: "Comes from",
                ja: "現れる側"
            },
            "mpSideDesc": {
                ro: "Marginea ecranului",
                en: "Which edge of the screen",
                ja: "画面のどちらの端か"
            },
            "mpStay": {
                ro: "Cât stă",
                en: "How long it stays",
                ja: "表示時間"
            },
            "mpStayDesc": {
                ro: "Nu pleacă cât ții mouse-ul pe el",
                en: "It does not go while the pointer is on it",
                ja: "ポインターを乗せている間は消えません"
            },
            "mpStays": {
                ro: "Rămâne",
                en: "Stays",
                ja: "そのまま"
            },
            "mpSong": {
                ro: "La melodie nouă",
                en: "At a new song",
                ja: "曲が変わったら"
            },
            "mpSongDesc": {
                ro: "Apare singur când se schimbă melodia",
                en: "It comes by itself when the song changes",
                ja: "曲が変わると自動で現れます"
            },
            "mpLink": {
                ro: "Legătura cu browserul",
                en: "Link with the browser",
                ja: "ブラウザとの連携"
            },
            "mpLinkDesc": {
                ro: "YouTube, Shorts și alte pagini cu muzică primesc „următorul” și „înapoi” chiar cu browserul ascuns, iar coperta vine la calitatea ei adevărată. Pentru Chrome, Helium, Brave, Edge și Vivaldi. Nu strânge și nu trimite nimănui nimic: totul rămâne pe calculatorul tău.",
                en: "YouTube, Shorts and other music pages take next and previous even with the browser out of sight, and the cover comes at its real size. For Chrome, Helium, Brave, Edge and Vivaldi. It collects nothing and sends nothing to anyone: all of it stays on your computer.",
                ja: "ブラウザが隠れていても YouTube やショートで次・前が使え、カバーも本来の画質になります。Chrome、Helium、Brave、Edge、Vivaldi 向け。何も収集せず、誰にも送信しません。すべてこのPC内で完結します。"
            },
            "mpLinkGet": {
                ro: "Pune în browser",
                en: "Put it in the browser",
                ja: "ブラウザに入れる"
            },
            "mpLinkSteps": {
                ro: "Browserul și folderul se deschid singure. Ultimii doi pași îi lasă doar în mâna ta:\n1. Pornește Developer mode, în colțul din dreapta sus\n2. Trage folderul SparkFrost-browser peste pagina aceea\nApoi reîncarcă paginile de muzică deja deschise. Dacă pagina de extensii nu a apărut, lipește-i adresa: e deja copiată.",
                en: "The browser and the folder open by themselves. Browsers leave the last two steps to your own hand:\n1. Turn on Developer mode, top right\n2. Drag the SparkFrost-browser folder onto that page\nThen reload the music pages already open. If the page of extensions did not come up, paste its address: it is copied already.",
                ja: "ブラウザとフォルダーは自動で開きます。最後の2つだけはご自身の操作が必要です。\n1. 右上のデベロッパーモードをオン\n2. SparkFrost-browser フォルダーをそのページへドラッグ\nその後、開いている音楽ページを再読み込みしてください。拡張機能のページが開かない場合は、コピー済みのアドレスを貼り付けてください。"
            },
            "mpLinkHand": {
                ro: "1. Pornește Developer mode, în dreapta sus. 2. Trage folderul SparkFrost-browser peste pagina de extensii. Dacă pagina nu a apărut, lipește-i adresa: e copiată.",
                en: "1. Turn on Developer mode, top right. 2. Drag the SparkFrost-browser folder onto the page of extensions. If that page did not come up, paste its address: it is copied.",
                ja: "1. 右上のデベロッパーモードをオン。2. SparkFrost-browser フォルダーを拡張機能ページへドラッグ。ページが開かない場合は、コピー済みのアドレスを貼り付けてください。"
            },
            "mpLinkOn": {
                ro: "Legat",
                en: "Linked",
                ja: "連携中"
            },
            "mpLinkNo": {
                ro: "Folderul nu s-a putut face",
                en: "The folder could not be made",
                ja: "フォルダーを作成できませんでした"
            },
            "mpKeys": {
                ro: "Taste",
                en: "Keys",
                ja: "キー"
            },
            "mpKeysDesc": {
                ro: "Merg și din joc. Chemat cu tasta lui, playerul se dă din săgeți, Spațiu și Esc, iar mouse-ul e liber.",
                en: "They work from a game too. Called by its key, the player answers to the arrows, Space and Esc, and the mouse is free.",
                ja: "ゲーム中も使えます。キーで呼ぶと矢印・スペース・Esc で操作でき、マウスも使えます。"
            },
            "mpKeysOwn": {
                ro: "Pune comanda lângă tastele dorite, în fișierul compozitorului tău",
                en: "Put the command next to the keys you want, in your compositor's file",
                ja: "使いたいキーに、このコマンドをコンポジターの設定で割り当ててください"
            },
            "mp_toggle": {
                ro: "Arată sau ascunde",
                en: "Show or hide",
                ja: "表示・非表示"
            },
            "mp_play": {
                ro: "Redă sau pauză",
                en: "Play or pause",
                ja: "再生・一時停止"
            },
            "mp_next": {
                ro: "Următoarea",
                en: "Next",
                ja: "次の曲"
            },
            "mp_previous": {
                ro: "Anterioara",
                en: "Previous",
                ja: "前の曲"
            },
            "mp_up": {
                ro: "Mai tare",
                en: "Louder",
                ja: "音量を上げる"
            },
            "mp_down": {
                ro: "Mai încet",
                en: "Quieter",
                ja: "音量を下げる"
            },
            "mp_player": {
                ro: "Alt player",
                en: "Other player",
                ja: "プレーヤー切替"
            },
            "mpPress": {
                ro: "Apasă tastele…",
                en: "Press the keys…",
                ja: "キーを押して…"
            },
            "mpAlone": {
                ro: "Ține și SUPER, CTRL sau ALT: %1 singură nu ar mai merge la scris",
                en: "Hold SUPER, CTRL or ALT too: %1 alone would be lost for writing",
                ja: "SUPER・CTRL・ALT と一緒に押してください（%1 だけでは入力できなくなります）"
            },
            "mpOdd": {
                ro: "Tasta asta nu poate fi folosită. Încearcă alta.",
                en: "This key cannot be used. Try another.",
                ja: "このキーは使えません。別のキーを押してください"
            },
            "mpNoKey": {
                ro: "Nicio tastă",
                en: "No keys",
                ja: "未設定"
            },
            "mpTaken": {
                ro: "Ocupată deja: %1",
                en: "Taken already: %1",
                ja: "使用中：%1"
            },
            "mpNoBind": {
                ro: "Ryoku nu a putut pune tasta",
                en: "Ryoku could not set the keys",
                ja: "設定できませんでした"
            },
            "mpNothing": {
                ro: "Nu cântă nimic",
                en: "Nothing plays",
                ja: "再生なし"
            },
            "mpNothingDesc": {
                ro: "Pornește muzica în orice aplicație",
                en: "Start music in any app",
                ja: "どのアプリでも再生できます"
            },
            "playPause": {
                ro: "Redă sau pauză",
                en: "Play or pause",
                ja: "再生・一時停止"
            },
            "live": {
                ro: "În direct",
                en: "Live",
                ja: "ライブ"
            },
            "add": {
                ro: "Adaugă",
                en: "Add",
                ja: "追加"
            },
            "gh_go": {
                ro: "Scurtături",
                en: "Shortcuts",
                ja: "ショートカット"
            },
            "ghInbox": {
                ro: "Notificări",
                en: "Notifications",
                ja: "通知"
            },
            "ghMine": {
                ro: "Cererile mele",
                en: "My pull requests",
                ja: "自分のPR"
            },
            "ghMyIssues": {
                ro: "Problemele mele",
                en: "My issues",
                ja: "自分のIssue"
            },
            "ghGist": {
                ro: "Gist",
                en: "Gist",
                ja: "Gist"
            },
            "ghTrending": {
                ro: "În vogă",
                en: "Trending",
                ja: "トレンド"
            },
            "ghSpaces": {
                ro: "Codespaces",
                en: "Codespaces",
                ja: "Codespaces"
            },
            "ghKeys": {
                ro: "Chei SSH",
                en: "SSH keys",
                ja: "SSHキー"
            },
            "ghSettings": {
                ro: "Setări",
                en: "Settings",
                ja: "設定"
            },
            "ghRead": {
                ro: "Citită",
                en: "Mark read",
                ja: "既読にする"
            },
            "ghReadAll": {
                ro: "Marchează tot ca citit",
                en: "Mark all as read",
                ja: "すべて既読にする"
            },
            "ghSeek": {
                ro: "Caută pe GitHub: cont/proiect sau cuvinte",
                en: "Search GitHub: owner/project or words",
                ja: "GitHubで検索: ユーザー/リポジトリ または言葉"
            },
            "ghFollowers": {
                ro: "%1 urmăritori",
                en: "%1 followers",
                ja: "フォロワー %1人"
            },
            "ghStreakShort": {
                ro: "zile la rând",
                en: "days in a row",
                ja: "日連続"
            },
            "ghStarsGot": {
                ro: "stele primite",
                en: "stars earned",
                ja: "もらったスター"
            },
            "ghYear": {
                ro: "într-un an",
                en: "in a year",
                ja: "年間"
            },
            "nwFree": {
                ro: "Jocuri gratuite",
                en: "Free games",
                ja: "無料ゲーム"
            },
            "nwSpecial": {
                ro: "Speciale",
                en: "Special",
                ja: "特別"
            },
            "nwKept": {
                ro: "Păstrate",
                en: "Kept",
                ja: "保存済み"
            },
            "nwKeep": {
                ro: "Păstrează",
                en: "Keep",
                ja: "保存"
            },
            "nwUnkeep": {
                ro: "Nu mai păstra",
                en: "Stop keeping",
                ja: "保存をやめる"
            },
            "nwSeek": {
                ro: "Caută în noutăți",
                en: "Search the news",
                ja: "ニュースを検索"
            },
            "nwWordField": {
                ro: "Un cuvânt, de ex. Hyprland",
                en: "A word, e.g. Hyprland",
                ja: "言葉 例 Hyprland"
            },
            "nwWordsHint": {
                ro: "Scrie jos un cuvânt care te interesează. Știrile care îl conțin se adună aici.",
                en: "Write a word you care about below. News with it in gathers here.",
                ja: "気になる言葉を下に書くと、それを含むニュースがここに集まります。"
            },
            "nwKeptHint": {
                ro: "Apasă steaua unei știri ca să o păstrezi aici.",
                en: "Press the star on a story to keep it here.",
                ja: "記事の星を押すと、ここに保存されます。"
            },
            "nwNotFound": {
                ro: "Nicio știre nu se potrivește.",
                en: "No story matches.",
                ja: "一致する記事がありません。"
            },
            "nwChanged": {
                ro: "S-a schimbat ceva pe %1",
                en: "Something changed on %1",
                ja: "%1が更新されました"
            },
            "meSiteWatched": {
                ro: "Pagina nu are o listă de noutăți, așa că o urmăresc: îți arăt aici când se schimbă.",
                en: "This page has no list of news, so it is watched: you see here when it changes.",
                ja: "このページにはニュース一覧がないため、変化を見張ってここに表示します。"
            },
            "meAsks": {
                ro: "%1 te așteaptă pe GitHub",
                en: "%1 waiting for you on GitHub",
                ja: "GitHubで%1件が待っています"
            },
            "meFresh": {
                ro: "%1 noutăți",
                en: "%1 new stories",
                ja: "新着%1件"
            },
            "ntTurnOn": {
                ro: "Anunță-mă de aici",
                en: "Tell me of these",
                ja: "ここを通知する"
            },
            "ntTurnOff": {
                ro: "Nu mă mai anunța de aici",
                en: "Stop telling me of these",
                ja: "ここの通知をやめる"
            },
            "nt_review": {
                ro: "Ți se cere o părere (review)",
                en: "Your review is asked for",
                ja: "レビュー依頼"
            },
            "nt_talk": {
                ro: "Mențiuni și răspunsuri",
                en: "Mentions and replies",
                ja: "メンションと返信"
            },
            "nt_given": {
                ro: "Ți s-a dat ceva de făcut",
                en: "Something is assigned to you",
                ja: "割り当て"
            },
            "nt_failed": {
                ro: "Verificări picate",
                en: "Checks that failed",
                ja: "失敗したチェック"
            },
            "nt_answer": {
                ro: "Răspuns la cererea ta",
                en: "An answer to your pull request",
                ja: "自分のPRへの返答"
            },
            "nt_release": {
                ro: "Versiuni noi",
                en: "New releases",
                ja: "新しいリリース"
            },
            "nt_stars": {
                ro: "Stele și urmăritori noi",
                en: "New stars and followers",
                ja: "新しいスターとフォロワー"
            },
            "nt_other": {
                ro: "Restul notificărilor",
                en: "All other notifications",
                ja: "その他の通知"
            },
            "nt_special": {
                ro: "Știri cu cuvintele tale",
                en: "News with your words",
                ja: "登録した言葉を含むニュース"
            },
            "nt_all": {
                ro: "Tot de la %1",
                en: "Everything from %1",
                ja: "%1のすべて"
            },
            "ntNo": {
                ro: "Nu",
                en: "No",
                ja: "なし"
            },
            "ntCard": {
                ro: "Card",
                en: "Card",
                ja: "カード"
            },
            "ntLoud": {
                ro: "Card cu sunet",
                en: "Card with sound",
                ja: "音つき"
            },
            "ntFollowed": {
                ro: "%1 urmăritori noi",
                en: "%1 new followers",
                ja: "新しいフォロワー%1人"
            },
            "ntStarred": {
                ro: "%1 stele noi",
                en: "%1 new stars",
                ja: "新しいスター%1個"
            },
            "ntMany": {
                ro: "%1 lucruri noi",
                en: "%1 new things",
                ja: "新着%1件"
            },
            "ntOpen": {
                ro: "Deschide",
                en: "Open",
                ja: "開く"
            },
            "ntSample": {
                ro: "Așa arată un anunț",
                en: "This is how an alert looks",
                ja: "通知はこのように表示されます"
            },
            "ntSampleWords": {
                ro: "Cu sunetul și locul alese de tine.",
                en: "With the sound and the place you chose.",
                ja: "選んだ音と場所で表示します。"
            },
            "ntTry": {
                ro: "Arată unul",
                en: "Show one",
                ja: "試す"
            },
            "ntNeedsLink": {
                ro: "se leagă contul mai sus, la GitHub",
                en: "link your account above, under GitHub",
                ja: "上のGitHubでアカウントを連携"
            },
            "ntNoSites": {
                ro: "niciun site adăugat",
                en: "no sites added",
                ja: "サイト未登録"
            },
            "secHeed": {
                ro: "Anunțuri",
                en: "Alerts",
                ja: "お知らせ"
            },
            "ntOn": {
                ro: "Anunță-mă",
                en: "Tell me",
                ja: "知らせる"
            },
            "ntOnDesc": {
                ro: "Un card pe ecran când apare ceva nou pe GitHub, la știri sau pe site-urile tale. Alegi mai jos ce și cum.",
                en: "A card on screen when something new comes on GitHub, in the news or on your sites. Choose what and how below.",
                ja: "GitHub、ニュース、登録サイトに新着があるとカードを表示します。内容と方法は下で選べます。"
            },
            "ntWhen": {
                ro: "Când",
                en: "When",
                ja: "いつ"
            },
            "ntWhenDesc": {
                ro: "În afara orelor, în joc sau pe „Nu deranja” se strâng și vin la urmă într-un singur card.",
                en: "Outside these hours, in a game or on Do Not Disturb they wait, then come as one card.",
                ja: "時間外、ゲーム中、おやすみモード中はためておき、あとで1枚にまとめます。"
            },
            "ntWhen_always": {
                ro: "Oricând",
                en: "Any time",
                ja: "いつでも"
            },
            "ntWhen_hours": {
                ro: "Între orele",
                en: "Between",
                ja: "時間指定"
            },
            "ntFrom": {
                ro: "De la",
                en: "From",
                ja: "開始"
            },
            "ntTo": {
                ro: "Până la",
                en: "To",
                ja: "終了"
            },
            "ntSound": {
                ro: "Sunetul anunțurilor",
                en: "Alert sound",
                ja: "通知音"
            },
            "ntSoundDesc": {
                ro: "Pentru cele puse pe „Card cu sunet”. Se aud cel mult câteva secunde.",
                en: "For those set to “Card with sound”. A few seconds at most.",
                ja: "「音つき」の通知で鳴ります。数秒だけです。"
            },
            "ntVolume": {
                ro: "Volumul anunțurilor",
                en: "Alert volume",
                ja: "通知の音量"
            },
            "ntEvery": {
                ro: "Cât de des caut",
                en: "How often to look",
                ja: "確認の間隔"
            },
            "ntEveryDesc": {
                ro: "Mai rar înseamnă mai puțin internet folosit.",
                en: "Less often uses less of your connection.",
                ja: "間隔が長いほど通信量が減ります。"
            },
            "newsWords": {
                ro: "Cuvintele tale",
                en: "Your words",
                ja: "気になる言葉"
            },
            "newsWordsDesc": {
                ro: "O știre care le conține e „specială”: iese în față și te poate anunța.",
                en: "A story with one of them is “special”: it stands out and can alert you.",
                ja: "含む記事は「特別」になり、目立ち、通知もできます。"
            },
            "newsPics": {
                ro: "Pozele știrilor",
                en: "News pictures",
                ja: "ニュースの画像"
            },
            "newsPicsDesc": {
                ro: "Se descarcă de pe site-ul fiecărei știri.",
                en: "They are loaded from each story's own site.",
                ja: "各記事のサイトから読み込みます。"
            },
            "alNew": {
                ro: "Alarmă nouă",
                en: "New alarm",
                ja: "新しいアラーム"
            },
            "alName": {
                ro: "Pentru ce e (opțional)",
                en: "What it is for (optional)",
                ja: "内容（任意）"
            },
            "alHour": {
                ro: "Ora",
                en: "Hour",
                ja: "時"
            },
            "alMinute": {
                ro: "Minutul",
                en: "Minute",
                ja: "分"
            },
            "alOnce": {
                ro: "o singură dată",
                en: "once",
                ja: "1回だけ"
            },
            "alResting": {
                ro: "oprită",
                en: "off",
                ja: "オフ"
            },
            "alChange": {
                ro: "Schimbă",
                en: "Change",
                ja: "変更"
            },
            "alOwn": {
                ro: "Adaugă melodie",
                en: "Add a song",
                ja: "曲を追加"
            },
            "alForget": {
                ro: "Scoate melodia din listă",
                en: "Take this song off the list",
                ja: "この曲をリストから外す"
            },
            "alNoPicker": {
                ro: "Lipsește fereastra de ales fișiere. Instalează zenity sau kdialog.",
                en: "No file window here. Install zenity or kdialog.",
                ja: "ファイル選択画面がありません。zenityかkdialogを入れてください。"
            },
            "alTooBig": {
                ro: "Fișierul trece de 300 MB. Alege unul mai mic.",
                en: "That file is over 300 MB. Choose a smaller one.",
                ja: "300MBを超えています。小さいファイルを選んでください。"
            },
            "alNotKept": {
                ro: "Nu am putut copia fișierul. Verifică spațiul liber.",
                en: "The file could not be copied. Check the free space.",
                ja: "コピーできませんでした。空き容量を確認してください。"
            },
            "alarmRise": {
                ro: "Pornește încet",
                en: "Start quietly",
                ja: "だんだん大きく"
            },
            "alarmRiseDesc": {
                ro: "Crește de la liniște la volumul ales.",
                en: "Grows from silence to the chosen volume.",
                ja: "無音から設定音量まで上がります。"
            },
            "alarmSnooze": {
                ro: "Amânarea",
                en: "Snooze",
                ja: "スヌーズ"
            },
            "alarmSnoozeDesc": {
                ro: "Cât mai dormi când apeși „Încă…”.",
                en: "How much longer you get from the snooze button.",
                ja: "スヌーズで延びる時間です。"
            },
            "alarmLength": {
                ro: "Cât sună",
                en: "Rings for",
                ja: "鳴る長さ"
            },
            "alarmLengthDesc": {
                ro: "Apoi tace singură, dacă nu o oprești.",
                en: "Then it falls silent by itself.",
                ja: "止めなければ自動で止まります。"
            },
            "frame_sakura": {
                ro: "Cireș",
                en: "Cherry",
                ja: "桜の枝"
            },
            "frame_waves": {
                ro: "Val",
                en: "Wave",
                ja: "波"
            },
            "frame_moon": {
                ro: "Luna",
                en: "Moon road",
                ja: "月の道"
            },
            "frame_dragon": {
                ro: "Dragon",
                en: "Dragon",
                ja: "龍"
            },
            "frame_kintsugi": {
                ro: "Kintsugi",
                en: "Kintsugi",
                ja: "金継ぎ"
            },
            "frame_storm": {
                ro: "Fulger",
                en: "Lightning",
                ja: "雷"
            },
            "ntOpenAll": {
                ro: "Deschide-le pe toate",
                en: "Open all",
                ja: "すべて開く"
            },
            "ntOpenSome": {
                ro: "Deschide primele 8",
                en: "Open the first 8",
                ja: "最初の8件を開く"
            },
            "tab_ai": {
                ro: "AI",
                en: "AI",
                ja: "AI"
            },
            "secAiHave": {
                ro: "Programele AI",
                en: "AI programs",
                ja: "AIプログラム"
            },
            "secAiAsk": {
                ro: "Cereri și anunțuri",
                en: "Requests and news",
                ja: "確認と通知"
            },
            "aiPageDesc": {
                ro: "Butonul AI din bară, programele din el și ce pot face fără să te întrebe",
                en: "The AI button in the bar, the programs in it and what they may do unasked",
                ja: "バーのAIボタン、そこに並ぶプログラム、確認なしで許すこと"
            },
            "aiNewChat": {
                ro: "Conversație nouă",
                en: "New chat",
                ja: "新しいチャット"
            },
            "aiNewWork": {
                ro: "Lucru nou în Code",
                en: "New Code session",
                ja: "新しいCodeセッション"
            },
            "aiInbox": {
                ro: "Mesaje primite",
                en: "Inbox",
                ja: "受信箱"
            },
            "aiBots": {
                ro: "Boți",
                en: "Bots",
                ja: "ボット"
            },
            "aiVision": {
                ro: "Vision",
                en: "Vision",
                ja: "Vision"
            },
            "aiSelection": {
                ro: "Întreabă despre ce ai selectat",
                en: "Ask about the selection",
                ja: "選択した内容について聞く"
            },
            "aiResume": {
                ro: "Alege o conversație veche",
                en: "Pick an earlier session",
                ja: "以前のセッションを選ぶ"
            },
            "aiGoOn": {
                ro: "Continuă ultima",
                en: "Continue the last one",
                ja: "最後の続きから"
            },
            "aiOn": {
                ro: "Pornit",
                en: "Running",
                ja: "実行中"
            },
            "aiTerminal": {
                ro: "În terminal",
                en: "In the terminal",
                ja: "ターミナル"
            },
            "aiApp": {
                ro: "Aplicație",
                en: "App",
                ja: "アプリ"
            },
            "aiLocal": {
                ro: "Rulează pe calculatorul tău",
                en: "Runs on this computer",
                ja: "このパソコンで動作"
            },
            "aiOwn": {
                ro: "Adăugat de tine",
                en: "Added by you",
                ja: "自分で追加"
            },
            "aiNone": {
                ro: "Nu am găsit niciun program AI. Îl poți adăuga din Setări, pagina AI.",
                en: "No AI program found. You can add one in Settings, on the AI page.",
                ja: "AIプログラムが見つかりません。設定のAIページで追加できます。"
            },
            "aiWaits": {
                ro: "așteaptă răspunsul tău",
                en: "waits for your answer",
                ja: "回答待ち"
            },
            "aiWeek": {
                ro: "săptămâna",
                en: "week",
                ja: "週"
            },
            "aiDays": {
                ro: "%1 zile",
                en: "%1 days",
                ja: "%1日"
            },
            "aiHours": {
                ro: "%1 ore",
                en: "%1 hours",
                ja: "%1時間"
            },
            "aiRenews": {
                ro: "Se reînnoiește la %1.",
                en: "Renews at %1.",
                ja: "%1 に更新。"
            },
            "aiRenewsShort": {
                ro: "din nou la %1",
                en: "renews %1",
                ja: "%1 更新"
            },
            "aiNearFull": {
                ro: "Ai folosit %1 din limita pe %2",
                en: "%1 of the %2 limit is used",
                ja: "%2の上限の%1を使用"
            },
            "aiRenewed": {
                ro: "Limita pe %1 s-a reînnoit",
                en: "The %1 limit has renewed",
                ja: "%1の上限が更新されました"
            },
            "aiPace": {
                ro: "În ritmul ăsta se termină pe la %1",
                en: "At this pace it runs out around %1",
                ja: "このペースだと %1 頃に尽きます"
            },
            "aiFull": {
                ro: "Limita e atinsă",
                en: "The limit is reached",
                ja: "上限に達しました"
            },
            "aiOld": {
                ro: "Cifre de la %1, încă neîmprospătate",
                en: "Figures from %1, not refreshed yet",
                ja: "%1 時点の値（未更新）"
            },
            "aiToday": {
                ro: "Azi %1 tokenuri",
                en: "%1 tokens today",
                ja: "今日 %1 トークン"
            },
            "aiDone": {
                ro: "A terminat",
                en: "Finished",
                ja: "完了しました"
            },
            "aiDoneIn": {
                ro: "În %1, după %2",
                en: "In %1, after %2",
                ja: "%1、%2"
            },
            "aiIn": {
                ro: "în %1",
                en: "in %1",
                ja: "%1 で"
            },
            "aiAsk_run": {
                ro: "Vrea să ruleze o comandă",
                en: "Wants to run a command",
                ja: "コマンドを実行しようとしています"
            },
            "aiAsk_look": {
                ro: "Vrea să citească",
                en: "Wants to read",
                ja: "読み取ろうとしています"
            },
            "aiAsk_edit": {
                ro: "Vrea să schimbe un fișier",
                en: "Wants to change a file",
                ja: "ファイルを変更しようとしています"
            },
            "aiAsk_web": {
                ro: "Vrea să intre pe internet",
                en: "Wants to go online",
                ja: "ネットに接続しようとしています"
            },
            "aiAsk_tool": {
                ro: "Vrea să folosească o unealtă",
                en: "Wants to use a tool",
                ja: "ツールを使おうとしています"
            },
            "aiAsk_talk": {
                ro: "Are o întrebare pentru tine",
                en: "Has a question for you",
                ja: "質問があります"
            },
            "aiTalkThere": {
                ro: "La asta se răspunde în fereastra lui.",
                en: "This one is answered in its own window.",
                ja: "これは元のウィンドウで答えてください。"
            },
            "aiFace": {
                ro: "Deschide Claude",
                en: "Open Claude",
                ja: "Claudeを開く"
            },
            "aiAllow": {
                ro: "Acceptă",
                en: "Allow",
                ja: "許可"
            },
            "aiFree": {
                ro: "Continuă singur",
                en: "Carry on alone",
                ja: "このまま任せる"
            },
            "aiDeny": {
                ro: "Refuză",
                en: "Refuse",
                ja: "拒否"
            },
            "aiWhy_root": {
                ro: "Cere drepturi de administrator.",
                en: "Asks for administrator rights.",
                ja: "管理者権限を求めています。"
            },
            "aiWhy_gone": {
                ro: "Poate șterge lucruri.",
                en: "Can delete things.",
                ja: "削除する可能性があります。"
            },
            "aiWhy_system": {
                ro: "Umblă la sistem.",
                en: "Touches the system.",
                ja: "システムに触れます。"
            },
            "aiWhy_install": {
                ro: "Instalează sau scoate programe.",
                en: "Installs or removes programs.",
                ja: "プログラムを追加・削除します。"
            },
            "aiWhy_out": {
                ro: "Trimite ceva în afara calculatorului.",
                en: "Sends something off this computer.",
                ja: "外部に送信します。"
            },
            "aiWhy_net": {
                ro: "Folosește internetul.",
                en: "Uses the network.",
                ja: "ネットを使います。"
            },
            "aiWhy_hidden": {
                ro: "Rulează ceva ce nu se vede din comandă.",
                en: "Runs something the command does not show.",
                ja: "コマンドから見えないものを実行します。"
            },
            "aiWhy_secret": {
                ro: "Umblă la chei sau parole.",
                en: "Touches keys or passwords.",
                ja: "鍵やパスワードに触れます。"
            },
            "aiWhy_outside": {
                ro: "E în afara folderului în care lucrează.",
                en: "Is outside the folder it works in.",
                ja: "作業フォルダーの外です。"
            },
            "aiWhy_roots": {
                ro: "Schimbă fișiere care pornesc singure.",
                en: "Changes files that run by themselves.",
                ja: "自動で実行されるファイルを変更します。"
            },
            "aiWhy_ruled": {
                ro: "O regulă a ta din program cere să fii întrebat.",
                en: "A rule of yours in the program says to ask.",
                ja: "プログラム側のあなたの規則で確認が必要です。"
            },
            "aiWhy_long": {
                ro: "E prea lungă ca să încapă aici toată.",
                en: "Is too long to show here in full.",
                ja: "長すぎて、ここに全文を表示できません。"
            },
            "aiWhy_unknown": {
                ro: "Nu pot judeca ce face.",
                en: "What it does cannot be judged.",
                ja: "内容を判断できません。"
            },
            "aiAuto": {
                ro: "Cât poate continua singur",
                en: "How far it may go alone",
                ja: "確認なしで許す範囲"
            },
            "aiAuto_ask": {
                ro: "Întreabă mereu",
                en: "Always ask",
                ja: "毎回確認"
            },
            "aiAuto_look": {
                ro: "Doar citit",
                en: "Reading only",
                ja: "読み取りのみ"
            },
            "aiAuto_most": {
                ro: "Tot ce nu e riscant",
                en: "All but the risky",
                ja: "危険なもの以外"
            },
            "aiAutoDesc_ask": {
                ro: "Fiecare cerere vine la tine.",
                en: "Every request comes to you.",
                ja: "すべての確認が届きます。"
            },
            "aiAutoDesc_look": {
                ro: "Citește singur în folderul lui; pentru rest te întreabă.",
                en: "Reads by itself in its folder; asks for the rest.",
                ja: "作業フォルダー内の読み取りは自動、それ以外は確認します。"
            },
            "aiAutoDesc_most": {
                ro: "Lucrează singur în folderul lui, doar cu comenzi pe care le recunosc. Restul te întreabă. Scripturile proiectului (make, npm) pot face orice.",
                en: "Works by itself in its folder, with commands known to be plain. Asks for the rest. The project's own scripts (make, npm) can do anything.",
                ja: "作業フォルダー内で、分かっている単純なコマンドだけ自動。それ以外は確認します。プロジェクト自身のスクリプト（make、npm）は何でも実行できます。"
            },
            "aiPassed": {
                ro: "%1 cereri acceptate singur de la pornire.",
                en: "%1 requests let through since the start.",
                ja: "起動後に%1件を自動許可。"
            },
            "aiTieAsk": {
                ro: "Răspunde la cereri din notificări",
                en: "Answer requests from notifications",
                ja: "通知から確認に答える"
            },
            "aiTie": {
                ro: "Leagă de shell",
                en: "Tie to the shell",
                ja: "シェルにつなぐ"
            },
            "aiTieDesc": {
                ro: "Cererile lui vin ca notificări cu Acceptă și Refuză. Adaugă o linie în setările programului și o scoate când oprești. Merge de la următoarea conversație; Codex îți cere să o aprobi cu /hooks.",
                en: "Its requests come as notifications with Allow and Refuse. Adds a line to the program's settings and takes it out when turned off. Works from the next session; Codex asks you to approve it with /hooks.",
                ja: "確認が「許可」「拒否」付きの通知で届きます。プログラムの設定に1行追加し、オフで取り除きます。次のセッションから有効。Codexでは /hooks で承認が必要です。"
            },
            "aiTieNone": {
                ro: "Nu e instalat",
                en: "Not installed",
                ja: "未インストール"
            },
            "aiTieBroken": {
                ro: "Setările lui nu se pot citi",
                en: "Its settings cannot be read",
                ja: "設定を読めません"
            },
            "aiTell": {
                ro: "Ce te anunță",
                en: "What you are told",
                ja: "通知する内容"
            },
            "aiTellDesc": {
                ro: "Sunetul e cel de la Anunțuri, din pagina Pe ecran.",
                en: "The sound is the one under Notices, on the On screen page.",
                ja: "音は「画面」ページの通知と同じです。"
            },
            "aiTell_ask": {
                ro: "Cere voie",
                en: "Asks for leave",
                ja: "確認"
            },
            "aiTell_done": {
                ro: "A terminat",
                en: "Finished",
                ja: "完了"
            },
            "aiTell_near": {
                ro: "Limita e aproape gata",
                en: "A limit is nearly spent",
                ja: "上限間近"
            },
            "aiTell_new": {
                ro: "Limita s-a reînnoit",
                en: "A limit has renewed",
                ja: "上限の更新"
            },
            "aiAdd": {
                ro: "Adaugă altul",
                en: "Add another",
                ja: "ほかを追加"
            },
            "aiAddDesc": {
                ro: "Scrie numele unei aplicații sau o comandă de terminal.",
                en: "Type the name of an app or a terminal command.",
                ja: "アプリ名かターミナルのコマンドを入力。"
            },
            "aiAddHint": {
                ro: "Aplicație sau comandă",
                en: "App or command",
                ja: "アプリ名またはコマンド"
            },
            "aiAddCmd": {
                ro: "Ca o comandă",
                en: "As a command",
                ja: "コマンドとして"
            },
            "barAi": {
                ro: "Butonul AI din bară",
                en: "AI button in the bar",
                ja: "バーのAIボタン"
            },
            "barAiDesc": {
                ro: "Arată AI-ul pe care îl folosești și deschide lista lor.",
                en: "Shows the AI you use and opens their list.",
                ja: "使っているAIを表示し、一覧を開きます。"
            },
            "barAiPct": {
                ro: "Procentul lângă el",
                en: "The percentage beside it",
                ja: "使用率の表示"
            },
            "barAiPctDesc": {
                ro: "Cât ai folosit din limita cea mai plină, pe ore sau pe săptămână.",
                en: "How much of the fullest limit is used, hourly or weekly.",
                ja: "時間・週のうち、より使っている上限の割合。"
            }
        })
}
