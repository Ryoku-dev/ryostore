pragma Singleton

import QtQuick
import Quickshell

Singleton {
    function get(url: url, onSuccess: var, onError: var, headers: var): void {
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            const metadata = {
                statusCode: xhr.status,
                headers: {}
            };
            for (const line of xhr.getAllResponseHeaders().split(/\r?\n/)) {
                const [, name, value] = line.match(/^([^:]+):\s*(.*)$/) ?? [];
                if (name)
                    metadata.headers[name.toLowerCase()] = value;
            }
            if (xhr.status >= 200 && xhr.status < 300)
                onSuccess?.(xhr.responseText, metadata);
            else
                onError?.(xhr.statusText || `HTTP ${xhr.status}`, metadata);
        };
        xhr.open("GET", url);
        for (const name in headers ?? {})
            xhr.setRequestHeader(name, headers[name]);
        xhr.send();
    }

    function resetCookies(): void {}
}
