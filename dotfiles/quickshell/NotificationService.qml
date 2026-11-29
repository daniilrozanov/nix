pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
    id: root

    readonly property int popupWidth: 300
    readonly property int popupLimit: 4
    readonly property int popupGap: 8
    readonly property int popupTopOffset: 38
    readonly property int historyLimit: 10
    readonly property int historyMaxHeight: 600
    readonly property int defaultTimeout: 5000
    readonly property int criticalTimeout: 15000
    readonly property int replyTimeout: 10000

    property bool dnd: false
    property int unread: 0
    property var history: []
    property bool historyOpen: false
    property var historyScreen: null
    property int sequence: 0

    readonly property int popupCount: server.trackedNotifications.values.length

    readonly property NotificationServer server: NotificationServer {
        keepOnReload: true
        actionsSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        inlineReplySupported: true
        persistenceSupported: true

        onNotification: n => root.receive(n)
    }

    function receive(n) {
        if (!root.dnd || n.urgency === NotificationUrgency.Critical)
            n.tracked = true;
        if (!root.historyOpen)
            root.unread++;
        root.history = [root.snapshot(n)].concat(root.history).slice(0, root.historyLimit);
    }

    function snapshot(n) {
        root.sequence++;
        return {
            key: root.sequence,
            summary: n.summary,
            body: n.body,
            appName: n.appName,
            appIcon: n.appIcon,
            desktopEntry: n.desktopEntry,
            image: n.image,
            urgency: n.urgency,
            actions: [],
            hasInlineReply: false
        };
    }

    function timeoutFor(n) {
        if (n.hasInlineReply)
            return root.replyTimeout;
        if (n.expireTimeout > 0)
            return n.expireTimeout * 1000;
        if (n.expireTimeout === 0)
            return 0;
        return n.urgency === NotificationUrgency.Critical ? root.criticalTimeout : root.defaultTimeout;
    }

    function fileUrl(path) {
        return path.startsWith("/") ? "file://" + path : path;
    }

    function iconFor(n) {
        if (n.image)
            return root.fileUrl(n.image);
        if (n.appIcon)
            return n.appIcon.startsWith("/") ? root.fileUrl(n.appIcon) : Quickshell.iconPath(n.appIcon, true);
        const entry = n.desktopEntry ? DesktopEntries.heuristicLookup(n.desktopEntry) : null;
        return entry && entry.icon ? Quickshell.iconPath(entry.icon, true) : "";
    }

    function defaultAction(n) {
        for (let i = 0; i < n.actions.length; i++)
            if (n.actions[i].identifier === "default")
                return n.actions[i];
        return null;
    }

    function userActions(n) {
        const out = [];
        for (let i = 0; i < n.actions.length; i++)
            if (n.actions[i].identifier !== "default")
                out.push(n.actions[i]);
        return out;
    }

    function finish(n) {
        if (!n.resident)
            n.dismiss();
    }

    function activate(n) {
        const action = root.defaultAction(n);
        if (action)
            action.invoke();
        root.finish(n);
    }

    function invokeAction(n, action) {
        action.invoke();
        root.finish(n);
    }

    function reply(n, text) {
        n.sendInlineReply(text);
        root.finish(n);
    }

    function removeHistory(key) {
        root.history = root.history.filter(entry => entry.key !== key);
    }

    function clearHistory() {
        root.history = [];
    }

    function toggleHistory(screen) {
        const sameScreen = root.historyScreen && root.historyScreen.name === screen.name;
        if (root.historyOpen && sameScreen) {
            root.historyOpen = false;
            return;
        }
        root.historyScreen = screen;
        root.historyOpen = true;
        root.unread = 0;
    }

    function toggleDnd() {
        root.dnd = !root.dnd;
    }
}
