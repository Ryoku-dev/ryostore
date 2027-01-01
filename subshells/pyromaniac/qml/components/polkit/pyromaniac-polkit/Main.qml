/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import shell.services as Ryoku
import "../../../ryoku"
import "../../../modules/polkit"

// Ryoku modular polkit prompt (`pyromaniac-polkit`).
Item {
    id: root
    width: 0
    height: 0

    RyokuAdapter {}

    PyroPolkit {
        polkit: Ryoku.Polkit
    }
}
