import QtQuick
pragma Singleton

// Ryoku adapter for minflair's ComponentService. Upstream read the minflair
// installer's preferences file to learn which dotfile components (kitty, font
// sync, sddm, ...) it had installed. The Ryoku store item installs none of
// them; Ryoku owns the terminal, fonts and greeter. So no component is ever
// reported as enabled and no file is read.
QtObject {
    function isEnabled(componentId) {
        return false;
    }

}
