pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter. Directories loads this in every process, the lock one
// included, so it imports nothing from shell.services: identity comes from the
// environment, the hostname and distro from two static files read once, and
// the session from Wm. Hardware strings have no source here and stay empty.

import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons

Singleton {
    id: root

    property string distroName: "Unknown"
    property string distroId: "unknown"
    property string distroIcon: ""
    readonly property string username: Quickshell.env("USER") || Quickshell.env("LOGNAME") || "user"
    property string hostname: ""
    property string homeUrl: ""
    property string documentationUrl: ""
    property string supportUrl: ""
    property string bugReportUrl: ""
    property string privacyPolicyUrl: ""
    property string logo: ""
    readonly property string desktopEnvironment: Wm.provider
    readonly property string windowingSystem: "Wayland"
    property string cpu: ""
    property string gpu: ""
    property string memory: ""
    property string disk: ""
    readonly property string shell: (Quickshell.env("SHELL") || "").split("/").pop()
    property string packages: ""
    property string installAge: ""
    property string kernelVersion: ""

    // Every field is either static or bound, so there is nothing to re-read.
    function refresh() {}

    // A hostname change (Profile page) rewrites the file; read it again.
    function refreshHostname() {
        fileHostname.reload()
    }

    function parseOsRelease(textOsRelease) {
        const prettyNameMatch = textOsRelease.match(/^PRETTY_NAME="(.+?)"/m)
        const nameMatch = textOsRelease.match(/^NAME="(.+?)"/m)
        distroName = prettyNameMatch ? prettyNameMatch[1] : (nameMatch ? nameMatch[1].replace(/Linux/i, "").trim() : "Unknown")

        const idMatch = textOsRelease.match(/^ID="?(.+?)"?$/m)
        distroId = idMatch ? idMatch[1] : "unknown"

        const homeUrlMatch = textOsRelease.match(/^HOME_URL="(.+?)"/m)
        homeUrl = homeUrlMatch ? homeUrlMatch[1] : ""
        const documentationUrlMatch = textOsRelease.match(/^DOCUMENTATION_URL="(.+?)"/m)
        documentationUrl = documentationUrlMatch ? documentationUrlMatch[1] : ""
        const supportUrlMatch = textOsRelease.match(/^SUPPORT_URL="(.+?)"/m)
        supportUrl = supportUrlMatch ? supportUrlMatch[1] : ""
        const bugReportUrlMatch = textOsRelease.match(/^BUG_REPORT_URL="(.+?)"/m)
        bugReportUrl = bugReportUrlMatch ? bugReportUrlMatch[1] : ""
        const privacyPolicyUrlMatch = textOsRelease.match(/^PRIVACY_POLICY_URL="(.+?)"/m)
        privacyPolicyUrl = privacyPolicyUrlMatch ? privacyPolicyUrlMatch[1] : ""
        const logoFieldMatch = textOsRelease.match(/^LOGO="?(.+?)"?$/m)
        logo = logoFieldMatch ? logoFieldMatch[1] : ""

        switch (distroId) {
            case "artix":
            case "arch":        distroIcon = "arch-symbolic"; break
            case "endeavouros": distroIcon = "endeavouros-symbolic"; break
            case "cachyos":     distroIcon = "cachyos-symbolic"; break
            case "nixos":       distroIcon = "nixos-symbolic"; break
            case "fedora":      distroIcon = "fedora-symbolic"; break
            case "linuxmint":
            case "ubuntu":
            case "zorin":
            case "popos":       distroIcon = "ubuntu-symbolic"; break
            case "debian":
            case "raspbian":
            case "kali":        distroIcon = "debian-symbolic"; break
            case "funtoo":
            case "gentoo":      distroIcon = "gentoo-symbolic"; break
            default:            distroIcon = "arch-symbolic"; break
        }
        if (textOsRelease.toLowerCase().includes("nyarch"))
            distroIcon = "nyarch-symbolic"

        if (logo.trim().length === 0)
            logo = distroIcon
    }

    FileView {
        id: fileOsRelease
        path: "/etc/os-release"
        printErrors: false
        onLoaded: root.parseOsRelease(fileOsRelease.text())
    }

    FileView {
        id: fileHostname
        path: "/etc/hostname"
        printErrors: false
        onLoaded: root.hostname = (fileHostname.text() || "").trim()
    }
}
