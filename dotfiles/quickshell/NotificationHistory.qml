import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: history

    screen: NotificationService.historyScreen ?? Quickshell.screens[0]
    visible: NotificationService.historyOpen

    anchors {
        top: true
        right: true
    }
    margins {
        top: NotificationService.popupTopOffset
        right: NotificationService.popupGap
    }
    implicitWidth: NotificationService.popupWidth
    implicitHeight: panel.implicitHeight
    color: "transparent"
    exclusiveZone: 0

    WlrLayershell.namespace: "quickshell:notification-history"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: panel

        width: parent.width
        spacing: NotificationService.popupGap

        Rectangle {
            width: parent.width
            height: 28
            radius: 10
            color: "#B0434343"
            border.width: 2
            border.color: "#888888"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: "Уведомления"
                color: "#e6edf7"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                font.bold: true
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                Text {
                    text: "\uf1f8 очистить"
                    color: "#93c5fd"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12

                    MouseArea {
                        anchors.fill: parent
                        onClicked: NotificationService.clearHistory()
                    }
                }

                Text {
                    text: "\uf00d"
                    color: "#93c5fd"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12

                    MouseArea {
                        anchors.fill: parent
                        onClicked: NotificationService.historyOpen = false
                    }
                }
            }
        }

        Text {
            visible: NotificationService.history.length === 0
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Нет уведомлений"
            color: "#9ca3af"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
        }

        ListView {
            width: parent.width
            height: Math.min(contentHeight, NotificationService.historyMaxHeight)
            clip: true
            spacing: NotificationService.popupGap
            model: NotificationService.history

            delegate: NotificationCard {
                required property var modelData

                notification: modelData
                onDismissed: NotificationService.removeHistory(modelData.key)
            }
        }
    }
}
