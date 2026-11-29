import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: popups

    readonly property int hiddenCount: Math.max(0, NotificationService.popupCount - NotificationService.popupLimit)

    screen: {
        const name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        for (let i = 0; i < Quickshell.screens.length; i++)
            if (Quickshell.screens[i].name === name)
                return Quickshell.screens[i];
        return Quickshell.screens[0];
    }

    anchors {
        top: true
        right: true
    }
    margins {
        top: NotificationService.popupTopOffset
        right: NotificationService.popupGap
    }
    implicitWidth: NotificationService.popupWidth
    implicitHeight: stack.implicitHeight
    color: "transparent"
    exclusiveZone: 0
    visible: NotificationService.popupCount > 0 && !NotificationService.historyOpen

    WlrLayershell.namespace: "quickshell:notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Column {
        id: stack

        width: parent.width
        spacing: NotificationService.popupGap

        Repeater {
            model: NotificationService.server.trackedNotifications

            NotificationCard {
                id: card

                required property var modelData
                required property int index

                notification: modelData
                visible: index < NotificationService.popupLimit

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

        Text {
            visible: popups.hiddenCount > 0
            width: parent.width
            horizontalAlignment: Text.AlignRight
            text: "ещё " + popups.hiddenCount
            color: "#9ca3af"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
        }
    }
}
