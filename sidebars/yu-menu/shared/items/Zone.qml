import QtQuick
import "../parts"

// One group of the bar: the items the layout puts there, in its order, with a
// separator wherever one family of items meets another.
Cluster {
    id: zone

    // the ids placed here; `wanted(id)` says whether one has something to show
    property var ids: []
    property var wanted: id => true
    property var factory: id => null
    // a separator against the middle's core, on the full bar
    property bool leads: false
    property bool trails: false

    readonly property var shown: zone.ids.filter(id => zone.wanted(id))
    function family(id) {
        return ["phone", "bluetooth", "network", "volume", "notifications", "settings", "power"].indexOf(id) >= 0
            ? "status" : id;
    }
    // the width of everything here but `id`
    function others(id) {
        let sum = 0;
        for (let i = 0; i < places.count; i++) {
            const place = places.itemAt(i);
            if (place && place.itemId !== id && place.visible)
                sum += place.width;
        }
        return sum;
    }

    Separator {
        visible: !zone.island && zone.leads && zone.shown.length > 0
        look: zone.look
    }
    Repeater {
        id: places
        // rebuilt only when the ids themselves change
        readonly property string key: JSON.stringify(zone.ids)
        model: JSON.parse(places.key)
        delegate: Row {
            id: place
            required property string modelData
            readonly property string itemId: place.modelData
            readonly property int at: zone.shown.indexOf(place.itemId)
            visible: place.at >= 0
            height: parent ? parent.height : 0
            Separator {
                visible: place.at > 0 && zone.family(zone.shown[place.at - 1]) !== zone.family(place.itemId)
                look: zone.look
            }
            Loader {
                height: parent.height
                sourceComponent: zone.factory(place.itemId)
            }
        }
    }
    Separator {
        visible: !zone.island && zone.trails && zone.shown.length > 0
        look: zone.look
    }
}
