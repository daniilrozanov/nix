import QtQuick

Text {
    id: root

    property color accent: "#e6edf7"

    signal clicked()
    signal rightClicked()
    signal scrolled(int delta)

    height: parent.height
    color: accent
    font.family: "JetBrainsMono Nerd Font"
    font.pixelSize: 12
    leftPadding: 6
    rightPadding: 6
    verticalAlignment: Text.AlignVCenter
    visible: text !== ""

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y)
    }
}
