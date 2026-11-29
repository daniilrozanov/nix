import QtQuick
import Quickshell.Wayland

NotificationWindow {
    id: history

    screen: NotificationService.historyScreen ?? HyprService.focusedScreen
    visible: NotificationService.historyOpen

    implicitHeight: panel.implicitHeight

    WlrLayershell.namespace: Config.notificationNamespace + "-history"

    Column {
        id: panel

        width: parent.width
        spacing: Theme.popupGap

        Panel {
            width: parent.width
            height: 28

            AppText {
                anchors.left: parent.left
                anchors.leftMargin: Theme.spacing
                anchors.verticalCenter: parent.verticalCenter
                text: "Уведомления"
                font.bold: true
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: Theme.spacing
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.actionSpacing

                TextButton {
                    text: Icons.clear + " очистить"
                    onClicked: NotificationService.clearHistory()
                }

                TextButton {
                    text: Icons.close
                    onClicked: NotificationService.historyOpen = false
                }
            }
        }

        AppText {
            visible: NotificationService.history.length === 0
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Нет уведомлений"
            color: Theme.mutedText
        }

        ListView {
            width: parent.width
            height: Math.min(contentHeight, Theme.historyMaxHeight)
            clip: true
            spacing: Theme.popupGap
            model: NotificationService.history

            delegate: NotificationCard {
                required property var modelData

                notification: modelData
                onDismissed: NotificationService.removeHistory(modelData.key)
            }
        }
    }
}
