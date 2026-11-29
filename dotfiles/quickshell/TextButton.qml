import QtQuick

AppText {
    id: root

    signal clicked()

    color: Theme.accent

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
