// Nothing may offer to make an app of this subshell a system default: the entry
// would stay behind after switching away or removing it.
import { readFileSync } from "node:fs";
import assert from "node:assert";

const read = f => readFileSync(new URL(`../qml/apps/${f}`, import.meta.url), "utf8");

assert.match(read("gallery.qml"), /id: defaultViewerPopupLoader[^}]*?active: false\n/);
for (const card of read("gallery/GallerySettingsPage.qml").match(/DefaultViewerCard \{ store[^}]*\}/g))
    assert.match(card, /visible: false/);
assert.match(read("filemanager/views/SettingsView.qml"), /ColumnLayout \{\n\s*visible: false\n[^}]*?spacing: 3\n\n\s*SettingsSectionHeader \{\n\s*icon: "desktop_windows"/);
console.log("ok");
