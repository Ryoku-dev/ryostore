pragma ComponentBehavior: Bound
import QtQuick
import "../../../widgets/faces" as PythonFaces

// Builds one Serpantinum face for Ryoku's desktop slot. The provider itself has
// no geometry; PythonFaceWidget reparents the loaded Item into the visible slot.
Item {
    id: prov

    property string faceId: "time"
    property string variant: "digital"
    property int screenW: 1920
    property int screenH: 1080
    property string imagePath: ""
    property bool ryokuStyle: false
    property color inkOverride: "transparent"
    property color accentOverride: "transparent"
    property string sizeOverride: ""
    property real scaleOverride: 1
    property real radiusOverride: -1
    property var optionOverrides: ({})

    readonly property var item: host.item
    readonly property bool stretchWidth: prov.faceId === "visualizer" && prov.optionOverrides
        && prov.optionOverrides.stretchWidth === true
    // Serpantinum's snake "fill screen": the face takes the whole output.
    readonly property bool fillScreen: prov.faceId === "snake" && prov.optionOverrides
        && prov.optionOverrides.fillScreen === true
    readonly property size defaultSize: prov.fillScreen
        ? Qt.size(prov.screenW, prov.screenH)
        : prov.stretchWidth
        ? Qt.size(prov.screenW, prov._defaultSize(prov.faceId).height)
        : prov._variantSize(prov.faceId + ":" + prov.variant) || prov._defaultSize(prov.faceId)
    readonly property size naturalSize: prov._naturalSize(prov.item, prov.defaultSize)
    readonly property real effectiveScale: prov.scaleOverride > 0 ? prov.scaleOverride : 1

    implicitWidth: naturalSize.width * effectiveScale
    implicitHeight: naturalSize.height * effectiveScale
    visible: false
    width: 0
    height: 0

    function _variantSize(key) {
        switch (key) {
        case "music:cover":       return Qt.size(300, 300);
        case "weather:material":  return Qt.size(400, 260);
        case "github:compact":    return Qt.size(300, 210);
        case "wellbeing:compact": return Qt.size(280, 104);
        case "wellbeing:circle":  return Qt.size(160, 160);
        case "wellbeing:week":    return Qt.size(360, 235);
        case "calendar:month":    return Qt.size(300, 320);
        }
        return null;
    }

    function _defaultSize(id) {
        switch (id) {
        case "visualizer": return Qt.size(Math.round(prov.screenW / 2), 180);
        case "snake":      return Qt.size(Math.round(prov.screenW / 2), Math.round(prov.screenH / 2));
        case "time":       return Qt.size(250, 120);
        case "music":      return Qt.size(340, 120);
        case "weather":    return Qt.size(250, 120);
        case "image":      return Qt.size(300, 200);
        case "user":       return Qt.size(260, 140);
        case "cpu":
        case "ram":
        case "temp":
        case "disk":       return Qt.size(180, 130);
        case "battery":    return Qt.size(260, 90);
        case "github":     return Qt.size(540, 180);
        case "notes":      return Qt.size(360, 260);
        case "text":       return Qt.size(320, 90);
        case "timer":      return Qt.size(360, 280);
        case "video":      return Qt.size(320, 180);
        case "uptime":     return Qt.size(280, 280);
        case "wellbeing":  return Qt.size(360, 290);
        case "calendar":   return Qt.size(280, 300);
        }
        return Qt.size(240, 160);
    }

    function _metric(face, key, fallback) {
        if (!face || face[key] === undefined)
            return fallback;
        const value = Number(face[key]);
        return Number.isFinite(value) ? value : fallback;
    }

    function _naturalSize(face, fallback) {
        const minW = Math.max(1, prov._metric(face, "minWidth", 1));
        const minH = Math.max(1, prov._metric(face, "minHeight", 1));
        const maxW = Math.max(minW, prov._metric(face, "maxWidth", 99999));
        const maxH = Math.max(minH, prov._metric(face, "maxHeight", 99999));
        const minAspect = Math.max(0, prov._metric(face, "minAspect", 0));
        const maxAspect = Math.max(minAspect, prov._metric(face, "maxAspect", 99999));
        let w = Math.max(minW, Math.min(maxW, fallback.width));
        let h = Math.max(minH, Math.min(maxH, fallback.height));

        if (minAspect > 0 && w / h < minAspect) {
            if (h * minAspect <= maxW)
                w = h * minAspect;
            else
                h = Math.max(minH, w / minAspect);
        }
        if (maxAspect > 0 && w / h > maxAspect) {
            if (h * maxAspect >= minW)
                w = h * maxAspect;
            else
                h = Math.min(maxH, w / maxAspect);
        }
        return Qt.size(w, h);
    }

    function _componentFor(id, faceVariant) {
        switch (id + ":" + faceVariant) {
        case "visualizer:bars":       return cVisualizerBars;
        case "visualizer:continuous": return cVisualizerContinuous;
        case "time:digital":          return cTimeDigital;
        case "time:analog":           return cTimeAnalog;
        case "time:minimal":          return cTimeMinimal;
        case "time:material":         return cTimeMaterial;
        case "time:materialAnalog":   return cTimeMaterialAnalog;
        case "time:lumen":            return cTimeLumen;
        case "time:stretched":        return cTimeStretched;
        case "music:cover":           return cMusicCover;
        case "weather:material":      return cWeatherMaterial;
        case "video:rect":            return cVideoRect;
        case "video:rounded":         return cVideoRounded;
        case "video:round":           return cVideoRound;
        case "uptime:default":        return cUptime;
        case "wellbeing:default":     return cWellbeing;
        case "wellbeing:compact":     return cWellbeingCompact;
        case "wellbeing:circle":      return cWellbeingCircle;
        case "wellbeing:week":        return cWellbeingWeek;
        case "calendar:default":      return cCalendar;
        case "calendar:month":        return cCalendarMonth;
        case "github:compact":        return cGithubCompact;
        case "music:full":            return cMusicFull;
        case "music:round":           return cMusicRound;
        case "music:lyrics":          return cMusicLyrics;
        case "music:simpleLyrics":    return cMusicLyricsSimple;
        case "notes:default":         return cNotes;
        case "text:default":          return cText;
        case "timer:timer":           return cTimer;
        case "timer:stopwatch":       return cStopwatch;
        case "timer:pomodoro":        return cPomodoro;
        case "weather:compact":       return cWeatherCompact;
        case "weather:full":          return cWeatherFull;
        case "weather:round":         return cWeatherRound;
        case "image:rect":            return cImageRect;
        case "image:rounded":         return cImageRounded;
        case "image:round":           return cImageRound;
        case "user:default":          return cUser;
        case "user:material":         return cUserMaterial;
        case "snake:default":         return cSnake;
        case "cpu:default":           return cCpu;
        case "cpu:circle":            return cCpuCircle;
        case "cpu:graph":             return cCpuGraph;
        case "ram:default":           return cRam;
        case "ram:circle":            return cRamCircle;
        case "ram:graph":             return cRamGraph;
        case "temp:default":          return cTemp;
        case "temp:circle":           return cTempCircle;
        case "temp:graph":            return cTempGraph;
        case "disk:default":          return cDisk;
        case "disk:circle":           return cDiskCircle;
        case "battery:default":       return cBattery;
        case "battery:circle":        return cBatteryCircle;
        case "github:default":        return cGithub;
        }
        return null;
    }

    function _applyOptions() {
        const face = prov.item;
        const opts = prov.optionOverrides;
        if (!face || !opts || typeof opts !== "object")
            return;
        for (const key in opts) {
            if (key === "imagePath" || key === "stretchWidth" || key === "fillScreen" || face[key] === undefined)
                continue;
            try {
                face[key] = opts[key];
            } catch (e) {
                // Read-only face state is not a host option.
            }
        }
    }

    onOptionOverridesChanged: _applyOptions()

    Loader {
        id: host
        active: prov._componentFor(prov.faceId, prov.variant) !== null
        sourceComponent: prov._componentFor(prov.faceId, prov.variant)
        onLoaded: prov._applyOptions()
    }

    // The faces speak the same host hook the Shima faces do: ryokuBare tells
    // the face its own plate steps aside because the slot draws the backing.
    // Without it the face paints an opaque serp plate over the Ryoku card and
    // the style toggle looks dead.
    Binding { target: prov.item; property: "ryokuBare"; value: prov.ryokuStyle; when: prov.item !== null && prov.item.ryokuBare !== undefined }
    Binding { target: prov.item; property: "inkOverride"; value: prov.inkOverride; when: prov.item !== null && prov.item.inkOverride !== undefined }
    Binding { target: prov.item; property: "accentOverride"; value: prov.accentOverride; when: prov.item !== null && prov.item.accentOverride !== undefined }
    Component { id: cVisualizerBars; PythonFaces.VisualizerFace {} }
    Component { id: cVisualizerContinuous; PythonFaces.VisualizerFaceContinuous {} }
    Component { id: cTimeDigital; PythonFaces.ClockFaceDigital {} }
    Component { id: cTimeAnalog; PythonFaces.ClockFaceAnalog {} }
    Component { id: cTimeMinimal; PythonFaces.ClockFaceMinimal {} }
    Component { id: cTimeMaterial; PythonFaces.ClockFaceMaterial {} }
    Component { id: cTimeMaterialAnalog; PythonFaces.ClockFaceMaterialAnalog {} }
    Component { id: cTimeLumen; PythonFaces.ClockFaceMaterialLumen {} }
    Component { id: cTimeStretched; PythonFaces.ClockFaceStretched {} }
    Component { id: cMusicFull; PythonFaces.MusicFace {} }
    Component { id: cMusicRound; PythonFaces.MusicFaceRound {} }
    Component { id: cMusicLyrics; PythonFaces.MusicFaceLyrics {} }
    Component { id: cMusicLyricsSimple; PythonFaces.MusicFaceLyricsSimple {} }
    Component { id: cNotes; PythonFaces.NotesFace {} }
    Component { id: cText; PythonFaces.TextFace {} }
    Component { id: cTimer; PythonFaces.TimerFace { fixedMode: 0 } }
    Component { id: cStopwatch; PythonFaces.TimerFace { fixedMode: 1 } }
    Component { id: cPomodoro; PythonFaces.TimerFace { fixedMode: 2 } }
    Component { id: cWeatherCompact; PythonFaces.WeatherFaceCompact {} }
    Component { id: cWeatherFull; PythonFaces.WeatherFaceFull {} }
    Component { id: cWeatherRound; PythonFaces.WeatherFaceRound {} }
    Component { id: cImageRect; PythonFaces.ImageFaceRect { imagePath: prov.imagePath } }
    Component { id: cImageRounded; PythonFaces.ImageFaceRounded { imagePath: prov.imagePath } }
    Component { id: cImageRound; PythonFaces.ImageFaceRound { imagePath: prov.imagePath } }
    Component { id: cUser; PythonFaces.UserFace {} }
    Component { id: cUserMaterial; PythonFaces.UserFaceMaterial {} }
    Component { id: cSnake; PythonFaces.SnakeFace {} }
    Component { id: cCpu; PythonFaces.UsageFaceBase { metric: "cpu" } }
    Component { id: cCpuCircle; PythonFaces.UsageFaceCircleBase { metric: "cpu" } }
    Component { id: cCpuGraph; PythonFaces.UsageFaceGraphBase { metric: "cpu" } }
    Component { id: cRam; PythonFaces.UsageFaceBase { metric: "ram" } }
    Component { id: cRamCircle; PythonFaces.UsageFaceCircleBase { metric: "ram" } }
    Component { id: cRamGraph; PythonFaces.UsageFaceGraphBase { metric: "ram" } }
    Component { id: cTemp; PythonFaces.UsageFaceBase { metric: "temp" } }
    Component { id: cTempCircle; PythonFaces.UsageFaceCircleBase { metric: "temp" } }
    Component { id: cTempGraph; PythonFaces.UsageFaceGraphBase { metric: "temp" } }
    Component { id: cDisk; PythonFaces.UsageFaceBase { metric: "disk" } }
    Component { id: cDiskCircle; PythonFaces.UsageFaceCircleBase { metric: "disk" } }
    Component { id: cBattery; PythonFaces.BatteryFace {} }
    Component { id: cBatteryCircle; PythonFaces.BatteryFaceCircle {} }
    Component { id: cGithub; PythonFaces.GithubFace {} }
    Component { id: cGithubCompact; PythonFaces.GithubFaceCompact {} }
    Component { id: cMusicCover; PythonFaces.MusicFaceCover {} }
    Component { id: cWeatherMaterial; PythonFaces.WeatherFaceMaterial {} }
    Component { id: cVideoRect; PythonFaces.VideoFaceRect { imagePath: prov.imagePath } }
    Component { id: cVideoRounded; PythonFaces.VideoFaceRounded { imagePath: prov.imagePath } }
    Component { id: cVideoRound; PythonFaces.VideoFaceRound { imagePath: prov.imagePath } }
    Component { id: cUptime; PythonFaces.UptimeFace {} }
    Component { id: cWellbeing; PythonFaces.WellbeingFace {} }
    Component { id: cWellbeingCompact; PythonFaces.WellbeingFaceCompact {} }
    Component { id: cWellbeingCircle; PythonFaces.WellbeingFaceCircle {} }
    Component { id: cWellbeingWeek; PythonFaces.WellbeingFaceWeek {} }
    Component { id: cCalendar; PythonFaces.CalendarFace {} }
    Component { id: cCalendarMonth; PythonFaces.CalendarFaceMonth {} }
}
