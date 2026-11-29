pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool dnd: false
    property int unread: 0
    property var history: []
    property bool historyOpen: false
    property var historyScreen: null
    property int sequence: 0
    property bool keyboardWanted: false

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
        root.history = [root.snapshot(n)].concat(root.history).slice(0, Config.historyLimit);
    }

    function snapshot(n) {
        root.sequence++;
        // History is an immutable snapshot, not a live notification. Actions
        // and replies may no longer be valid after the popup is dismissed.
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
            return Config.replyNotificationTimeout;
        if (n.expireTimeout > 0)
            return n.expireTimeout * 1000;
        if (n.expireTimeout === 0)
            return 0;
        return n.urgency === NotificationUrgency.Critical ? Config.criticalNotificationTimeout : Config.defaultNotificationTimeout;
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
        const sameScreen = root.historyScreen === screen;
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
