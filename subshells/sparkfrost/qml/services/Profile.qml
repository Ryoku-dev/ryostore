pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Who sits at this desktop, for the Terminal menu. Everything comes from
// Settings → Identity; empty fields fall back to the account name, ~/.face,
// a generated banner and an ID derived from the machine.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") ?? ""

    function expand(path) {
        if (!path)
            return "";
        let p = String(path);
        if (p.startsWith("~"))
            p = root.home + p.slice(1);
        return p.startsWith("/") ? "file://" + p.split("/").map(encodeURIComponent).join("/") : p;
    }

    property bool hasFace: false
    property string kernel: ""
    // Ryoku keeps the name of the system it grows on in /etc/os-release, and
    // its own release beside it.
    property bool onRyoku: false
    property string osName: ""
    property string osPretty: ""
    readonly property string os: root.onRyoku ? "Ryoku Linux" : root.osPretty
    // Its short name, for the ribbon: "Arch Linux" is "Arch".
    readonly property string system: root.onRyoku ? "Ryoku" : root.osName.replace(/\s+(GNU\/)?Linux$/i, "") || "Linux"

    readonly property string name: Settings.o.profileName !== "" ? Settings.o.profileName : (Sys.user !== "" && !Privacy.on ? Sys.user : "user")
    readonly property string avatarUrl: root.expand(Settings.o.avatar !== "" ? Settings.o.avatar : (root.hasFace ? "~/.face" : ""))
    readonly property string bannerUrl: root.expand(Settings.o.banner)
    readonly property var avatarFrame: Settings.o.avatarFrame ?? ({
            x: 0.5,
            y: 0.5,
            zoom: 1
        })
    readonly property var bannerFrame: Settings.o.bannerFrame ?? ({
            x: 0.5,
            y: 0.5,
            zoom: 1
        })
    readonly property string titleTag: Settings.o.titleTag !== "" ? Settings.o.titleTag : I18n.t("defaultTag")
    readonly property string ribbon: Settings.o.ribbon !== "" ? Settings.o.ribbon : root.system
    // What can drift over the banner, in the shader's order (veil.frag).
    readonly property var veils: ["none", "snow", "embers", "stars", "rain", "petals", "mist", "engrave"]
    readonly property string bio: Settings.o.bio
    // A stable nine-digit number from the account and host, like a game UID.
    readonly property string id: {
        if (Settings.o.profileId !== "")
            return Settings.o.profileId;
        // Made from the account and the machine: it could be worked back.
        if (Privacy.on)
            return "000000000";
        const s = Sys.user + "@" + Sys.hostname;
        let h = 2166136261;
        for (let i = 0; i < s.length; i++) {
            h ^= s.charCodeAt(i);
            h = Math.imul(h, 16777619) >>> 0;
        }
        return String(100000000 + h % 900000000);
    }

    function resolve(value) {
        return String(value ?? "").replace(/\{(uptime|kernel|os|host|user)\}/g, (_, k) => k === "uptime" ? Sys.formatUptime(Sys.uptime) : k === "os" ? root.os : Privacy.mask(k === "kernel" ? root.kernel : k === "host" ? Sys.hostname : Sys.user));
    }
    function labelFor(row) {
        if (row && row.label)
            return row.label;
        const v = String(row?.value ?? "");
        if (v.includes("{uptime}"))
            return I18n.t("uptime");
        if (v.includes("{kernel}"))
            return I18n.t("kernel");
        if (v.includes("{os}"))
            return I18n.t("system");
        if (v.includes("{host}"))
            return I18n.t("host");
        return "";
    }
    readonly property var rows: (Settings.o.profileRows ?? []).map(r => ({
                label: root.labelFor(r),
                value: root.resolve(r.value)
            }))

    FileView {
        path: "/proc/sys/kernel/osrelease"
        onLoaded: root.kernel = text().trim()
    }
    FileView {
        path: "/etc/os-release"
        onLoaded: {
            const m = text().match(/^PRETTY_NAME="?([^"\n]*)"?/m);
            root.osPretty = m ? m[1] : "Linux";
            root.osName = text().match(/^NAME="?([^"\n]*)"?/m)?.[1] ?? "";
        }
    }
    FileView {
        path: "/etc/ryoku-release"
        printErrors: false
        onLoaded: root.onRyoku = true
    }
    Cmd {
        id: face
    }
    Component.onCompleted: face.run(["sh", "-c", "test -s \"$HOME/.face\" && echo y"], out => root.hasFace = String(out).trim() === "y")
}
