import QtQuick
import Quickshell
import "../../.."
import "../../../modules/common"
import "../../../modules/ii/background/blur"
import "../../../modules/ii/background/widgets/clock"
import "../../../modules/common/panels/lock"
import "../../../modules/ii/lock"
import "../../../services"
import "../../../ryoku"

// ii's lock screen inside Ryoku's lock process. PAM, the session lock and
// suspend protection stay Ryoku's: upstream's LockContext (its PamContext and
// fingerprint conversation) is replaced by this context, which signs in only
// through the `lock` object Ryoku hands every lock screen.
Item {
    id: root

    property var screen: null
    property var lock: null

    // ii's own lock-screen picture if the person set one, else Ryoku's current one.
    readonly property string wallpaper: {
        const own = Config.options?.background?.lockscreenWallpaperPath ?? "";
        return own !== "" && !Wallpapers.isVideoFile(own) ? "file://" + own : ryokuStill.url;
    }

    QtObject {
        id: lockContext

        signal shouldReFocus()
        signal unlocked(var targetAction)
        signal failed()
        signal fingerprintFailed()

        property string currentText: ""
        readonly property bool unlockInProgress: root.lock !== null
            && (root.lock.state === "busy" || root.lock.state === "ok")
        property bool showFailure: false
        readonly property bool fingerprintsConfigured: root.lock?.fingerprintAvailable ?? false
        readonly property bool fingerprintIndicatorVisible: lockContext.fingerprintsConfigured
            && (Config.options?.lock?.security?.fingerprint?.showIndicator ?? true)
        readonly property bool fingerprintUnavailable: !lockContext.fingerprintsConfigured
        readonly property int fingerprintMaxTries: 3
        property int fingerprintTriesLeft: lockContext.fingerprintMaxTries
        property var targetAction: LockContext.ActionEnum.Unlock

        function resetTargetAction() {
            lockContext.targetAction = LockContext.ActionEnum.Unlock;
        }
        function clearText() {
            lockContext.currentText = "";
        }
        function resetClearTimer() {
        }
        function reset() {
            lockContext.resetTargetAction();
            lockContext.clearText();
            lockContext.showFailure = false;
        }
        function tryUnlock(alsoInhibitIdle = false) {
            if (root.lock)
                root.lock.authenticate(lockContext.currentText);
        }
    }

    Connections {
        target: root.lock
        function onStateChanged() {
            if (root.lock.state === "failed") {
                lockContext.showFailure = true;
                lockContext.clearText();
                lockContext.failed();
                lockContext.shouldReFocus();
            } else if (root.lock.state === "ok") {
                lockContext.showFailure = false;
                const action = lockContext.targetAction;
                lockContext.unlocked(action);
                // A power button picked on the lock screen runs once the user is signed in.
                if (action === LockContext.ActionEnum.Poweroff)
                    RyokuHost.session.run("shutdown");
                else if (action === LockContext.ActionEnum.Reboot)
                    RyokuHost.session.run("reboot");
            }
        }
    }

    // Ryoku: upstream's LockScreen says the session is locked. Without that ii
    // keeps everything it draws off the screen, and the lock is black.
    Component.onCompleted: {
        MaterialThemeLoader.reapplyTheme();
        GlobalStates.screenLocked = true;
    }

    RyokuWallpaperStill {
        id: ryokuStill
        screen: root.screen
    }

    // Ryoku's lock is opaque, so ii's wallpaper window cannot show through it:
    // the maker's blurred picture and clock are drawn behind the surface.
    Loader {
        id: backdrop
        anchors.fill: parent
        asynchronous: true
        active: false
        sourceComponent: Item {
            Image {
                id: picture
                anchors.fill: parent
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(root.screen?.width ?? 0, root.screen?.height ?? 0)
                source: root.wallpaper
            }
            LockBlur {
                anchors.fill: parent
                sourceItem: picture
                sourceReady: picture.status === Image.Ready
                baseScale: 1
                lockAnimationActive: false
                lockLook: true
            }
            DigitalClock {
                anchors.centerIn: parent
                visible: !Config.neuralLockLayout
            }
        }
    }

    Loader {
        id: surface
        anchors.fill: parent
        focus: true
    }

    // The lock's black frame goes out first: building ii's surface takes a
    // second, and the desktop stays on screen until that frame is out.
    Timer {
        running: true
        interval: 30
        onTriggered: {
            surface.setSource(Qt.resolvedUrl("../../../modules/ii/lock/LockSurface.qml"),
                { context: lockContext, screenName: root.screen?.name ?? "" });
            backdrop.active = true;
        }
    }

    // Ryoku: never an empty lock. A surface still faded out here is dropped, its
    // password field with it, and Ryoku's own lock screen takes over (1.5 s).
    Timer {
        running: true
        interval: 1200
        onTriggered: if (!(surface.item?.edgeProgress > 0)) surface.active = false
    }
}
