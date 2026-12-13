pragma Singleton
import QtQuick
import shell.services as Ryoku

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

    // Cycles performance -> balanced -> power-saver, as upstream does.
    function cycle() {
        if (profile === "") return
        var profiles = ["performance", "balanced", "power-saver"]
        var index = profiles.indexOf(profile)
        if (index < 0) return
        Ryoku.PowerProfiles.setProfile(profiles[(index + 1) % profiles.length])
    }
}
