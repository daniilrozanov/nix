import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    spacing: Theme.spacing

    Repeater {
        model: SystemTray.items.values

        Item {
            id: trayItem

            required property var modelData

            height: Theme.barHeight
            width: Theme.iconSize

            IconImage {
                id: trayImage
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: Theme.iconSize
                source: Icons.traySource(trayItem.modelData.icon)
                visible: String(source) !== "" && status !== Image.Error
            }

            AppText {
                anchors.centerIn: parent
                visible: !trayImage.visible
                text: Icons.trayFallback
                font.pixelSize: Theme.iconSize
            }

            QsMenuAnchor {
                id: menu
                menu: trayItem.modelData.menu
                anchor.item: trayItem
                anchor.edges: Edges.Bottom | Edges.Left
                anchor.gravity: Edges.Bottom | Edges.Right
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton)
                        trayItem.modelData.secondaryActivate();
                    else if (mouse.button === Qt.RightButton || trayItem.modelData.onlyMenu) {
                        if (trayItem.modelData.hasMenu)
                            menu.open();
                    } else
                        trayItem.modelData.activate();
                }
            }
        }
    }
}
