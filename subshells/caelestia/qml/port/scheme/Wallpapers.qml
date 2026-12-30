pragma Singleton

import QtQuick
import Quickshell
import shell.services as Ryoku
import "../models"
import "../../config"
import "../../utils"

// Upstream's Caelestia.Scheme `Wallpapers` over Ryogami. A wallpaper set without `commit` is the launcher's
// preview: it shows in the shell until it is committed or reset.
Singleton {
    id: root

    property string previewed
    readonly property string currentCommitted: Ryoku.Session.wallpaper || defaultWallpaper()
    readonly property string current: previewed || currentCommitted
    readonly property alias model: files

    function setWallpaper(path: string, commit = true): void {
        previewed = path;
        if (commit)
            root.commit();
    }

    function setRandom(commit = true): void {
        if (commit)
            Quickshell.execDetached(["ryogami", "wallpaper", "random"]);
        else if (files.entries.length)
            previewed = files.entries[Math.floor(Math.random() * files.entries.length)].path;
    }

    function commit(): void {
        if (previewed)
            Quickshell.execDetached(["ryogami", "wallpaper", "set", previewed]);
    }

    function reset(): void {
        previewed = "";
    }

    function defaultWallpaper(): string {
        return Paths.absolutePath("root:/assets/wallpaper.webp");
    }

    function categoryFor(entry: FileSystemEntry): string {
        const category = entry.parentDir.slice(LibConfig.wallpapersDir.length + 1);
        return category.includes("/") ? category.slice(0, category.indexOf("/")) : category;
    }

    onCurrentCommittedChanged: previewed = ""

    FileSystemModel {
        id: files

        recursive: true
        path: LibConfig.wallpapersDir
        filter: FileSystemModel.Images | FileSystemModel.Videos
    }
}
