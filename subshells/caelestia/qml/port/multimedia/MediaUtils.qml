pragma Singleton

import QtQuick
import Quickshell

// Upstream's MediaUtils: what the file dialog may pick, by extension.
Singleton {
    function isImage(path: string): bool {
        return /\.(png|jpe?g|webp|gif|bmp|svg|avif|tiff?)$/i.test(path);
    }

    function isVideo(path: string): bool {
        return /\.(mp4|mkv|webm|mov|avi|m4v)$/i.test(path);
    }

    function isSupported(path: string): bool {
        return isImage(path) || isVideo(path);
    }
}
