import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi
import shell.services as Ryoku
import "../"
pragma Singleton

// Ryoku adapter for minflair's HyprlandService. Upstream read and wrote the
// compositor's own config (animations, blur, gaps, rounding, opacity, shadow,
// input) and tracked fullscreen and the keyboard layout through compositor
// events. In Ryoku the compositor is reached only through the Wm facade and
// its configuration belongs to Hub, so:
// - fullscreen and the keyboard layout come from Wm on every compositor;
// - enableAnimations and hyprShadow are minflair's own look switches, also
//   off while Ryoku reduces motion or disables shadows (power saver, game
//   mode, low power);
// - blur, gaps, rounding, borders, window opacity and input are read-only
//   mirrors: their apply functions open the Hub page that owns them;
// - wallpaper fill and crop gravity stay minflair's lock-screen look settings;
//   the transition and shuffle members belong to Ryogami now and nothing in
//   Ryoku reads them.
Item {
    id: hyprlandService

    // The user's own switches; the effective values below also follow Ryoku's
    // performance state. Writing the effective value records the user switch.
    property bool userAnimations: true
    property bool userShadow: true
    property bool enableAnimations: true
    property bool hyprShadow: true
    property bool _rebinding: false
    property real animationSpeedFactor: 1
    property string keyboardLayout: RyokuUi.Wm.keyboardLayout
    property bool wpAutoShuffle: false
    property int wpShuffleInterval: 10
    property bool wpEnableTransitions: true
    property string wpTransitionType: "grow"
    property string wpTransitionPos: "center"
    property int wpTransitionStep: 120
    property int wpTransitionFps: 60
    property int wpTransitionAngle: 30
    property string wpResizeMode: "crop"
    property string wpCropGravity: "center"
    readonly property bool hyprBlur: !Ryoku.Perf.blurDisabled
    readonly property int hyprRounding: Constants.size3Xl
    readonly property int hyprActiveOpacity: 100
    readonly property int hyprInactiveOpacity: 100
    readonly property int hyprBlurSize: 6
    readonly property int hyprBlurPasses: 4
    readonly property int hyprGapsIn: 4
    readonly property int hyprGapsOut: 8
    readonly property int hyprBorderSize: 0
    property int hyprShadowRange: 8
    property int hyprShadowRenderPower: 3
    readonly property real mouseSensitivity: 0
    readonly property string mouseAccelProfile: "flat"
    readonly property bool mouseNaturalScroll: false
    readonly property real mouseScrollFactor: 1
    readonly property bool mouseLeftHanded: false
    readonly property int mouseFollowMouse: 1
    readonly property int cursorInactiveTimeout: 5
    readonly property bool cursorNoWarps: false
    readonly property bool touchpadNaturalScroll: true
    readonly property bool touchpadTapToClick: true
    readonly property bool touchpadDisableWhileTyping: true
    readonly property bool isTrueFullscreen: RyokuUi.Wm.outputHasFullscreen(RyokuUi.Wm.focusedOutput)
    // Shell surfaces ask for no blur of their own, upstream's default too.
    readonly property bool shellBlurActive: false
    property int _layoutSteps: 0

    function isTrueFullscreenOnOutput(output) {
        return RyokuUi.Wm.outputHasFullscreen(output);
    }

    function _bindEffective() {
        _rebinding = true;
        enableAnimations = Qt.binding(() => hyprlandService.userAnimations && !Ryoku.Motion.reduce);
        hyprShadow = Qt.binding(() => hyprlandService.userShadow && !Ryoku.Perf.shadowsDisabled);
        keyboardLayout = Qt.binding(() => RyokuUi.Wm.keyboardLayout);
        _rebinding = false;
    }



    function applyHyprlandSettings() {
        SettingsService.hubOpen("window-style");
    }




    function applyMouseSettings() {
        SettingsService.hubOpen("mouse-touchpad");
    }

    Component.onCompleted: _bindEffective()
    onEnableAnimationsChanged: {
        if (_rebinding)
            return ;

        const want = userAnimations && !Ryoku.Motion.reduce;
        if (enableAnimations !== want) {
            userAnimations = enableAnimations;
            SettingsService.saveSettings();
            _bindEffective();
        }
    }
    onHyprShadowChanged: {
        if (_rebinding)
            return ;

        const want = userShadow && !Ryoku.Perf.shadowsDisabled;
        if (hyprShadow !== want) {
            userShadow = hyprShadow;
            SettingsService.saveSettings();
            _bindEffective();
        }
    }
    // A requested layout is reached by cycling the compositor's layouts, at
    // most once around the list, where the compositor can switch layouts.
    onKeyboardLayoutChanged: {
        if (_rebinding || keyboardLayout === RyokuUi.Wm.keyboardLayout)
            return ;

        const target = keyboardLayout;
        _bindEffective();
        if (!RyokuUi.Wm.caps.keyboardLayoutSwitch || RyokuUi.Wm.keyboardLayouts.indexOf(target) === -1)
            return ;

        layoutStepper.wanted = target;
        _layoutSteps = RyokuUi.Wm.keyboardLayouts.length;
        RyokuUi.Wm.cycleKeyboardLayout();
    }
    onAnimationSpeedFactorChanged: SettingsService.saveSettings()
    onHyprShadowRangeChanged: SettingsService.saveSettings()
    onHyprShadowRenderPowerChanged: SettingsService.saveSettings()
    onWpResizeModeChanged: SettingsService.saveSettings()
    onWpCropGravityChanged: SettingsService.saveSettings()

    Connections {
        id: layoutStepper

        property string wanted: ""

        function onKeyboardLayoutChanged() {
            hyprlandService._layoutSteps -= 1;
            if (RyokuUi.Wm.keyboardLayout === layoutStepper.wanted || hyprlandService._layoutSteps <= 0) {
                layoutStepper.wanted = "";
                hyprlandService._layoutSteps = 0;
                return ;
            }
            RyokuUi.Wm.cycleKeyboardLayout();
        }

        target: RyokuUi.Wm
        enabled: layoutStepper.wanted !== ""
    }

}
