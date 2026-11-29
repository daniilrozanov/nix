import QtQuick
import Quickshell.Services.Notifications

Item {
    id: root

    required property var notification

    readonly property int padding: 8
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property bool low: notification.urgency === NotificationUrgency.Low
    property bool holdTimeout: false

    signal activated()
    signal dismissed()
    signal actionRequested(var action)
    signal replyRequested(string text)

    width: NotificationService.popupWidth
    height: content.height + 2 * root.padding

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#B0434343"
        border.width: 2
        border.color: root.critical ? "#bf616a" : "#888888"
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
        spacing: 8

        Image {
            id: icon

            visible: source !== ""
            width: 32
            height: 32
            sourceSize.width: 32
            sourceSize.height: 32
            fillMode: Image.PreserveAspectFit
            source: NotificationService.iconFor(root.notification)
        }

        Column {
            width: content.width - (icon.visible ? icon.width + content.spacing : 0)
            spacing: 4

            Text {
                width: parent.width
                visible: text !== ""
                text: root.notification.appName
                color: "#9ca3af"
                elide: Text.ElideRight
                font.family: root.fontFamily
                font.pixelSize: 12
            }

            FadeClip {
                width: parent.width
                height: summary.implicitHeight
                fadeWidth: 24

                Text {
                    id: summary

                    text: root.notification.summary
                    color: root.critical ? "#fca5a5" : "#e6edf7"
                    font.family: root.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: root.notification.body
                color: root.low ? "#9ca3af" : "#c9d1d9"
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                font.family: root.fontFamily
                font.pixelSize: 12
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            Row {
                spacing: 12
                visible: actions.count > 0

                Repeater {
                    id: actions

                    model: NotificationService.userActions(root.notification)

                    Text {
                        required property var modelData

                        text: modelData.text
                        color: "#93c5fd"
                        font.family: root.fontFamily
                        font.pixelSize: 12

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.actionRequested(modelData)
                        }
                    }
                }
            }

            Rectangle {
                visible: root.notification.hasInlineReply === true
                width: parent.width
                height: 24
                radius: 3
                color: "#2b2f36"
                border.width: 1
                border.color: "#888888"

                TextInput {
                    id: reply

                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#e6edf7"
                    selectByMouse: true
                    font.family: root.fontFamily
                    font.pixelSize: 12
                    onActiveFocusChanged: if (activeFocus) root.holdTimeout = true
                    Keys.onEscapePressed: root.dismissed()
                    onAccepted: {
                        if (text !== "") {
                            root.replyRequested(text);
                            text = "";
                        }
                    }
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    visible: reply.text === ""
                    text: root.notification.inlineReplyPlaceholder || "Ответить"
                    color: "#7d8596"
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }
            }
        }
    }
}
