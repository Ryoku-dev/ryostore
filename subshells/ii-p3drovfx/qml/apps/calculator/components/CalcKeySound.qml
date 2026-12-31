pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import QtMultimedia
import "../../../modules/common"

Item {
    function play() {
        click.play();
    }
    SoundEffect {
        id: click
        source: "file://" + Directories.shellPath("assets/calculator-click.wav")
        volume: 0.25
    }
}
