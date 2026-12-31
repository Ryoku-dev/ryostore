pragma ComponentBehavior: Bound
pragma Singleton
import "../../.."
import ".."
import "."
import "../functions"
import "../widgets"
import "../../../services"
import QtQuick
import QtQuick.Controls
import Qt.labs.synchronizer
import Quickshell

Singleton {
    id: root

    enum Action {
        Copy,
        Edit,
        Search,
        CharRecognition,
        Record,
        RecordWithSound,
        AskAI
    }

    property string imageSearchEngineBaseUrl: Config.options.search.imageSearch.imageSearchEngineBaseUrl
    property string fileUploadApiEndpoint: "https://litterbox.catbox.moe/resources/internals/api.php"
    readonly property string lensSearchScriptPath: FileUtils.trimFileProtocol(`${Directories.scriptPath}/images/lens-search.sh`)

    function playShutterSound(action) {
        if (action === ScreenshotAction.Action.Record || action === ScreenshotAction.Action.RecordWithSound)
            return;
        SoundService.playEvent("screenshot", ["camera-shutter", "screen-capture"]);
    }

    /**
     * `aiPath`, when given, is where the AskAI crop is written. The chat used
     * to fish the shot back out of the clipboard, which meant waiting a guessed
     * number of milliseconds for cliphist to have noticed it; a file it was
     * told the name of needs no guessing.
     */
    function getCommand(x, y, width, height, screenshotPath, action, saveDir = "", aiPath = "", recordGeometry = null) {
        // Set command for action
        const rx = Math.round(x);
        const ry = Math.round(y);
        const rw = Math.round(width);
        const rh = Math.round(height);
        const cropBase = `magick ${StringUtils.shellSingleQuoteEscape(screenshotPath)} ` + `-crop ${rw}x${rh}+${rx}+${ry} +repage`;
        // Force PNG so clipboard/tesseract stay PNG even when grim writes ppm.
        const cropToStdout = `${cropBase} png:-`;
        const cropInPlace = `${cropBase} 'png:${StringUtils.shellSingleQuoteEscape(screenshotPath)}'`;
        const cleanup = (Config.options.regionSelector.enableOverlay ?? true) ? ":" : `rm '${StringUtils.shellSingleQuoteEscape(screenshotPath)}'`;
        // Screenshot crops use native pixels, while wf-recorder expects the
        // compositor's logical, global geometry. Callers provide that second
        // coordinate space explicitly for recording actions.
        const recordX = Math.round(recordGeometry ? recordGeometry.x : x);
        const recordY = Math.round(recordGeometry ? recordGeometry.y : y);
        const recordWidth = Math.round(recordGeometry ? recordGeometry.width : width);
        const recordHeight = Math.round(recordGeometry ? recordGeometry.height : height);
        const slurpRegion = `${recordX},${recordY} ${recordWidth}x${recordHeight}`;
        const uploadAndGetUrl = filePath => {
            return `curl -sS -F reqtype=fileupload -F time=1h -F 'fileToUpload=@${StringUtils.shellSingleQuoteEscape(filePath)};filename=image.png;type=image/png' '${root.fileUploadApiEndpoint}'`;
        };
        // Ryoku: the clipboard is Ryoku's, so a copy lands in its history
        // (`ryoku-shell clip-copy` takes a file); reading text and Google Lens are
        // Ryoku's tools, which keep the shot local instead of uploading it to a host.
        const toClipboard = `( f=$(mktemp "\${XDG_RUNTIME_DIR:-/tmp}/ii-snip.XXXXXX.png") && cat > "$f" && ryoku-shell clip-copy image/png "$f"; s=$?; rm -f "$f"; exit $s )`;
        const usesLens = root.imageSearchEngineBaseUrl.indexOf("lens.google.com") !== -1;
        const annotationCommand = `${Config.options.regionSelector.annotation.useSatty ? "satty" : "swappy"} -f -`;
        switch (action) {
        case ScreenshotAction.Action.Copy:
            const copyNotify = (Config.options.regionSelector.copyNotification ?? false)
                ? " && notify-send -i camera-photo -t 4000 'Screenshot copied' 'Copied to clipboard'"
                : "";
            if (saveDir === "") {
                return ["bash", "-c", `${cropToStdout} | ${toClipboard}${copyNotify} && ${cleanup}`];
            } else {
                const targetSaveDir = saveDir.replace(/^file:\/\//, "");
                return ["bash", "-c", `mkdir -p '${StringUtils.shellSingleQuoteEscape(targetSaveDir)}' && \
                        saveFileName="screenshot-$(date '+%Y-%m-%d_%H.%M.%S').png" && \
                        savePath="${targetSaveDir}/$saveFileName" && \
                        ${cropToStdout} > "$savePath" && ryoku-shell clip-copy image/png "$savePath" && \
                        notify-send -i camera-photo -t 4000 'Screenshot saved' "Saved to: $savePath" && \
                        ${cleanup}`];
            }
            break;
        case ScreenshotAction.Action.Edit:
            if (root.imageSearchEngineBaseUrl.includes("lens.google.com")) {
                // uguu.se, the upload host for uploadbyurl, is gone (NXDOMAIN, 2026-12), so
                // Lens opened with no image. lens-search.sh has the browser post the crop to
                // Lens itself (a curl upload opens without the picture); no third-party host
                // sees the image. The crop is passed by path and deleted right after.
                const lensScript = StringUtils.shellSingleQuoteEscape(root.lensSearchScriptPath);
                return ["bash", "-c", `${cropInPlace} && bash '${lensScript}' '${StringUtils.shellSingleQuoteEscape(screenshotPath)}' `
                    + `|| notify-send -a 'Google Lens' 'Image search failed' 'Could not prepare the screenshot for Google Lens'; `
                    + `${cleanup}`];
            }
            return ["bash", "-c", `${cropToStdout} | ${annotationCommand} && ${cleanup}`];
            break;
        case ScreenshotAction.Action.Search:
            if (usesLens)
                return ["bash", "-c", `${cropInPlace} && ryoku-cmd-google-lens --file '${StringUtils.shellSingleQuoteEscape(screenshotPath)}' && ${cleanup}`];
            return ["bash", "-c", `${cropInPlace} && xdg-open "${root.imageSearchEngineBaseUrl}$(${uploadAndGetUrl(screenshotPath)})" && ${cleanup}`];
            break;
        case ScreenshotAction.Action.AskAI:
            if (aiPath === "") {
                return ["bash", "-c", `${cropToStdout} | ${toClipboard} && ${cleanup}`];
            }
            // Written first, copied from the file after, so the chat can watch
            // for the one and the clipboard still gets the other. The folder
            // is made here rather than trusted to exist: it lives under /tmp,
            // where it is created once at startup and can be swept away
            // underneath a running shell, and a crop into a missing folder
            // fails silently — the chat then waits for a file that never comes.
            const quotedAiPath = `'${StringUtils.shellSingleQuoteEscape(aiPath)}'`;
            return ["bash", "-c", `mkdir -p "$(dirname ${quotedAiPath})" && ${cropBase} ${quotedAiPath} && ryoku-shell clip-copy image/png ${quotedAiPath} && ${cleanup}`];
            break;
        case ScreenshotAction.Action.CharRecognition:
            return ["bash", "-c", `${cropInPlace} && ryoku-cmd-ocr --file '${StringUtils.shellSingleQuoteEscape(screenshotPath)}' && ${cleanup}`];
            break;
        case ScreenshotAction.Action.Record:
            return ["bash", "-c", `${Directories.recordScriptPath} --force-record --region '${slurpRegion}'`];
            break;
        case ScreenshotAction.Action.RecordWithSound:
            return ["bash", "-c", `${Directories.recordScriptPath} --force-record --region '${slurpRegion}' --sound`];
            break;
        default:
            console.warn("[Region Selector] Unknown snip action, skipping snip.");
            return;
        }
    }
}
