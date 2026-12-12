import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: implicitHeight
    color: Theme.barBackground

    readonly property var hyprMonitor: Hyprland.monitorFor(bar.screen)
    readonly property var workspaces: Hyprland.workspaces.values.filter(ws => bar.hyprMonitor && ws.monitor === bar.hyprMonitor)

    Item {
        id: barContent

        anchors.fill: parent

        Row {
            id: workspaceRow

            anchors.left: parent.left
            anchors.leftMargin: Theme.barMargin
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.moduleSpacing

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
                            GradientStop { position: 1.0; color: Theme.workspaceHighlight }
                        }
                    }

                    Row {
                        id: content
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Theme.smallSpacing

                        AppText {
                            anchors.verticalCenter: parent.verticalCenter
                            leftPadding: Theme.modulePadding
                            text: workspace.modelData.name
                            color: workspace.modelData.focused ? Theme.workspaceAccent : Theme.inactiveText
                            font.pixelSize: Theme.workspaceFontSize
                        }

                        Repeater {
                            model: HyprService.toplevelGroups(workspace.modelData)

                            Item {
                                id: group

                                required property var modelData

                                readonly property string icon: Icons.appIcon(modelData.appId)
                                readonly property int overhang: modelData.count > 1 ? Theme.iconBadgeOverhang : 0

                                anchors.verticalCenter: parent.verticalCenter
                                width: Theme.iconSize + overhang
                                height: Theme.iconSize
                                visible: icon !== ""

                                IconImage {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: Theme.iconSize
                                    source: group.icon
                                }

                                AppText {
                                    id: badge

                                    visible: group.modelData.count > 1
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    text: group.modelData.count
                                    style: Text.Outline
                                    styleColor: Theme.workspaceAccent
                                    font.pixelSize: Theme.badgeFontSize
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
            anchors.leftMargin: Theme.titleSpacing
            anchors.right: rightRow.left
            anchors.rightMargin: Theme.titleSpacing * 0.5
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            fadeWidth: Theme.titleSpacing * 1.5

            Module {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: 0
                rightPadding: 0
                text: HyprService.titleForMonitor(bar.hyprMonitor)
                accent: Theme.secondaryText
            }
        }

        Row {
            id: rightRow

            anchors.right: parent.right
            anchors.rightMargin: Theme.barMargin
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            spacing: Theme.moduleSpacing

            Row {
                height: parent.height
                spacing: Theme.moduleSpacing

                Item {
                    width: Theme.iconSize
                    height: parent.height
                    visible: MediaService.player !== null

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: Theme.iconSize
                        source: Icons.mediaIcon(MediaService.player)
                    }

                    MouseArea {
                        anchors.fill: parent
                        onWheel: wheel => MediaService.cyclePlayer(wheel.angleDelta.y)
                    }
                }

                Module {
                    text: MediaService.player ? Icons.previous : ""
                    accent: Theme.secondaryText
                    onClicked: MediaService.previous()
                    onScrolled: delta => MediaService.cyclePlayer(delta)
                }

                Module {
                    text: MediaService.player ? (MediaService.player.isPlaying ? Icons.pause : Icons.play) : ""
                    accent: Theme.secondaryText
                    onClicked: MediaService.togglePlaying()
                    onScrolled: delta => MediaService.cyclePlayer(delta)
                }

                Module {
                    text: MediaService.player ? Icons.next : ""
                    accent: Theme.secondaryText
                    onClicked: MediaService.next()
                    onScrolled: delta => MediaService.cyclePlayer(delta)
                }

                FadeClip {
                    width: Math.min(contentWidth, Theme.mediaTitleMaxWidth)
                    height: parent.height
                    visible: MediaService.title !== ""
                    fadeWidth: Theme.titleSpacing * 1.5

                    Module {
                        text: MediaService.title
                        accent: Theme.secondaryText
                        onClicked: MediaService.togglePlaying()
                        onScrolled: delta => MediaService.cyclePlayer(delta)
                    }
                }
            }

            Tray {
                height: parent.height
            }

            Module {
                text: AudioService.label
                accent: Theme.accent
                onClicked: Quickshell.execDetached(Config.audioMixerCommand)
                onRightClicked: AudioService.toggleMute()
                onScrolled: delta => AudioService.changeVolume(delta)
            }

            Module {
                text: SystemService.bluetoothLabel
                accent: Theme.accent
                onClicked: Quickshell.execDetached(Config.bluetoothCommand)
            }

            Module {
                text: SystemService.networkLabel
                accent: Theme.networkAccent
                onClicked: Quickshell.execDetached(Config.networkCommand)
            }

            Module {
                text: SystemService.profileLabel
                accent: Theme.accent
                onClicked: SystemService.cyclePowerProfile()
            }

            Module {
                text: SystemService.cpuValue ? SystemService.cpuValue + "%" : ""
                accent: Theme.accent
            }

            Module {
                text: SystemService.brightness
                accent: Theme.warning
                onScrolled: delta => SystemService.changeBrightness(delta)
            }

            Module {
                text: HyprService.layoutLabel
                onClicked: HyprService.nextLayout()
            }

            Repeater {
                model: SystemService.batteries
                Module {
                    required property var modelData
                    text: Math.round(modelData.percentage * 100) + "%"
                    accent: SystemService.batteryColor(modelData.percentage)
                }
            }

            Module {
                readonly property string glyph: NotificationService.dnd ? Icons.bellOff : Icons.bell

                text: glyph + (NotificationService.unread > 0 ? " " + NotificationService.unread : "")
                accent: NotificationService.dnd ? Theme.inactiveText : Theme.text
                onClicked: NotificationService.toggleHistory(bar.screen)
                onRightClicked: NotificationService.toggleDnd()
            }

            Module {
                property bool longDate: false

                text: Qt.formatDateTime(SystemService.date, longDate ? "yyyy-MM-dd" : "HH:mm")
                accent: Theme.clockAccent
                onClicked: longDate = !longDate
            }
        }
    }
}
