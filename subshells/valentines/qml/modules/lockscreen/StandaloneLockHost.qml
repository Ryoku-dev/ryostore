/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import "../../services"

Scope {
    id: lockRoot

    property bool authenticating: false
    property string errorText: ""
    property string pendingPass: ""

    PamContext {
        id: pam
        config: "login"

        onPamMessage: {
            if (responseRequired) {
                pam.respond(lockRoot.pendingPass);
            }
        }

        onCompleted: (result) => {
            lockRoot.authenticating = false;
            lockRoot.pendingPass = "";
            if (result === PamResult.Success) {
                lockRoot.errorText = "";
                sessionLock.locked = false;
                Runtime.lockActive = false;
            } else {
                lockRoot.errorText = "Wrong password";
            }
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: Runtime.lockActive

        WlSessionLockSurface {
            LockScreenContent {
                anchors.fill: parent
                authenticating: lockRoot.authenticating
                errorText: lockRoot.errorText
                onSubmitPassword: (pwd) => {
                    lockRoot.authenticating = true;
                    lockRoot.errorText = "";
                    lockRoot.pendingPass = pwd;
                    pam.start();
                }
            }
        }
    }
}
