pragma Singleton
import QtQuick
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/PowerProfile.qml (singleton PpdProfile).
// Upstream polls and sets `powerprofilesctl`; here the profile is the daemon's
// powerprofiles topic and a change is its setProfile call.
QtObject {
    id: root
    property int subscribers: 0
    readonly property string profile: Ryoku.PowerProfiles.profile

    function acquire() { ++subscribers }
    function release() { subscribers = Math.max(0, subscribers - 1) }
    function refresh() {}
    readonly property string error: ""

    function setProfile(target) {
        if (!["power-saver", "balanced", "performance"].includes(target) || target === profile) return
        SoundEffects.play("power.profile")
        Ryoku.PowerProfiles.setProfile(target)
    }

    // Cycles performance -> balanced -> power-saver, as upstream does.
    function cycle() {
        if (profile === "") return
        var profiles = ["performance", "balanced", "power-saver"]
        var index = profiles.indexOf(profile)
        if (index < 0) return
        setProfile(profiles[(index + 1) % profiles.length])
    }
}
