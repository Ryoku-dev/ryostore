pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "."
import "../common"

/**
 * Ryoku: the maker's product renders of earbuds, headphones, phones and a gamepad are other companies'
 * pictures, so no copy comes with the item. All are fetched from the maker's pinned commit when the
 * person asks; until then url() is empty and the widgets draw an icon.
 */
Singleton {
    id: root

    readonly property var files: ({
        "anker_q30_.png": "f050d9db9d58075770875447968e6209f8a546d5de65a339cdd2a2f849b64d23",
        "galaxy_buds_3.png": "5bab6b49f523773999c0207d8384588138830ed27653d7976ce68591b2895046",
        "galaxy_buds_3_pro.png": "c4f019bca9b6bdd41b330b8c3bf547926c1464bacfe14e21be6cda4d935a2372",
        "pixel_3d.png": "95b35b450aa44d584eebe92da71200959596ca0ac69c8317f9402affae95720c",
        "pixel_buds.png": "62717267de21b675ece78113cf661584ac9cd85e5494f3f8010d2b01ecee1746",
        "pixel_headphone1.png": "1b167b730153c0c15c279f20380da520f7b1f3778724059db87d02e7ab9feb45",
        "pixel_headphone_2_complete.png": "847d684e96f4d4bc7c2dc585a531b778f637b00cf7f7a12d3ff2646b4c5f9bfa",
        "pixel_headphone_2_front.png": "03ca9f9ec2627d6b1621f374722b1845247696462a93c1aad41ffe25e2edd80e",
        "samsung_s23.png": "2504df7e56a37ae9b949548bcadc79bef00fde7c1dbcc7bd55fd71b303d276ad",
        "samsung_s24_ultra.png": "d696395c93fb0c0037b1b570005335aa1fa67e0e437a9b897b7f1ceea17b8c59",
        "xbox_elite_series_2.png": "53df4d90ef159c0312ae4563f404548051e9481233cb2f02386f455009afef3e"
    })
    readonly property string folder: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share")
        + "/ryoku/community-parts/imi/packs/maker-pictures"
    property bool have: false
    property string error: ""
    readonly property bool busy: job.running

    function url(file: string): string {
        return root.have ? "file://" + root.folder + "/" + file : "";
    }

    function fetch(): void {
        if (job.running)
            return;
        root.error = "";
        // One file per call of the helper, stopping at the first refusal.
        job.command = ["sh", "-c", 'helper=$1; shift; while [ $# -gt 0 ]; do out=$(python3 "$helper" imi fetch maker-pictures "$1" "https://raw.githubusercontent.com/P3DROVFX/ii-p3drovfx/b72962513c8abd42add38139e1837ddd20915fac/dots/.config/quickshell/ii/assets/images/devices/$1" "$2") || { printf %s "$out"; exit 1; }; shift 2; done',
            "sh", Directories.scriptPath + "/community_parts.py"].concat(...Object.entries(root.files));
        job.running = true;
    }

    Process {
        id: job
        stdout: StdioCollector {
            onStreamFinished: {
                if (text !== "") {
                    try {
                        root.error = JSON.parse(text).error ?? "";
                    } catch (e) {
                        root.error = "The pictures could not be fetched";
                    }
                }
                probe.reload();
            }
        }
    }

    // The last file in the list is fetched last: present means all of them are.
    FileView {
        id: probe
        path: root.folder + "/xbox_elite_series_2.png"
        printErrors: false
        onLoaded: root.have = true
        onLoadFailed: root.have = false
    }
}
