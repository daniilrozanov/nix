import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland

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

    readonly property var sink: Pipewire.defaultAudioSink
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
            if (String(players[i].identity).indexOf("Music") >= 0)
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

    PollCommand {
        id: network
        command: [Quickshell.shellDir + "/scripts/net.sh"]
        interval: 10000
    }

    PollCommand {
        id: keymap
        command: [Quickshell.shellDir + "/scripts/keymap.sh"]
        interval: 1000
    }

    PollCommand {
        id: profile
        command: ["powerprofilesctl", "get"]
        interval: 5000
    }

    PollCommand {
        id: cpu
        command: ["sh", "-c", "vmstat 1 2 | tail -1 | awk '{print 100 - $15}'"]
        interval: 3000
    }

    PollCommand {
        id: backlight
        command: ["sh", "-c", "brightnessctl -m | cut -d, -f4"]
        interval: 5000
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }


    Item {
        anchors.fill: parent

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Repeater {
                model: bar.workspaces

                Item {
                    id: workspace

                    required property var modelData

                    width: content.width
                    height: content.height

                    Row {
                        id: content
                        spacing: 4

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            leftPadding: 6
                            text: workspace.modelData.name
                            color: workspace.modelData.active ? "#38bdf8" : "#7d8596"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                        }

                        Repeater {
                            model: workspace.modelData.toplevels.values

                            Image {
                                required property var modelData

                                anchors.verticalCenter: parent.verticalCenter
                                width: 16
                                height: 16
                                sourceSize.width: 16
                                sourceSize.height: 16
                                source: bar.appIcon(modelData.wayland?.appId || String(modelData.lastIpcObject?.class ?? ""), bar.appsVersion)
                                visible: source !== ""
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

        Module {
            anchors.centerIn: parent
            text: Hyprland.activeToplevel ? Hyprland.activeToplevel.title : ""
            accent: "#c9d1d9"
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Module {
                text: bar.mpd && bar.mpd.trackTitle ? bar.mpd.trackArtist + " - " + bar.mpd.trackTitle : "stopped"
                accent: "#c9d1d9"
            }

            Row {
                spacing: 8
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    model: SystemTray.items.values

                    Image {
                        required property var modelData

                        source: bar.trayIcon(modelData.icon)
                        width: 16
                        height: 16
                        sourceSize.width: 16
                        sourceSize.height: 16
                        visible: source !== ""

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: mouse => mouse.button === Qt.LeftButton
                                ? parent.modelData.activate()
                                : parent.modelData.secondaryActivate()
                        }
                    }
                }
            }

            Module {
                text: bar.sink && bar.sink.audio
                    ? Math.round(bar.sink.audio.volume * 100) + "%" + (bar.sink.audio.muted ? " muted" : "")
                    : ""
                accent: "#93c5fd"
                onClicked: Quickshell.execDetached(["pavucontrol"])
                onScrolled: delta => {
                    if (bar.sink && bar.sink.audio)
                        bar.sink.audio.volume = Math.max(0, Math.min(1, bar.sink.audio.volume + (delta > 0 ? 0.05 : -0.05)));
                }
            }

            Module {
                text: network.value
                accent: "#67e8f9"
            }

            Module {
                text: ({ "power-saver": "saver", "balanced": "balanced", "performance": "perf" })[profile.value] || profile.value
                accent: "#93c5fd"
                onClicked: Quickshell.execDetached([Quickshell.shellDir + "/scripts/power-next.sh"])
            }

            Module {
                text: cpu.value ? cpu.value + "%" : ""
                accent: "#93c5fd"
            }

            Module {
                text: backlight.value
                accent: "#fde68a"
            }

            Module {
                text: keymap.value
                accent: "#e6edf7"
                onClicked: Quickshell.execDetached(["hyprctl", "switchxkblayout", "at-translated-set-2-keyboard", "next"])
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
                property bool longDate: false

                text: Qt.formatDateTime(clock.date, longDate ? "yyyy-MM-dd" : "HH:mm")
                accent: "#1793d1"
                onClicked: longDate = !longDate
            }
        }
    }
}
