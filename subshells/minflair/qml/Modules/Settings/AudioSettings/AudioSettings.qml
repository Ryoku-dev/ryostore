import "Components"
import QtQuick
import "../../../Core/Components"

AppContainer {
    AudioDeviceSection {
        input: false
    }

    AudioDeviceSection {
        input: true
    }

    AudioMixer {
    }

}
