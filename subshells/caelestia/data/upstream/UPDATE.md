## Upstream update: caelestia

- [caelestia-dots/shell](https://github.com/caelestia-dots/shell): [18e5e002c550 → d4880a2b7a95](https://github.com/caelestia-dots/shell/compare/18e5e002c5504e32842fa5d7e0af997f24a8779e...d4880a2b7a95968ff5797bb2846e501e5335f730)
- [caelestia-dots/cli](https://github.com/caelestia-dots/cli): [0a8354190367 → b81a8da3e274](https://github.com/caelestia-dots/cli/compare/0a835419036758daa3600c50a52f38f2a4136e80...b81a8da3e274355e629bc597083f7ad1df1676e7)

**13 things Ryoku does not ship, 213 decisions, 3 places to merge by hand in 2 files.** 283 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] QML module `Caelestia`, used by qml/components/StateLayer.qml, qml/components/annotation/AnnotationSubmenu.qml, qml/components/controls/ColourPicker.qml and 22 more
- [ ] QML module `Caelestia.Blobs`, used by qml/components/annotation/AnnotationWindow.qml, qml/components/filedialog/FileDialog.qml, qml/modules/dashboard/media/LyricsInfo.qml and 5 more
- [ ] QML module `Caelestia.Components`, used by qml/components/annotation/Annotation.qml, qml/components/annotation/AnnotationSubmenu.qml, qml/components/annotation/AnnotationToolbar.qml and 31 more
- [ ] QML module `Caelestia.Config`, used by qml/components/MaterialIcon.qml, qml/components/StateLayer.qml, qml/components/StyledText.qml and 173 more
- [ ] QML module `Caelestia.I18n`, used by qml/components/annotation/AnnotationToolbar.qml, qml/components/annotation/AnnotationWindow.qml, qml/components/controls/ColourPicker.qml and 80 more
- [ ] QML module `Caelestia.Ipc`, used by qml/daemons/IpcReceiver.qml
- [ ] QML module `Caelestia.Models`, used by qml/components/filedialog/FolderContents.qml, qml/components/widgets/notifs/NotifActions.qml, qml/components/widgets/notifs/NotifAvatar.qml and 8 more
- [ ] QML module `Caelestia.Multimedia`, used by qml/components/filedialog/FolderContents.qml, qml/components/widgets/WallpaperImpl.qml, qml/components/widgets/notifs/NotifAvatar.qml and 5 more
- [ ] QML module `Caelestia.Scheme`, used by qml/components/Logo.qml, qml/components/MaterialIcon.qml, qml/components/StateLayer.qml and 182 more
- [ ] QML module `Caelestia.Services`, used by qml/modules/background/Visualiser.qml, qml/modules/dashboard/Performance.qml, qml/modules/dashboard/dash/Media.qml and 12 more
- [ ] QML module `Caelestia.Shaders`, used by qml/components/widgets/WallpaperImpl.qml, qml/modules/overlays/RegionClients.qml
- [ ] QML module `Caelestia.State`, used by qml/components/controls/ColourPicker.qml, qml/components/widgets/WallpaperImpl.qml, qml/daemons/Shortcuts.qml and 6 more
- [ ] QML module `M3Shapes`, used by qml/components/annotation/AnnotationSubmenu.qml, qml/components/controls/LoadingIndicator.qml, qml/components/filedialog/FolderContents.qml and 14 more

### What changes for people

- rewrite in C++ backed by lib (#189)
- use tokens for bluetooth width (#2503)
- animate notif replacements (#2454)
- support all dynamic schemes (#2444)
- add internal IPC registry + wallpaper IPC (#2438)
- use recording state from the lib (#2437)
- add standalone region picker, annotate &amp; IPC (#2297)
- improve region picker + add annotations (#2296)
- allow video profile pics (#2269)
- improve file dialog (#2267)
- support custom notif actions via hints (#2259)
- add notif models (#2246)
- ... and 1 more. The full list is in `data/upstream/report.json`.
- Plus 12 fixes, such as: set explicit size on notif dock placeholder (#2469)

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target without a name in qml/services/InternalIpc.qml

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `qml/modules/nexus/pages/wallandstyle/ColourSelect.qml`: upstream changed the source of Ryoku adapter qml/modules/nexus/pages/wallandstyle/ColourSelect.qml since 18e5e002c550: 4 lines added, 4 lines removed
- [ ] `qml/port/components/ButtonRow.qml`: upstream changed the source of Ryoku adapter qml/port/components/ButtonRow.qml since 18e5e002c550: 1 line added, 0 lines removed
- [ ] `qml/port/components/LazyListView.qml`: upstream changed the source of Ryoku adapter qml/port/components/LazyListView.qml since 18e5e002c550: 23 lines added, 246 lines removed
- [ ] `qml/port/images/ImageAnalyser.qml`: upstream changed the source of Ryoku adapter qml/port/images/ImageAnalyser.qml since 18e5e002c550: 0 lines added, 62 lines removed
- [ ] `qml/port/models/FileSystemModel.qml`: upstream changed the source of Ryoku adapter qml/port/models/FileSystemModel.qml since 18e5e002c550: 13 lines added, 5 lines removed
- [ ] `qml/port/multimedia/VisualSource.qml`: upstream changed the source of Ryoku adapter qml/port/multimedia/VisualSource.qml since 18e5e002c550: 5 lines added, 3 lines removed
- [ ] `qml/port/services/BeatTracker.qml`: upstream changed the source of Ryoku adapter qml/port/services/BeatTracker.qml since 18e5e002c550: 6 lines added, 6 lines removed
- [ ] `qml/port/services/HyprExtras.qml`: upstream changed the source of Ryoku adapter qml/port/services/HyprExtras.qml since 18e5e002c550: 7 lines added, 4 lines removed
- [ ] `qml/port/shaders/Shaders.qml`: upstream changed the source of Ryoku adapter qml/port/shaders/Shaders.qml since 18e5e002c550: 15 lines added, 0 lines removed
- [ ] `qml/port/state/PersistentState.qml`: upstream changed the source of Ryoku adapter qml/port/state/PersistentState.qml since 18e5e002c550: 3 lines added, 0 lines removed
- [ ] `qml/port/core/CUtils.qml`: upstream changed the source of Ryoku adapter qml/port/core/CUtils.qml since 18e5e002c550: 21 lines added, 0 lines removed
- [ ] `qml/services/Brightness.qml`: upstream changed the source of Ryoku adapter qml/services/Brightness.qml since 18e5e002c550: 1 line added, 1 line removed
- [ ] `qml/services/Recorder.qml`: upstream changed the source of Ryoku adapter qml/services/Recorder.qml since 18e5e002c550: 0 lines added, 107 lines removed
- [ ] `qml/Scene.qml`: upstream changed the source of Ryoku adapter qml/Scene.qml since 18e5e002c550: 3 lines added, 2 lines removed

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/modules/launcher/services/M3Variants.qml`
- [ ] `qml/modules/lock/NotifGroup.qml`
- [ ] `qml/modules/sidebar/NotifGroupList.qml`
- [ ] `qml/services/Colours.qml`
- [ ] `qml/services/Wallpapers.qml`

**A type these files use was removed or moved**

- [ ] `qml/components/filedialog/FolderContents.qml`, `qml/components/filedialog/Sidebar.qml`: uses Sizes, which upstream removed
- [ ] `qml/modules/drawers/ContentWindow.qml`: uses ScreenCorners, which upstream removed
- [ ] `qml/modules/launcher/AppList.qml`: uses VariantItem, which upstream removed
- [ ] `qml/modules/lock/Media.qml`: uses FadeImage, which upstream moved to qml/components/widgets/FadeImage.qml
- [ ] `qml/modules/sidebar/NotifGroupList.qml`: uses Notif, which upstream removed
- [ ] `qml/modules/utilities/cards/Record.qml`: uses Ref, which upstream removed

**Not allowed by the store's checks**

- [ ] `qml/components/Logo.qml`, `qml/components/MaterialIcon.qml`, `qml/components/StateLayer.qml`, `qml/components/StyledText.qml`, `qml/daemons/Shortcuts.qml`: relative import &#x27;../port/core/Scheme&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/components/annotation/Annotation.qml`, `qml/components/annotation/AnnotationSubmenu.qml`, `qml/components/annotation/AnnotationToolbar.qml`, `qml/components/annotation/AnnotationWindow.qml`, `qml/components/annotation/ToolbarButton.qml`, `qml/components/controls/ButtonBase.qml`, `qml/components/controls/CircularIndicator.qml`, `qml/components/controls/CircularProgress.qml`, `qml/components/controls/ColourPicker.qml`, `qml/components/controls/FilledSlider.qml` and 66 more: relative import &#x27;../../port/core/Scheme&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/components/widgets/notifs/NotifActions.qml`, `qml/components/widgets/notifs/NotifAvatar.qml`, `qml/components/widgets/notifs/NotifGroupCard.qml`, `qml/components/widgets/notifs/NotifGroupHeader.qml`, `qml/components/widgets/notifs/NotifItem.qml`, `qml/modules/bar/components/ActiveWindow.qml`, `qml/modules/bar/components/Clock.qml`, `qml/modules/bar/components/OsIcon.qml`, `qml/modules/bar/components/Power.qml`, `qml/modules/bar/components/StatusIcons.qml` and 73 more: relative import &#x27;../../../port/core/Scheme&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/daemons/IpcReceiver.qml`: relative import &#x27;../port/core/Ipc&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/modules/bar/components/status/BatteryStatus.qml`, `qml/modules/bar/components/workspaces/ActiveIndicator.qml`, `qml/modules/bar/components/workspaces/GapMarkers.qml`, `qml/modules/bar/components/workspaces/OccupiedBg.qml`, `qml/modules/bar/components/workspaces/SpecialWorkspaces.qml`, `qml/modules/bar/components/workspaces/Workspace.qml`, `qml/modules/bar/components/workspaces/Workspaces.qml`, `qml/modules/bar/popouts/kblayout/KbLayout.qml`, `qml/modules/nexus/pages/apps/AllApps.qml`, `qml/modules/nexus/pages/apps/AppInfo.qml` and 11 more: relative import &#x27;../../../../port/core/Scheme&#x27; points at nothing in the item, so this file cannot load

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve caelestia <file>`; it takes the paths of the decisions too.

- [ ] `qml/components/containers/StyledWindow.qml`: line 21
- [ ] `qml/modules/sidebar/NotifDockList.qml`: line 66, 73

<details>
<summary>What upstream changed at each place</summary>

`qml/components/containers/StyledWindow.qml`

Line 21:

```diff
     contentItem.Tokens.screen: screen.name
+
+    Component.onCompleted: {
+        const rule = {
+            match: {
+                namespace: WlrLayershell.namespace
+            }
+        };
+        if (animType === StyledWindow.Fade)
+            rule.animation = "fade";
+        else if (animType === StyledWindow.NoAnim)
+            rule.no_anim = true;
+
+        Hypr.extras.registerLayerRule(rule);
+    }
```

`qml/modules/sidebar/NotifDockList.qml`

Line 66:

```diff
-            LazyListView.trackViewport: !notifInner.expanded && notifInner.nonAnimHeight < notifInner.implicitHeight
-            LazyListView.preferredHeight: closed ? 0 : notifInner.nonAnimHeight
-            LazyListView.visibleHeight: notifInner.implicitHeight
-            implicitHeight: notifInner.implicitHeight
+            Component.onDestruction: {
+                if (closed && expanded)
+                    toggleExpand(false);
+            }
+
+            LazyListView.trackViewport: !expanded && card.nonAnimHeight < card.implicitHeight
+            LazyListView.preferredHeight: closed ? 0 : card.nonAnimHeight
+            LazyListView.visibleHeight: card.implicitHeight
+            implicitHeight: card.implicitHeight
```

Line 73:

```diff
             opacity: LazyListView.removing || closed || LazyListView.adding ? 0 : 1
-            scale: LazyListView.removing || closed ? 0.6 : LazyListView.adding ? 0 : 1
+            scale: LazyListView.adding ? 0 : 1
```


</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`qml/modules/nexus/pages/wallandstyle/ColourSelect.qml` (18e5e002c550)

```diff
@@ -2,8 +2,8 @@
 import QtQuick.Layouts
 import Caelestia.Config
 import Caelestia.I18n
+import Caelestia.Scheme
 import qs.components
-import qs.services
 import qs.modules.nexus.common
 
 PageBase {
@@ -26,21 +26,21 @@
             MaterialIcon {
                 Layout.alignment: Qt.AlignHCenter
                 text: "handyman"
-                color: Colours.palette.m3outlineVariant
+                color: Colours.palette.outlineVariant
                 fontStyle: Tokens.font.icon.extraLarge
             }
 
             StyledText {
                 Layout.alignment: Qt.AlignHCenter
                 text: Tr.tr("Page under construction")
-                color: Colours.palette.m3outlineVariant
+                color: Colours.palette.outlineVariant
                 font: Tokens.font.title.large
             }
 
             StyledText {
                 Layout.alignment: Qt.AlignHCenter
                 text: Tr.tr("This page will be available in a future update.")
-                color: Colours.palette.m3outlineVariant
+                color: Colours.palette.outlineVariant
                 font: Tokens.font.body.large
             }
         }
```

`qml/port/components/ButtonRow.qml` (18e5e002c550)

```diff
@@ -28,6 +28,7 @@
 
 private:
     void relayout();
+    void connectOptionalSignal(const QQuickItem* child, const char* signature);
     static qreal getMorphExpansion(const QQuickItem* item);
 
     bool m_dirty;
```

`qml/port/components/LazyListView.qml` (18e5e002c550)

```diff
@@ -1,37 +1,20 @@
 #pragma once
 
-#include <qabstractitemmodel.h>
-#include <qhash.h>
-#include <qobject.h>
-#include <qqmlcomponent.h>
 #include <qqmlintegration.h>
 #include <qquickitem.h>
-#include <qrect.h>
-#include <qset.h>
-#include <qvariant.h>
-#include <qvector.h>
 
-#include <functional>
-#include <utility>
+#include "lazyviewbase.hpp"
 
 namespace caelestia::shell::components {
 
-class LazyListViewAttached : public QObject {
+class LazyListViewAttached : public LazyViewAttached {
     Q_OBJECT
 
-    Q_PROPERTY(qreal preferredHeight READ preferredHeight WRITE setPreferredHeight NOTIFY preferredHeightChanged)
     Q_PROPERTY(qreal visibleHeight READ visibleHeight WRITE setVisibleHeight NOTIFY visibleHeightChanged)
     Q_PROPERTY(qreal layoutY READ layoutY NOTIFY layoutYChanged)
-    Q_PROPERTY(bool ready READ ready NOTIFY readyChanged)
-    Q_PROPERTY(bool adding READ adding NOTIFY addingChanged)
-    Q_PROPERTY(bool removing READ removing NOTIFY removingChanged)
-    Q_PROPERTY(bool trackViewport READ trackViewport WRITE setTrackViewport NOTIFY trackViewportChanged)
 
 public:
     explicit LazyListViewAttached(QObject* parent = nullptr);
-
-    [[nodiscard]] qreal preferredHeight() const;
-    void setPreferredHeight(qreal height);
 
     [[nodiscard]] qreal visibleHeight() const;
     void setVisibleHeight(qreal height);
...
```

`qml/port/images/ImageAnalyser.qml` (18e5e002c550)

```diff
@@ -1,62 +0,0 @@
-#pragma once
-
-#include <qfuture.h>
-#include <qfuturewatcher.h>
-#include <qobject.h>
-#include <qpointer.h>
-#include <qqmlintegration.h>
-#include <qquickitem.h>
-
-namespace caelestia::shell::images {
-
-class ImageAnalyser : public QObject {
-    Q_OBJECT
-    QML_ELEMENT
-
-    Q_PROPERTY(QString source READ source WRITE setSource NOTIFY sourceChanged)
-    Q_PROPERTY(QQuickItem* sourceItem READ sourceItem WRITE setSourceItem NOTIFY sourceItemChanged)
-    Q_PROPERTY(int rescaleSize READ rescaleSize WRITE setRescaleSize NOTIFY rescaleSizeChanged)
-    Q_PROPERTY(QColor dominantColour READ dominantColour NOTIFY dominantColourChanged)
-    Q_PROPERTY(qreal luminance READ luminance NOTIFY luminanceChanged)
-
-public:
-    explicit ImageAnalyser(QObject* parent = nullptr);
-
-    [[nodiscard]] QString source() const;
-    void setSource(const QString& source);
-
-    [[nodiscard]] QQuickItem* sourceItem() const;
-    void setSourceItem(QQuickItem* sourceItem);
-
-    [[nodiscard]] int rescaleSize() const;
-    void setRescaleSize(int rescaleSize);
-
-    [[nodiscard]] QColor dominantColour() const;
-    [[nodiscard]] qreal luminance() const;
-
-    Q_INVOKABLE void requestUpdate();
-
-signals:
...
```

`qml/port/models/FileSystemModel.qml` (18e5e002c550)

```diff
@@ -5,15 +5,17 @@
 #include <qdiriterator.h>
 #include <qfilesystemwatcher.h>
 #include <qfuture.h>
-#include <qimagereader.h>
 #include <qmimedatabase.h>
+#include <qmimetype.h>
 #include <qobject.h>
 #include <qqmlintegration.h>
 #include <qqmllist.h>
 
+#include "util/refgated.hpp"
+
 namespace caelestia::shell::models {
 
-class FileSystemEntry : public QObject {
+class FileSystemEntry : public util::RefGated {
     Q_OBJECT
     QML_ELEMENT
     QML_UNCREATABLE("FileSystemEntry instances can only be retrieved from a FileSystemModel")
@@ -28,6 +30,7 @@
     Q_PROPERTY(bool isDir READ isDir CONSTANT)
     Q_PROPERTY(bool isImage READ isImage CONSTANT)
     Q_PROPERTY(QString mimeType READ mimeType CONSTANT)
+    Q_PROPERTY(QString mimeComment READ mimeComment CONSTANT)
 
 public:
     explicit FileSystemEntry(const QString& path, QString relativePath, QObject* parent = nullptr);
@@ -42,6 +45,7 @@
     [[nodiscard]] bool isDir() const;
     [[nodiscard]] bool isImage() const;
     [[nodiscard]] QString mimeType() const;
+    [[nodiscard]] QString mimeComment() const;
 
     void updateRelativePath(const QDir& dir);
 
@@ -57,8 +61,12 @@
     mutable bool m_isImage;
     mutable bool m_isImageInitialised;
 
...
```

`qml/port/multimedia/VisualSource.qml` (18e5e002c550)

```diff
@@ -10,7 +10,6 @@
 #include <qtimer.h>
 #include <qurl.h>
 #include <qvariantanimation.h>
-#include <qvideoframe.h>
 
 #include <atomic>
 
@@ -102,16 +101,18 @@
     void setSourceSize(const QSize& sourceSize);
     void updateImageRect();
     void setImagePath(const QUrl& imagePath);
+    void load();
+    void setLocalPath(const QString& path);
     void refresh();
     void loadBucket(const QSize& bucket);
     void watchWindow(QQuickWindow* window);
-    void onVideoFrame(const QVideoFrame& frame);
+    void onPreviewStored();
+    void onVideoFrame();
     void onMediaStatusChanged(QMediaPlayer::MediaStatus status);
     void syncPlayer();
     void easeTo(qreal rate);
     void onEaseFinished();
     void unload();
-    [[nodiscard]] QString localPath() const;
     [[nodiscard]] QUrl rawUrl() const;
     [[nodiscard]] Qt::AspectRatioMode aspectMode() const;
 
@@ -122,6 +123,7 @@
     bool m_scalable = false;
     QUrl m_imagePath;
     QString m_source;
+    QString m_localPath;
     bool m_playing = false;
     FillMode m_fillMode = FillMode::PreserveAspectCrop;
     QObject* m_videoOutput = nullptr;
```

`qml/port/services/BeatTracker.qml` (18e5e002c550)

```diff
@@ -16,7 +16,7 @@
     ~BeatProcessor() override;
 
 signals:
-    void beat(smpl_t bpm);
+    void beat(float bpm);
 
 protected:
     void process() override;
@@ -31,21 +31,21 @@
     Q_OBJECT
     QML_ELEMENT
 
-    Q_PROPERTY(smpl_t bpm READ bpm NOTIFY bpmChanged)
+    Q_PROPERTY(float bpm READ bpm NOTIFY bpmChanged)
 
 public:
     explicit BeatTracker(QObject* parent = nullptr);
 
-    [[nodiscard]] smpl_t bpm() const;
+    [[nodiscard]] float bpm() const;
 
 signals:
     void bpmChanged();
-    void beat(smpl_t bpm);
+    void beat(float bpm);
 
 private:
-    smpl_t m_bpm;
+    float m_bpm;
 
-    void updateBpm(smpl_t bpm);
+    void updateBpm(float bpm);
 };
 
 } // namespace caelestia::shell::services
```

`qml/port/services/HyprExtras.qml` (18e5e002c550)

```diff
@@ -16,19 +16,20 @@
     QML_ELEMENT
     Q_MOC_INCLUDE("hyprdevices.hpp")
 
-    Q_PROPERTY(QVariantHash options READ options NOTIFY optionsChanged)
+    Q_PROPERTY(QVariantMap options READ options NOTIFY optionsChanged)
     Q_PROPERTY(caelestia::shell::services::hypr::HyprDevices* devices READ devices CONSTANT)
 
 public:
     explicit HyprExtras(QObject* parent = nullptr);
 
-    [[nodiscard]] QVariantHash options() const;
+    [[nodiscard]] QVariantMap options() const;
     [[nodiscard]] HyprDevices* devices() const;
 
     Q_INVOKABLE void message(const QString& message);
     Q_INVOKABLE void batchMessage(const QStringList& messages);
     Q_INVOKABLE void batchRequest(const QStringList& requests, const QJSValue& callback);
-    Q_INVOKABLE void applyOptions(const QVariantHash& options);
+    Q_INVOKABLE void applyOptions(const QVariantMap& options);
+    Q_INVOKABLE void registerLayerRule(const QVariantMap& rule);
 
     Q_INVOKABLE void refreshOptions();
     Q_INVOKABLE void refreshDevices();
@@ -49,7 +50,8 @@
     QLocalSocket* m_socket;
     bool m_socketValid;
 
-    QVariantHash m_options;
+    QVariantMap m_options;
+    QStringList m_layerRules;
     HyprDevices* const m_devices;
 
     SocketState m_optionsRefresh;
@@ -59,6 +61,7 @@
     void socketStateChanged(QLocalSocket::LocalSocketState state);
     void readEvent();
     void handleEvent(const QString& event);
+    void applyLayerRules();
 
...
```

`qml/port/shaders/Shaders.qml` (18e5e002c550)

```diff
@@ -76,6 +76,21 @@
 
 #undef TRANSITION
 
+#define SHADER(name)                                                                                                   \
+    Q_PROPERTY(QUrl name READ name CONSTANT)                                                                           \
+                                                                                                                       \
+public:                                                                                                                \
+    [[nodiscard]] static QUrl name() {                                                                                 \
+        return { QStringLiteral("qrc:/shaders/" #name ".frag.qsb") };                                                  \
+    }                                                                                                                  \
+                                                                                                                       \
+private:
+
+    SHADER(superellipse)
+    SHADER(occluder)
+
+#undef SHADER
+
 public:
     explicit Shaders(QObject* parent = nullptr)
         : QObject(parent) {};
```

`qml/port/state/PersistentState.qml` (18e5e002c550)

```diff
@@ -1,4 +1,6 @@
 #pragma once
+
+#include <qstringlist.h>
 
 #include "settings/rootnode.hpp"
 #include "settings/singleton.hpp"
@@ -12,6 +14,7 @@
 
     STATE_GLOBAL_PROPERTY(bool, wallpaperPlaying, true)
     STATE_GLOBAL_PROPERTY(bool, doNotDisturb, false)
+    STATE_GLOBAL_PROPERTY(QStringList, recentColours, {})
 
 public:
     explicit PStateRoot(const QString& path, PStateRoot* fallback = nullptr, QObject* parent = nullptr);
```

`qml/port/core/CUtils.qml` (18e5e002c550)

```diff
@@ -1,5 +1,6 @@
 #pragma once
 
+#include <qfont.h>
 #include <qlist.h>
 #include <qobject.h>
 #include <qqmlintegration.h>
@@ -14,11 +15,19 @@
     QML_SINGLETON
 
     Q_PROPERTY(QString version READ version CONSTANT)
+    Q_PROPERTY(QString cliVersion READ cliVersion CONSTANT)
+    Q_PROPERTY(QString libVersion READ libVersion CONSTANT)
+    Q_PROPERTY(QString quickshellVersion READ quickshellVersion NOTIFY quickshellVersionChanged)
     Q_PROPERTY(QString qtVersion READ qtVersion CONSTANT)
 
 public:
     // No-op for declaring variable/expression dependencies in QML bindings
     Q_INVOKABLE static void dependency(const QVariant& value);
+
+    Q_INVOKABLE static bool matchesGlob(const QString& text, const QString& pattern, bool caseSensitive = true);
+
+    // Flattens markdown to a single line of rich text
+    Q_INVOKABLE static QString elideMarkdown(const QString& markdown, const QFont& font, qreal width);
 
     Q_INVOKABLE void saveItem(
         QQuickItem* target, const QUrl& path, const QJSValue& onSaved = {}, const QJSValue& onFailed = {});
@@ -38,7 +47,19 @@
     Q_INVOKABLE static QList<QQuickItem*> findChildrenMatching(QQuickItem* root, const QString& pattern);
 
     [[nodiscard]] static QString version();
+    [[nodiscard]] static QString cliVersion();
+    [[nodiscard]] static QString libVersion();
+    [[nodiscard]] QString quickshellVersion();
     [[nodiscard]] static QString qtVersion();
+
+signals:
+    void quickshellVersionChanged();
+
+private:
...
```

`qml/services/Brightness.qml` (18e5e002c550)

```diff
@@ -109,7 +109,7 @@
         onPressed: root.decreaseBrightness()
     }
 
-    IpcHandler {
+    InternalIpc.Handler {
         function get(): real {
             return getFor("active");
         }
```

`qml/services/Recorder.qml` (18e5e002c550)

```diff
@@ -1,107 +0,0 @@
-pragma Singleton
-
-import QtQuick
-import Quickshell
-import Quickshell.Io
-import qs.services
-
-Singleton {
-    id: root
-
-    readonly property alias running: props.running
-    readonly property alias paused: props.paused
-    readonly property alias elapsed: props.elapsed
-    property int refCount: 0
-    property bool needsStart
-    property list<string> startArgs
-    property bool needsStop
-    property bool needsPause
-
-    function start(extraArgs = []): void {
-        needsStart = true;
-        startArgs = extraArgs;
-        checkProc.running = true;
-    }
-
-    function stop(): void {
-        needsStop = true;
-        checkProc.running = true;
-    }
-
-    function togglePause(): void {
-        needsPause = true;
-        checkProc.running = true;
-    }
-
-    PersistentProperties {
-        id: props
-
-        property bool running: false
...
```

`qml/Scene.qml` (18e5e002c550)

```diff
@@ -8,7 +8,6 @@
 import Quickshell
 import Caelestia.Config
 import qs.services
-import qs.modules.areapicker
 import qs.modules.background
 import qs.modules.drawers
 import qs.modules.lock
@@ -24,6 +23,7 @@
         Notifs;
         Players;
         Brightness;
+        LibConfig;
         Weather.reload();
 
         if (GlobalConfig.utilities.vpn.enabled)
@@ -43,7 +43,6 @@
     // Modules
     Background {}
     Drawers {}
-    AreaPicker {}
 
     Loader {
         active: Config.lock.enabled
@@ -52,7 +51,9 @@
 
     // Daemons
     Shortcuts {}
+    IpcReceiver {}
     BatteryMonitor {}
+    BlurController {}
     GameMode {}
     IdleInhibit {}
     IdleMonitors {}
```


</details>

### Warnings

- Derive on upstream head failed: src/caelestia/data/schemes/*/*/*.txt: matches no file

<details>
<summary>10 new files</summary>

- qml/components/filedialog/DialogState.qml
- qml/components/filedialog/FooterSearch.qml
- qml/components/widgets/notifs/NotifGroupList.qml
- qml/components/widgets/notifs/NotifSwipeArea.qml
- qml/daemons/BlurController.qml
- qml/modules/drawers/PanelBlobs.qml
- qml/modules/overlays/RegionSelectOverlay.qml
- qml/modules/overlays/RegionState.qml
- data/source/plugin/Config/libconfig.hpp
- qml/services/InternalIpc.qml

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- daemons/GameMode.qml: 0 added or changed, 1 removed or changed
- daemons/Shortcuts.qml: 0 added or changed, 1 removed or changed
- modules/lock/Lock.qml: 1 added or changed, 0 removed or changed
- services/Audio.qml: 0 added or changed, 1 removed or changed
- services/Brightness.qml: 0 added or changed, 1 removed or changed
- services/Hypr.qml: 1 added or changed, 2 removed or changed
- services/InternalIpc.qml: 1 added or changed, 0 removed or changed
- services/Notifs.qml: 0 added or changed, 1 removed or changed
- services/Players.qml: 0 added or changed, 1 removed or changed
- services/Wallpapers.qml: 0 added or changed, 1 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 52 upstream commits</summary>

- [e2548b68985b](https://github.com/caelestia-dots/shell/commit/e2548b68985bd4f5103e58b34c1eb519b9192842) — Danny Atropos: fix(services): prevent caps/num lock binds from being shadowed (#2425)
- [39fab9b5c7d8](https://github.com/caelestia-dots/shell/commit/39fab9b5c7d8d8e3544af9396e4936eaea29ce45) — Danny Atropos: fix(config): import vmap in utilitiesconfig (#2430)
- [886941fe29f8](https://github.com/caelestia-dots/shell/commit/886941fe29f8bcefe0a0d2cddeb6bd3ed0eee20e) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [691289d4dbfd](https://github.com/caelestia-dots/shell/commit/691289d4dbfdaa23437f62276ff1ffd6c9327880) — 2 * r + 2 * t: refactor: use lib in multimedia module (#2241)
- [d7da41fdad86](https://github.com/caelestia-dots/shell/commit/d7da41fdad86f1b8f72d65633be1172629fdcfd1) — 2 * r + 2 * t: feat: add C++ scheme module (#2242)
- [a16c9a396ed8](https://github.com/caelestia-dots/shell/commit/a16c9a396ed82e212eed4a30fd0ec7b1b1526f61) — 2 * r + 2 * t: refactor!: migrate to C++ scheme module (#2244)
- [d80556bc2e37](https://github.com/caelestia-dots/shell/commit/d80556bc2e37e6aaabce57157a8723ba38d82289) — 2 * r + 2 * t: build: use lib CMake macros (#2245)
- [db5a1e571f02](https://github.com/caelestia-dots/shell/commit/db5a1e571f0253807d2293cbabf23fd83944671a) — 2 * r + 2 * t: feat(models): add notif models (#2246)
- [5c96659ba4f7](https://github.com/caelestia-dots/shell/commit/5c96659ba4f7d8dfa003d26527585cd7987b3b70) — 2 * r + 2 * t: refactor: wire up notif models to QML (#2247)
- [bad3e455a0aa](https://github.com/caelestia-dots/shell/commit/bad3e455a0aac89c3e80061f6c85062efc67600d) — 2 * r + 2 * t: refactor(models,notifs): per monitor popup notifs (#2255)
- [7490f463be2d](https://github.com/caelestia-dots/shell/commit/7490f463be2db2fb13331180ca0c935860fad755) — 2 * r + 2 * t: feat(notifs): support custom notif actions via hints (#2259)
- [8c92a8cffdeb](https://github.com/caelestia-dots/shell/commit/8c92a8cffdeba9cd3768fc9eb26762e0c2b7d74f) — 2 * r + 2 * t: fix(notifs): invoke default for actionOnClick (#2262)
- [039ff5c89730](https://github.com/caelestia-dots/shell/commit/039ff5c89730d1044ef38d1f34a5a88cc287a214) — 2 * r + 2 * t: feat(components)!: improve file dialog (#2267)
- [c0451ad8fb4d](https://github.com/caelestia-dots/shell/commit/c0451ad8fb4d65e3ee16f6b7d45fa1db6cd14ec0) — 2 * r + 2 * t: perf(multimedia): thumbnail videos without loading player (#2268)
- [36cc254b2a9a](https://github.com/caelestia-dots/shell/commit/36cc254b2a9abfb61c1a5c6789c49e4b334a56f6) — 2 * r + 2 * t: feat(dash,lock): allow video profile pics (#2269)
- [de243690eaf0](https://github.com/caelestia-dots/shell/commit/de243690eaf07e32e1616d77cdafdca10e2467fc) — 2 * r + 2 * t: feat!: improve region picker + add annotations (#2296)
- [94e2e4b4a974](https://github.com/caelestia-dots/shell/commit/94e2e4b4a974c68899fe5a3f4d3ee86c96360642) — 2 * r + 2 * t: feat: add standalone region picker, annotate &amp; IPC (#2297)
- [0314f12c46e6](https://github.com/caelestia-dots/shell/commit/0314f12c46e69ce3bd64d0b8ac1925b84603c378) — 2 * r + 2 * t: fix: resolve opaque qml types (#2300)
- [ffd9b9cf43f5](https://github.com/caelestia-dots/shell/commit/ffd9b9cf43f5a0177c1b923d98c17cf6a061ea6f) — 2 * r + 2 * t: refactor(scheme,settings): use FileWatcher from lib (#2385)
- [8b3ba15e1daa](https://github.com/caelestia-dots/shell/commit/8b3ba15e1daae75a1c53d9c91c31262bd3b2fe74) — 2 * r + 2 * t: feat(services): use recording state from the lib (#2437)
- [4a11471febb8](https://github.com/caelestia-dots/shell/commit/4a11471febb83d54e95a5196aee7af2db34dd0cb) — 2 * r + 2 * t: feat!: add internal IPC registry + wallpaper IPC (#2438)
- [23152036d05a](https://github.com/caelestia-dots/shell/commit/23152036d05a1292a8449a990d25b108ac482327) — 2 * r + 2 * t: refactor(config)!: move wall dir &amp; smart scheme to lib config (#2443)
- [2db5a09bbce3](https://github.com/caelestia-dots/shell/commit/2db5a09bbce3876703419cee31be631335570d81) — 2 * r + 2 * t: feat(scheme): support all dynamic schemes (#2444)
- [dd7414e21f71](https://github.com/caelestia-dots/shell/commit/dd7414e21f7185ac0c4b1bea15b7beb9cff9ff91) — Danny Atropos: chore(nix): add caelestia-lib input mapping (#2448)
- [9e9bc9b93eb6](https://github.com/caelestia-dots/shell/commit/9e9bc9b93eb67a560aa5f685d29acc8e6d1beedc) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [2d186dd796cf](https://github.com/caelestia-dots/shell/commit/2d186dd796cff6fc0f171fa10773ddb295de84c7) — 2 * r + 2 * t: ci: use reusable workflows from .github (#2446)
- [392906cbcc7a](https://github.com/caelestia-dots/shell/commit/392906cbcc7a6c8397f81af1140fb23020f964d7) — 2 * r + 2 * t: build(nix): expose plugin manifest on main derivation (#2451)
- [6243d2dd327d](https://github.com/caelestia-dots/shell/commit/6243d2dd327d920b602083a2b5940178bc64e355) — 2 * r + 2 * t: fix(models): emit notify when notif image changes (#2453)
- [ebe500dd4262](https://github.com/caelestia-dots/shell/commit/ebe500dd4262158962ddde541511141b3214d284) — 2 * r + 2 * t: feat(components): animate notif replacements (#2454)
- [5eed782b5e25](https://github.com/caelestia-dots/shell/commit/5eed782b5e25a07529d0c4922af6449aac8ab61f) — 2 * r + 2 * t: fix(overlays): set region select open on complete (#2456)
- [6dfba1227ff4](https://github.com/caelestia-dots/shell/commit/6dfba1227ff4fa018c9e45ab60b7d2467c2a4de1) — 2 * r + 2 * t: fix(components): elide compact notif bodies (#2459)
- [9a7020641b63](https://github.com/caelestia-dots/shell/commit/9a7020641b63351145671497b56f808f4a7daf91) — Shrewdy was taken: fix(nix): update quickshell flake url (#2478)
- [84a08ca45e2e](https://github.com/caelestia-dots/shell/commit/84a08ca45e2e9d1ad65080a50048d206e61a2804) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [be1da29ae455](https://github.com/caelestia-dots/shell/commit/be1da29ae4552cb01531c9ceb5ccc488413367a8) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [d7c301193da9](https://github.com/caelestia-dots/shell/commit/d7c301193da93492cb016e5e591cff1c64150c0a) — 2 * r + 2 * t: refactor(nexus): use component versions from lib (#2490)
- [e6457dec207f](https://github.com/caelestia-dots/shell/commit/e6457dec207fddd11c43681f66d0d8d982a67e10) — Danny Atropos: fix(lock): use feelsLike in weather info (#2502)
- [169df0fd4c8e](https://github.com/caelestia-dots/shell/commit/169df0fd4c8eb86c88816b2ae150c43be1de90e4) — Danny Atropos: feat(bar): use tokens for bluetooth width (#2503)
- [1025953ef827](https://github.com/caelestia-dots/shell/commit/1025953ef827587108a21aa8333a6c9485f50539) — Zhengyan Li: fix(utilities): correct month-end recording dates (#2501)
- [34548e2a0dc1](https://github.com/caelestia-dots/shell/commit/34548e2a0dc1e09ed51ecfe9093031380f7a21c8) — Xenrya: fix(scripts): strip c-format flags in trs.fish (#2467)
- [1134d70add4f](https://github.com/caelestia-dots/shell/commit/1134d70add4f7311a096881310af9de6cddf4e3e) — Xenrya: fix(sidebar,lock): set explicit size on notif dock placeholder (#2469)
- [3204a60813ba](https://github.com/caelestia-dots/shell/commit/3204a60813ba8cd9b1218f6e2a245b40efde5515) — 2 * r + 2 * t: ci: publish releases to the AUR (#2505)
- [d4880a2b7a95](https://github.com/caelestia-dots/shell/commit/d4880a2b7a95968ff5797bb2846e501e5335f730) — Daniel Borre: docs: update README for caelestia-cli 2.0 (#2513)
- [567814da9271](https://github.com/caelestia-dots/cli/commit/567814da9271772869e4d19cc3c06f37e70566b5) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [4f895548b3e1](https://github.com/caelestia-dots/cli/commit/4f895548b3e1b4b86aed18ac91a74c68fafa5f6f) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [86d44cad45a5](https://github.com/caelestia-dots/cli/commit/86d44cad45a50c8bb210659d4aef75f36f7cf136) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [686e9c08cc1b](https://github.com/caelestia-dots/cli/commit/686e9c08cc1bb3b01becc9daa2520d3acabb3179) — 2 * r + 2 * t: ci: add workflow to generate CI image (#196)
- [e4ab3b834cc8](https://github.com/caelestia-dots/cli/commit/e4ab3b834cc8bcb58e620fd447b144481b9e328f) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [1f428513a797](https://github.com/caelestia-dots/cli/commit/1f428513a79742df2365f297a089b96821e96b61) — 2 * r + 2 * t: feat!: rewrite in C++ backed by lib (#189)
- [979a5e79299c](https://github.com/caelestia-dots/cli/commit/979a5e79299cbd4144f59435c1754093f85f9a8b) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [7e7eabd8dc8d](https://github.com/caelestia-dots/cli/commit/7e7eabd8dc8d9c1dca0fb630f3b0abeb914a7654) — Danny Atropos: ci: align workflows with shell counterparts (#197)
- [1d30663744b1](https://github.com/caelestia-dots/cli/commit/1d30663744b1dd0eab9379806a01b94839355265) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [b81a8da3e274](https://github.com/caelestia-dots/cli/commit/b81a8da3e274355e629bc597083f7ad1df1676e7) — 2 * r + 2 * t: ci: publish releases to the AUR (#199)

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
