pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    property string mainKeyboardName: ""
    property string layoutName: ""
    property var observedLayouts: ({})
    property int pendingLayoutSwitches: 0
    readonly property string layoutLabel: {
        for (const layout of Config.layoutLabels)
            if (root.layoutName.indexOf(layout.name) >= 0)
                return layout.label;
        return root.layoutName;
    }
    readonly property var focusedScreen: {
        for (const screen of Quickshell.screens)
            if (Hyprland.monitorFor(screen) === Hyprland.focusedMonitor)
                return screen;
        return Quickshell.screens[0] ?? null;
    }

    // Read live title/workspace/focus properties; use IPC snapshots only for
    // position, app class and focus history, which have no dedicated API.
    readonly property var clients: Hyprland.toplevels.values.map(toplevel => {
        const ipc = toplevel.lastIpcObject;
        return {
            workspace: toplevel.workspace,
            monitor: toplevel.monitor,
            title: toplevel.title,
            activated: toplevel.activated,
            mapped: ipc.mapped === true,
            appId: ipc.class || "",
            x: ipc.at ? ipc.at[0] : 0,
            y: ipc.at ? ipc.at[1] : 0,
            focusRank: ipc.focusHistoryID >= 0 ? ipc.focusHistoryID : Infinity
        };
    })

    readonly property var workspaceClients: {
        const result = {};
        for (const client of root.clients) {
            if (!client.mapped || !client.workspace)
                continue;
            const id = client.workspace.id;
            const list = result[id] || (result[id] = []);
            list.push(client);
        }
        for (const id in result)
            result[id].sort((a, b) => a.x - b.x || a.y - b.y);
        return result;
    }

    function toplevelGroups(workspace) {
        const groups = [];
        for (const client of root.workspaceClients[workspace.id] || []) {
            const previous = groups[groups.length - 1];
            if (previous && previous.appId === client.appId)
                previous.count++;
            else
                groups.push({ appId: client.appId, count: 1 });
        }
        return groups;
    }

    function titleForMonitor(monitor) {
        return root.visibleTitle(monitor, root.clients);
    }

    function visibleTitle(monitor, clients) {
        if (!monitor)
            return "";
        const special = monitor.lastIpcObject.specialWorkspace;
        const specialName = special && special.id !== 0 ? special.name : "";
        let lastActive = null;
        for (const client of clients) {
            if (!client.mapped || !client.workspace || client.monitor !== monitor)
                continue;
            const visible = specialName ? client.workspace.name === specialName
                : client.workspace === monitor.activeWorkspace;
            if (!visible)
                continue;
            if (!lastActive || client.activated || (!lastActive.activated && client.focusRank < lastActive.focusRank))
                lastActive = client;
        }
        return lastActive ? lastActive.title : "";
    }

    function nextLayout() {
        // Refresh the exact main=true keyboard also after hotplug, not just
        // at shell startup. Hyprland has no keyboard model in its QML API.
        root.pendingLayoutSwitches++;
        devices.running = true;
    }

    Process {
        id: devices
        command: ["hyprctl", "-j", "devices"]
        running: true
        stdout: StdioCollector { id: deviceOutput }
        onExited: (exitCode, exitStatus) => {
            const switches = root.pendingLayoutSwitches;
            root.pendingLayoutSwitches = 0;
            if (exitCode !== 0)
                return;
            try {
                const keyboards = JSON.parse(deviceOutput.text).keyboards || [];
                const main = keyboards.find(keyboard => keyboard.main === true);
                root.mainKeyboardName = main ? main.name : "";
                // An event arriving during the request is newer than its
                // snapshot. Keep events per keyboard, never mix their layouts.
                root.layoutName = main ? root.observedLayouts[main.name] || main.active_keymap : "";
                for (let i = 0; main && i < switches; i++)
                    Quickshell.execDetached(["hyprctl", "switchxkblayout", main.name, "next"]);
            } catch (error) {
                console.warn("Cannot parse Hyprland keyboards:", error);
            }
        }
    }

    Timer {
        id: refreshToplevels
        interval: Config.hyprlandDebounce
        onTriggered: Hyprland.refreshToplevels()
    }

    Timer {
        id: refreshMonitors
        interval: Config.hyprlandDebounce
        onTriggered: Hyprland.refreshMonitors()
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            switch (event.name) {
            case "activewindowv2": // Scrolling layout moves windows on focus.
            case "openwindow":
            case "closewindow":
            case "movewindowv2":
            case "workspacev2":
            case "moveworkspacev2":
            case "changefloatingmode":
            case "fullscreen":
            case "togglegroup":
            case "moveintogroup":
            case "moveoutofgroup":
            case "pin":
                refreshToplevels.restart();
                break;
            case "activespecial":
                refreshMonitors.restart();
                refreshToplevels.restart();
                break;
            case "configreloaded":
                root.observedLayouts = ({});
                devices.running = true;
                break;
            case "activelayout":
                // parse(2) keeps commas in the layout's name, if any.
                const parts = event.parse(2);
                root.observedLayouts[parts[0]] = parts[1];
                if (parts[0] === root.mainKeyboardName)
                    root.layoutName = parts[1];
                break;
            }
        }
    }
}
