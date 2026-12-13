import QtQuick
import "." as Toast
Item {
    implicitWidth: 350
    implicitHeight: 110
    Toast.Main { anchors.fill: parent; notification: ({appName:"Glasspane",summary:"You're all set",body:"Explore your new desktop.",actions:[]}) }
}
