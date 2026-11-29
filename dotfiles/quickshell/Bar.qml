import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Networking
import Quickshell.Bluetooth

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 30
    exclusiveZone: implicitHeight
    color: "#161a22"

    readonly property real cm: 50
    readonly property var sink: Pipewire.defaultAudioSink

    PwObjectTracker {
        objects: [bar.sink]
    }
    readonly property var battery: UPower.displayDevice
    readonly property var battery2: {
        const devices = UPower.devices.values;
        for (let i = 0; i < devices.length; i++)
            if (String(devices[i].nativePath).indexOf("BAT2") >= 0)
                return devices[i];
        return null;
    }
    readonly property var mpd: {
        const players = Mpris.players.values;
        for (let i = 0; i < players.length; i++)
            if (players[i].dbusName === "org.mpris.MediaPlayer2.mpd")
                return players[i];
        return null;
    }
    readonly property var workspaces: Hyprland.workspaces.values.filter(ws => ws.monitor && ws.monitor.name === bar.screen.name)

    property int appsVersion: 0

    Connections {
        target: DesktopEntries

        function onApplicationsChanged() {
            bar.appsVersion++;
        }
    }

    function appIcon(cls, version) {
        const entry = cls ? DesktopEntries.heuristicLookup(cls) : null;
        const names = [entry ? entry.icon : "", cls, String(cls).toLowerCase()];
        for (let i = 0; i < names.length; i++) {
            if (!names[i]) continue;
            const path = Quickshell.iconPath(names[i], true);
            if (path) return path;
        }
        return "";
    }

    property var workspaceClients: ({})
    property var monitorTitles: ({})
    readonly property var hyprMonitor: Hyprland.monitorFor(bar.screen)
    readonly property int monitorId: hyprMonitor ? hyprMonitor.id : -1

    Process {
        id: clientsProcess

        command: ["hyprctl", "-j", "clients"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const byWorkspace = {};
                const lastActive = {};
                for (const client of JSON.parse(this.text)) {
                    if (!client.mapped || client.workspace.id < 0)
                        continue;
                    const list = byWorkspace[client.workspace.id] || (byWorkspace[client.workspace.id] = []);
                    list.push({ appId: client.class, x: client.at[0], y: client.at[1] });
                    const last = lastActive[client.monitor];
                    if (!last || client.focusHistoryID < last.focusHistoryID)
                        lastActive[client.monitor] = client;
                }
                for (const id in byWorkspace)
                    byWorkspace[id].sort((a, b) => a.x - b.x || a.y - b.y);
                bar.workspaceClients = byWorkspace;
                const titles = {};
                for (const id in lastActive)
                    titles[id] = lastActive[id].title;
                bar.monitorTitles = titles;
            }
        }
    }

    Timer {
        id: clientsDebounce

        interval: 30
        onTriggered: clientsProcess.running = true
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            clientsDebounce.restart();
            if (event.name === "activelayout") {
                const layout = event.parse(2)[1];
                keymap.value = layout.indexOf("Russian") >= 0 ? "RU" : "EN";
            }
        }
    }

    function toplevelGroups(workspace) {
        const groups = [];
        for (const client of bar.workspaceClients[workspace.id] || []) {
            const last = groups[groups.length - 1];
            if (last && last.appId === client.appId)
                last.count++;
            else
                groups.push({ appId: client.appId, count: 1 });
        }
        return groups;
    }

    function trayIcon(src) {
        const prefix = "image://icon/";
        const s = String(src);
        if (!s.startsWith(prefix) || s.startsWith(prefix + "/")) return s;
        const name = s.slice(prefix.length);
        const names = [name, name.replace(/-(mute-)?symbolic$/, ""), name.replace(/-[^-]+$/, "")];
        for (let i = 0; i < names.length; i++) {
            const path = Quickshell.iconPath(names[i], true);
            if (path) return path;
        }
        return "";
    }

    function networkLabel() {
        for (const device of Networking.devices.values) {
            if (device.type === DeviceType.Wifi) {
                for (const network of device.networks.values)
                    if (network.connected)
                        return network.name + " (" + Math.round(network.signalStrength * 100) + "%)";
            } else if (device.connected && device.network) {
                return device.network.name;
            }
        }
        return "Disconnected";
    }

    function profileLabel(profile) {
        if (profile === PowerProfile.PowerSaver) return "saver";
        if (profile === PowerProfile.Balanced) return "balanced";
        if (profile === PowerProfile.Performance) return "perf";
        return "";
    }

    readonly property var bluetoothDevice: {
        for (const device of Bluetooth.devices.values)
            if (device.connected)
                return device;
        return null;
    }

    property string cpuValue: ""
    property var cpuPrev: null

    function updateCpu(text) {
        const fields = text.split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
        const idle = fields[3];
        const total = fields.slice(0, 8).reduce((sum, value) => sum + value, 0);
        if (cpuPrev && total > cpuPrev.total)
            cpuValue = String(Math.round(100 * (1 - (idle - cpuPrev.idle) / (total - cpuPrev.total))));
        cpuPrev = { total: total, idle: idle };
    }

    PollCommand {
        id: keymap
        command: [Quickshell.shellDir + "/scripts/keymap.sh"]
        interval: 0
    }

    FileView {
        id: procStat
        path: "/proc/stat"
        onLoaded: bar.updateCpu(procStat.text())
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: procStat.reload()
    }

    PollCommand {
        id: backlight
        command: ["sh", "-c", "brightnessctl -m | cut -d, -f4"]
        interval: 0
    }

    Process {
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        running: true

        stdout: SplitParser {
            onRead: backlight.refresh()
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }


    Item {
        id: barContent

        anchors.fill: parent

        Row {
            id: workspaceRow

            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Repeater {
                model: bar.workspaces

                Item {
                    id: workspace

                    required property var modelData

                    width: content.width
                    height: barContent.height

                    Rectangle {
                        x: 0
                        width: workspace.width
                        y: workspace.height / 2
                        height: workspace.height / 2
                        visible: workspace.modelData.focused

                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "transparent" }
                            GradientStop { position: 1.0; color: "#4538bdf8" }
                        }
                    }

                    Row {
                        id: content
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            leftPadding: 6
                            text: workspace.modelData.name
                            color: workspace.modelData.focused ? "#38bdf8" : "#7d8596"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                        }

                        Repeater {
                            model: bar.toplevelGroups(workspace.modelData)

                            Item {
                                id: group

                                required property var modelData

                                readonly property string icon: bar.appIcon(modelData.appId, bar.appsVersion)
                                readonly property int overhang: modelData.count > 1 ? 5 : 0

                                anchors.verticalCenter: parent.verticalCenter
                                width: 20 + overhang
                                height: 20
                                visible: icon !== ""

                                Image {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 20
                                    height: 20
                                    sourceSize.width: 20
                                    sourceSize.height: 20
                                    source: group.icon
                                }

                                Text {
                                    id: badge

                                    visible: group.modelData.count > 1
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    text: group.modelData.count
                                    color: "#e6edf7"
                                    style: Text.Outline
                                    styleColor: "#38bdf8"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    font.bold: true
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: workspace.modelData.activate()
                    }
                }
            }
        }

        FadeClip {
            id: titleArea

            anchors.left: workspaceRow.right
            anchors.leftMargin: bar.cm
            anchors.right: rightRow.left
            anchors.rightMargin: bar.cm * 0.5
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            fadeWidth: bar.cm * 1.5

            Module {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: 0
                rightPadding: 0
                text: bar.monitorTitles[bar.monitorId] || ""
                accent: "#c9d1d9"
            }
        }

        Row {
            id: rightRow

            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            spacing: 6

            Module {
                text: bar.mpd ? "\uf048" : ""
                accent: "#c9d1d9"
                onClicked: {
                    if (bar.mpd && bar.mpd.canGoPrevious)
                        bar.mpd.previous();
                }
            }

            Module {
                text: bar.mpd ? (bar.mpd.isPlaying ? "\uf04c" : "\uf04b") : ""
                accent: "#c9d1d9"
                onClicked: {
                    if (bar.mpd && bar.mpd.canTogglePlaying)
                        bar.mpd.togglePlaying();
                }
            }

            Module {
                text: bar.mpd ? "\uf051" : ""
                accent: "#c9d1d9"
                onClicked: {
                    if (bar.mpd && bar.mpd.canGoNext)
                        bar.mpd.next();
                }
            }

            Module {
                text: bar.mpd && bar.mpd.trackTitle ? bar.mpd.trackArtist + " - " + bar.mpd.trackTitle : "stopped"
                accent: "#c9d1d9"
                onClicked: {
                    if (bar.mpd && bar.mpd.canTogglePlaying)
                        bar.mpd.togglePlaying();
                }
            }

            Row {
                height: parent.height
                spacing: 8

                Repeater {
                    model: SystemTray.items.values

                    Item {
                        id: trayItem

                        required property var modelData

                        height: parent.height
                        width: trayImage.width
                        visible: trayImage.visible

                        Image {
                            id: trayImage

                            anchors.verticalCenter: parent.verticalCenter
                            source: bar.trayIcon(trayItem.modelData.icon)
                            width: 20
                            height: 20
                            sourceSize.width: 20
                            sourceSize.height: 20
                            visible: source !== ""
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: mouse => mouse.button === Qt.LeftButton
                                ? trayItem.modelData.activate()
                                : trayItem.modelData.secondaryActivate()
                        }
                    }
                }
            }

            Module {
                readonly property var audio: bar.sink ? bar.sink.audio : null

                text: {
                    if (!audio)
                        return "";
                    if (audio.muted)
                        return "\uf6a9";
                    const volume = Math.round(audio.volume * 100);
                    const icon = volume >= 67 ? "\uf028" : volume >= 34 ? "\uf027" : "\uf026";
                    return icon + " " + volume + "%";
                }
                accent: "#93c5fd"
                onClicked: Quickshell.execDetached(["pavucontrol"])
                onRightClicked: if (audio) audio.muted = !audio.muted;
                onScrolled: delta => Quickshell.execDetached(["sh", Quickshell.env("HOME") + "/.config/hypr/volume.sh", delta > 0 ? "up" : "down"])
            }

            Module {
                readonly property var adapter: Bluetooth.defaultAdapter

                text: !adapter ? "" : adapter.enabled
                    ? "\uf293" + (bar.bluetoothDevice ? " " + bar.bluetoothDevice.name : "")
                    : "\uf293 off"
                accent: "#93c5fd"
                onClicked: Quickshell.execDetached(["blueman-manager"])
            }

            Module {
                text: bar.networkLabel()
                accent: "#67e8f9"
                onClicked: Quickshell.execDetached(["kitty", "-e", "nmtui"])
            }

            Module {
                text: bar.profileLabel(PowerProfiles.profile)
                accent: "#93c5fd"
                onClicked: {
                    const order = [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance];
                    PowerProfiles.profile = order[(order.indexOf(PowerProfiles.profile) + 1) % order.length];
                }
            }

            Module {
                text: bar.cpuValue ? bar.cpuValue + "%" : ""
                accent: "#93c5fd"
            }

            Module {
                text: backlight.value
                accent: "#fde68a"
                onScrolled: delta => Quickshell.execDetached(["brightnessctl", "-e4", "-n2", "set", delta > 0 ? "5%+" : "5%-"])
            }

            Module {
                text: keymap.value
                accent: "#e6edf7"
                onClicked: Quickshell.execDetached([Quickshell.shellDir + "/scripts/layout-next.sh"])
            }

            Module {
                text: bar.battery && bar.battery.percentage > 0 ? Math.round(bar.battery.percentage * 100) + "%" : ""
                accent: bar.battery && bar.battery.percentage < 0.15 ? "#fb7185"
                    : bar.battery && bar.battery.percentage < 0.3 ? "#fde68a"
                    : "#86efac"
            }

            Module {
                text: bar.battery2 && bar.battery2.percentage > 0 ? Math.round(bar.battery2.percentage * 100) + "%" : ""
                accent: "#86efac"
            }

            Module {
                readonly property string glyph: NotificationService.dnd ? "\uf1f6" : "\uf0f3"

                text: glyph + (NotificationService.unread > 0 ? " " + NotificationService.unread : "")
                accent: NotificationService.dnd ? "#7d8596" : "#e6edf7"
                onClicked: NotificationService.toggleHistory(bar.screen)
                onRightClicked: NotificationService.toggleDnd()
            }

            Module {
                property bool longDate: false

                text: Qt.formatDateTime(clock.date, longDate ? "yyyy-MM-dd" : "HH:mm")
                accent: "#1793d1"
                onClicked: longDate = !longDate
            }
        }
    }
}
