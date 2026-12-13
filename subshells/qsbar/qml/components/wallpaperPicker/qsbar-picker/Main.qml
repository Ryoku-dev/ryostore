import QtQuick
import Quickshell
import "../../../panels"
import "../../../core"

// QS Bar's image picker as the wallpaper picker, in the style the qsbar
// settings choose (`qsbar.pickerStyle`: tanzaku filmstrip, hearthstone hand or
// carousel). Super+W (Ryogami's `ui` verb forwarding to `ryoku-shell
// wallpaper-picker`) and the bar's picker button reach it through Ryoku's
// route. A wallpaper pick goes to Ryogami (`ryogami wallpaper set`); the
// panel never draws the wallpaper itself. The bar's theme button opens it in
// theme mode (PickerRequest).
Scope {
    id: root

    readonly property bool shown: picker.imagePickerVisible

    function show(mon) { picker.openOn(mon, PickerRequest.take()) }
    function hide() { picker.imagePickerVisible = false }
    function toggle(mon) {
        if (root.shown) root.hide()
        else root.show(mon)
    }
    function stateDump() {
        return ({
            shown: root.shown,
            mode: picker.imagePickerMode,
            style: picker.pickerStyle,
            output: picker.activePopupScreen ? String(picker.activePopupScreen.name) : ""
        })
    }

    PickerRoot { id: picker }

    // Only the selected style is instantiated, as on the bar.
    LazyLoader { active: picker.pickerStyle === "tanzaku";     ImageCarouselPanel       { root: picker } }
    LazyLoader { active: picker.pickerStyle === "hearthstone"; ImageCarouselHearthstone { root: picker } }
    LazyLoader { active: picker.pickerStyle === "carousel";    ImageCarouselCarousel    { root: picker } }
}
