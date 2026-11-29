pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string previous: "\uf048"
    readonly property string pause: "\uf04c"
    readonly property string play: "\uf04b"
    readonly property string next: "\uf051"
    readonly property string muted: "\uf6a9"
    readonly property string volumeLow: "\uf026"
    readonly property string volumeMedium: "\uf027"
    readonly property string volumeHigh: "\uf028"
    readonly property string bluetooth: "\uf293"
    readonly property string bell: "\uf0f3"
    readonly property string bellOff: "\uf1f6"
    readonly property string clear: "\uf1f8"
    readonly property string close: "\uf00d"
    readonly property string trayFallback: "\uf2d2"

    property var appCache: ({})
    readonly property Connections desktopEntriesConnection: Connections {
        target: DesktopEntries
        function onApplicationsChanged() {
            // Replacing the cache also invalidates bindings that called appIcon().
            root.appCache = ({});
        }
    }

    function source(name) {
        const value = String(name || "");
        if (!value)
            return "";
        if (value.startsWith("/"))
            return "file://" + value;
        if (/^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(value))
            return value;
        return Quickshell.iconPath(value, true);
    }

    function appIcon(appId) {
        const key = String(appId || "");
        if (Object.prototype.hasOwnProperty.call(root.appCache, key))
            return root.appCache[key];
        const entry = key ? DesktopEntries.heuristicLookup(key) : null;
        const names = [entry ? entry.icon : "", key, key.toLowerCase()];
        let icon = "";
        for (const name of names) {
            icon = root.source(name);
            if (icon)
                break;
        }
        root.appCache[key] = icon;
        return icon;
    }

    function notificationIcon(notification) {
        return notification.image ? root.source(notification.image)
            : notification.appIcon ? root.source(notification.appIcon)
            : root.appIcon(notification.desktopEntry);
    }

    function mediaIcon(player) {
        if (!player)
            return "";
        return root.appIcon(player.desktopEntry)
            || root.source(Config.mediaFallbackIcon)
            || Qt.resolvedUrl("icons/audio-x-generic.svg");
    }

    function traySource(icon) {
        const prefix = "image://icon/";
        const value = String(icon || "");
        if (!value.startsWith(prefix) || value.startsWith(prefix + "/"))
            return value;
        const name = value.slice(prefix.length);
        if (Quickshell.iconPath(name, true))
            return value;
        // Some themes omit panel/symbolic variants. The image provider may
        // return a placeholder rather than Image.Error, so check the theme here.
        for (const candidate of [name.replace(/-(mute-)?symbolic$/, ""), name.replace(/-[^-]+$/, "")]) {
            const path = Quickshell.iconPath(candidate, true);
            if (path)
                return path;
        }
        // Do not send a known-missing name back to the image provider: it
        // renders a black/magenta checkerboard, not Image.Error.
        return "";
    }

    function volumeIcon(percent) {
        // Three equally sized ranges of the normal 0–100% volume scale.
        if (percent >= 67) return root.volumeHigh;
        if (percent >= 34) return root.volumeMedium;
        return root.volumeLow;
    }
}
