import QtQuick

AppText {
    id: root

    property color accent: Theme.text

    signal clicked()
    signal rightClicked()
    signal scrolled(int delta)

    height: Theme.barHeight
    color: accent
    leftPadding: Theme.modulePadding
    rightPadding: Theme.modulePadding
    verticalAlignment: Text.AlignVCenter
    visible: text !== ""

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y)
    }
}
