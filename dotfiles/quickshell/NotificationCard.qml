import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets

Item {
    id: root

    required property var notification

    readonly property int padding: Theme.spacing
    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property bool low: notification.urgency === NotificationUrgency.Low
    property bool holdTimeout: false

    signal activated()
    signal dismissed()
    signal actionRequested(var action)
    signal replyRequested(string text)

    width: Theme.popupWidth
    height: content.height + 2 * root.padding

    Panel {
        anchors.fill: parent
        border.color: root.critical ? Theme.criticalBorder : Theme.panelBorder
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? root.dismissed() : root.activated()
    }

    Row {
        id: content

        x: root.padding
        y: root.padding
        width: root.width - 2 * root.padding
        spacing: Theme.spacing

        IconImage {
            id: icon

            visible: String(source) !== ""
            implicitSize: Theme.notificationIconSize
            source: Icons.notificationIcon(root.notification)
        }

        Column {
            width: content.width - (icon.visible ? icon.width + content.spacing : 0)
            spacing: Theme.smallSpacing

            AppText {
                width: parent.width
                visible: text !== ""
                text: root.notification.appName
                color: Theme.mutedText
                elide: Text.ElideRight
            }

            FadeClip {
                width: parent.width
                height: summary.implicitHeight
                fadeWidth: Theme.notificationFadeWidth

                AppText {
                    id: summary

                    text: root.notification.summary
                    color: root.critical ? Theme.criticalText : Theme.text
                    font.bold: true
                }
            }

            AppText {
                width: parent.width
                visible: text !== ""
                text: root.notification.body
                color: root.low ? Theme.mutedText : Theme.secondaryText
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            Row {
                spacing: Theme.actionSpacing
                visible: actions.count > 0

                Repeater {
                    id: actions

                    model: NotificationService.userActions(root.notification)

                    TextButton {
                        required property var modelData

                        text: modelData.text
                        onClicked: root.actionRequested(modelData)
                    }
                }
            }

            Rectangle {
                visible: root.notification.hasInlineReply === true
                width: parent.width
                height: 24
                radius: 3

                HoverHandler {
                    onHoveredChanged: {
                        if (hovered)
                            NotificationService.keyboardWanted = true;
                        else if (!reply.activeFocus)
                            NotificationService.keyboardWanted = false;
                    }
                }
                color: Theme.inputBackground
                border.width: 1
                border.color: Theme.panelBorder

                TextInput {
                    id: reply

                    anchors.fill: parent
                    anchors.leftMargin: Theme.modulePadding
                    anchors.rightMargin: Theme.modulePadding
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    selectByMouse: true
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    onActiveFocusChanged: {
                        if (activeFocus)
                            root.holdTimeout = true;
                        else
                            NotificationService.keyboardWanted = false;
                    }
                    Keys.onEscapePressed: root.dismissed()
                    onAccepted: {
                        if (text !== "") {
                            root.replyRequested(text);
                            text = "";
                        }
                    }
                }

                AppText {
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.modulePadding
                    anchors.verticalCenter: parent.verticalCenter
                    visible: reply.text === ""
                    text: root.notification.inlineReplyPlaceholder || "Ответить"
                    color: Theme.inactiveText
                }
            }
        }
    }
}
