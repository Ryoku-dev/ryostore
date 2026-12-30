import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Ryoku.Ui.Singletons as RyokuUi
import shell.services as Ryoku
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's MprisService. Upstream listed installed players
// with a python script, followed only the configured player and fell back to
// playerctl and killall. In Ryoku:
// - the active player is the configured one (Settings > Integrations) when it
//   is on the bus, otherwise Ryoku's shared now-playing pick (Ryoku.Media), so
//   the widgets follow the same player as the rest of the desktop;
// - the installed players come from the desktop entries Quickshell already
//   parsed (DesktopEntries), filtered with upstream's rules;
// - launching goes through Ryoku's launcher (Ryoku.AppLaunch, or RyokuUi.Spawn
//   for a custom command), quitting through the player's own MPRIS Quit;
// - shuffle and loop only act on players that support them over MPRIS.
Item {
    id: root

    readonly property var managedPlayers: Ryoku.Media.playerSet
    readonly property var availablePlayers: root.scanPlayers(DesktopEntries.applications ? DesktopEntries.applications.values : [])
    readonly property var availablePlayerIds: root.availablePlayers.map((p) => {
        return p.id;
    })
    readonly property var playerDisplayNames: {
        let names = {
        };
        for (let i = 0; i < root.availablePlayers.length; i++)
            names[root.availablePlayers[i].id] = root.availablePlayers[i].name;
        return names;
    }
    property var configuredPlayer: null
    readonly property var activePlayer: root.configuredPlayer || Ryoku.Media.player
    readonly property int positionInterval: 1000
    readonly property string trackTitle: (activePlayer?.trackTitle || "").trim()
    readonly property string trackArtist: (activePlayer?.trackArtist || "").trim()
    readonly property bool hasTrack: trackTitle !== "" || trackArtist !== ""
    readonly property var playerOptions: {
        const ids = ["none"];
        for (const id of availablePlayerIds.concat(SettingsService.musicPlayer)) {
            if (id && id !== "custom" && !ids.includes(id))
                ids.push(id);
        }
        ids.push("custom");
        return ids;
    }
    readonly property bool isPlaying: root.activePlayer !== null && root.activePlayer !== undefined && root.activePlayer.isPlaying
    readonly property string activePlayerName: {
        if (!root.activePlayer)
            return "";

        let id = (root.activePlayer.identity || "").toLowerCase();
        let bus = (root.activePlayer.dbusName || "").toLowerCase();
        if (id.includes("spotify") || bus.includes("spotify"))
            return "Spotify";

        if (id.includes("youtube") || bus.includes("youtube"))
            return "YouTube Music";

        if (id.includes("kew") || bus.includes("kew"))
            return "Kew";

        if (id.includes("vlc") || bus.includes("vlc"))
            return "VLC";

        if (id.includes("mpv") || bus.includes("mpv"))
            return "mpv";

        return root.activePlayer.identity || root.getDisplayName(SettingsService.musicPlayer);
    }

    readonly property var knownPlayers: ["spotify", "youtube-music", "kew", "vlc", "mpv", "amberol", "rhythmbox", "clementine", "strawberry", "cider", "audacious", "deadbeef", "elisa", "lollypop", "tauonmb", "tauon", "quodlibet", "sayonara", "musique", "feishin", "supersonic", "g4music", "shortwave", "tidal-hifi", "nuclear", "celluloid", "dopamine", "foobar2000", "sonora", "harmony", "museeks", "deezer"]
    readonly property var excludeKeywords: ["mixer", "volume control", "recorder", "capture", "test utility", "equalizer", "editor", "effects", "converter", "settings"]
    readonly property var excludeExecs: ["pavucontrol", "obs", "qv4l2", "qvidcap", "audacity", "easyeffects", "helvum", "alsamixer", "pw-top", "wireplumber", "qpaeq", "sound-recorder"]

    // Upstream's get_music_players.py rules, applied to the parsed entries.
    function scanPlayers(entries) {
        let results = [];
        let seenIds = {
        };
        let seenExecs = {
        };
        for (let i = 0; i < entries.length; i++) {
            let e = entries[i];
            if (!e || e.noDisplay)
                continue;

            let argv = Array.from(e.command || []).map((a) => {
                return String(a);
            });
            let clean = argv.join(" ").replace(/^\/usr\/bin\//, "");
            let baseBin = (argv[0] || "").replace(/^.*\//, "");
            let execLower = baseBin.toLowerCase();
            let name = String(e.name || "").trim();
            let nameLower = name.toLowerCase();
            let stem = String(e.id || "").toLowerCase();
            if (root.excludeExecs.some((x) => {
                return execLower.includes(x);
            }) || root.excludeKeywords.some((x) => {
                return nameLower.includes(x);
            }))
                continue;

            let cats = Array.from(e.categories || []).map((c) => {
                return String(c);
            });
            let isKnown = root.knownPlayers.some((k) => {
                return execLower.includes(k) || nameLower.includes(k) || stem.includes(k);
            });
            let isPlayer = (cats.indexOf("Player") !== -1 || cats.indexOf("Music") !== -1 || (cats.indexOf("AudioVideo") !== -1 && cats.indexOf("Video") === -1 && cats.indexOf("Audio") !== -1)) && !["Recorder", "Mixer", "Settings", "Editor"].some((x) => {
                return cats.indexOf(x) !== -1;
            });
            if (!(isKnown || isPlayer) || baseBin === "")
                continue;

            let playerId = execLower;
            for (let k = 0; k < root.knownPlayers.length; k++) {
                let kp = root.knownPlayers[k];
                if (execLower.includes(kp) || stem.includes(kp) || nameLower.includes(kp)) {
                    playerId = kp;
                    break;
                }
            }
            if (seenIds[playerId] || seenExecs[baseBin])
                continue;

            seenIds[playerId] = true;
            seenExecs[baseBin] = true;
            results.push({
                "id": playerId,
                "name": name,
                "exec": clean,
                "icon": e.icon || "music",
                "terminal": e.runInTerminal === true,
                "desktopEntry": String(e.id || "")
            });
        }
        results.sort((a, b) => {
            return a.name.toLowerCase().localeCompare(b.name.toLowerCase());
        });
        return results;
    }

    function toggleShuffle() {
        if (root.activePlayer && root.activePlayer.shuffleSupported)
            root.activePlayer.shuffle = !root.activePlayer.shuffle;

    }

    function cycleLoop() {
        if (!root.activePlayer || !root.activePlayer.loopSupported)
            return ;

        let curr = root.activePlayer.loopState;
        let nextState = 0;
        // Cycle: None (0) -> Playlist (2) -> Track (1) -> None (0)
        if (curr === 0)
            nextState = 2;
        else if (curr === 2)
            nextState = 1;
        else
            nextState = 0;
        root.activePlayer.loopState = nextState;
    }

    function getDisplayName(id) {
        if (!id || id === "none")
            return "None";

        if (id === "custom")
            return "Custom Command";

        if (root.playerDisplayNames && root.playerDisplayNames[id])
            return root.playerDisplayNames[id];

        return id.split('-').map((word) => {
            return word.charAt(0).toUpperCase() + word.slice(1);
        }).join(' ');
    }

    function getPlayerById(id) {
        for (let i = 0; i < root.availablePlayers.length; i++) {
            if (root.availablePlayers[i].id === id)
                return root.availablePlayers[i];

        }
        return null;
    }

    function matchesConfiguredPlayer(p) {
        if (!p)
            return false;

        let pref = (SettingsService.musicPlayer || "").toLowerCase().trim();
        if (!pref || pref === "none")
            return false;

        let id = (p.identity || "").toLowerCase();
        let desktop = (p.desktopEntry || "").toLowerCase();
        let bus = (p.dbusName || "").toLowerCase();
        if (pref === "custom") {
            let cmd = (SettingsService.musicPlayerCommand || "").toLowerCase().trim();
            if (!cmd)
                return false;

            let bin = cmd.split(" ")[0].replace(/^.*\//, '');
            if (!bin || bin === "kitty" || bin === "sh" || bin === "bash") {
                let parts = cmd.split(" ");
                for (let k = 1; k < parts.length; k++) {
                    if (!parts[k].startsWith("-")) {
                        bin = parts[k].replace(/^.*\//, '');
                        break;
                    }
                }
            }
            return bin !== "" && (id.includes(bin) || desktop.includes(bin) || bus.includes(bin));
        }
        if (pref === "youtube-music" || pref === "youtube")
            return id.includes("youtube") || desktop.includes("youtube") || bus.includes("youtube");

        if (pref === "spotify" || pref === "kew" || pref === "vlc" || pref === "mpv")
            return id.includes(pref) || desktop.includes(pref) || bus.includes(pref);

        let playerObj = getPlayerById(pref);
        if (playerObj) {
            let targetDesktop = (playerObj.desktopEntry || "").toLowerCase();
            let targetName = (playerObj.name || "").toLowerCase();
            let targetId = (playerObj.id || "").toLowerCase();
            let targetBin = (playerObj.exec || "").toLowerCase().split(" ")[0].replace(/^.*\//, '');
            if (targetDesktop && desktop !== "" && (desktop === targetDesktop || desktop.includes(targetDesktop) || targetDesktop.includes(desktop)))
                return true;

            if (targetId && (id.includes(targetId) || (desktop !== "" && desktop.includes(targetId)) || bus.includes(targetId)))
                return true;

            if (targetName && (id.includes(targetName) || (id !== "" && targetName.includes(id))))
                return true;

            if (targetBin && (id.includes(targetBin) || (desktop !== "" && desktop.includes(targetBin)) || bus.includes(targetBin)))
                return true;

        }
        return id.includes(pref) || (desktop !== "" && desktop.includes(pref)) || bus.includes(pref);
    }

    function getPlayerScore(p) {
        if (!p)
            return -100;

        let score = 0;
        let bus = (p.dbusName || "").toLowerCase();
        // Strongly prefer dedicated app MPRIS services over generic browser wrappers
        if (bus.includes("chromium") || bus.includes("chrome") || bus.includes("brave"))
            score -= 10;

        if (p.shuffleSupported)
            score += 5;

        if (p.loopSupported)
            score += 5;

        return score;
    }

    function updatePlayer() {
        let players = root.managedPlayers || [];
        let matchingPlaying = null;
        let matchingPaused = null;
        for (let i = 0; i < players.length; i++) {
            let p = players[i];
            if (!p || !matchesConfiguredPlayer(p))
                continue;

            if (p.isPlaying) {
                if (!matchingPlaying || getPlayerScore(p) > getPlayerScore(matchingPlaying))
                    matchingPlaying = p;

            } else {
                if (!matchingPaused || getPlayerScore(p) > getPlayerScore(matchingPaused))
                    matchingPaused = p;

            }
        }
        let chosen = matchingPlaying || matchingPaused || null;
        if (root.configuredPlayer !== chosen)
            root.configuredPlayer = chosen;

    }

    function setDefaultPlayer(id, command) {
        if (!playerOptions.includes(id))
            return;

        if (id === "custom") {
            if (command !== undefined)
                SettingsService.musicPlayerCommand = command;
        } else {
            SettingsService.musicPlayerCommand = id === "none" ? "" : (getPlayerById(id)?.exec || id);
        }
        SettingsService.musicPlayer = id;
    }

    function formatTime(s) {
        if (isNaN(s) || s < 0)
            return "0:00";

        let m = Math.floor(s / 60), sec = Math.floor(s % 60);
        return m + ":" + (sec < 10 ? "0" : "") + sec;
    }

    function launchPlayer() {
        if (!SettingsService.musicPlayer || SettingsService.musicPlayer === "" || SettingsService.musicPlayer === "none")
            return ;

        let playerObj = getPlayerById(SettingsService.musicPlayer);
        if (SettingsService.musicPlayer !== "custom" && playerObj) {
            let entry = DesktopEntries.byId(playerObj.desktopEntry);
            if (entry) {
                Ryoku.AppLaunch.run(entry);
                return ;
            }
        }
        let cmd = SettingsService.musicPlayer === "custom" ? SettingsService.musicPlayerCommand : (playerObj ? playerObj.exec : (SettingsService.musicPlayerCommand || SettingsService.musicPlayer));
        if (!cmd || cmd.trim() === "")
            return ;

        let parts = cmd.trim().split(" ").filter((x) => {
            return x !== "";
        });
        if (playerObj && playerObj.terminal)
            parts = ["ryoku-app", "terminal", "--"].concat(parts);

        RyokuUi.Spawn.runApp(parts, {
            "label": "minflair-music-player"
        });
    }

    // Upstream killed the configured binary; MPRIS Quit asks the player to
    // close itself instead.
    function killConfiguredPlayer() {
        let p = root.configuredPlayer;
        if (p && p.canQuit)
            p.quit();

    }

    Connections {
        function onMusicPlayerChanged() {
            root.updatePlayer();
        }

        function onMusicPlayerCommandChanged() {
            root.updatePlayer();
        }

        target: SettingsService
    }

    onManagedPlayersChanged: root.updatePlayer()
    onAvailablePlayersChanged: root.updatePlayer()

    Instantiator {
        model: root.managedPlayers

        delegate: Connections {
            required property var modelData

            function onPlaybackStateChanged() {
                root.updatePlayer();
            }

            function onTrackTitleChanged() {
                root.updatePlayer();
            }

            target: modelData
        }

    }

}
