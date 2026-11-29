import QtQuick
import Quickshell.Wayland

NotificationWindow {
    id: popups

    readonly property int hiddenCount: Math.max(0, NotificationService.popupCount - Config.popupLimit)

    implicitHeight: stack.implicitHeight
    visible: NotificationService.popupCount > 0 && !NotificationService.historyOpen

    WlrLayershell.namespace: Config.notificationNamespace + "s"
    WlrLayershell.keyboardFocus: NotificationService.keyboardWanted ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    Column {
        id: stack

        width: parent.width
        spacing: Theme.popupGap

        Repeater {
            model: NotificationService.server.trackedNotifications

            NotificationCard {
                id: card

                required property var modelData
                required property int index

                notification: modelData
                visible: index < Config.popupLimit

                onActivated: NotificationService.activate(card.notification)
                onDismissed: card.notification.dismiss()
                onActionRequested: action => NotificationService.invokeAction(card.notification, action)
                onReplyRequested: text => NotificationService.reply(card.notification, text)

                Timer {
                    interval: NotificationService.timeoutFor(card.notification)
                    running: card.visible && interval > 0 && !card.holdTimeout
                    onTriggered: card.notification.expire()
                }
            }
        }

        AppText {
            visible: popups.hiddenCount > 0
            width: parent.width
            horizontalAlignment: Text.AlignRight
            text: "ещё " + popups.hiddenCount
            color: Theme.mutedText
        }
    }
}
