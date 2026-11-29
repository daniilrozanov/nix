import QtQuick

Item {
    id: root

    property real fadeWidth: 0
    property bool fadeEnabled: true
    default property alias content: slot.data

    readonly property real contentWidth: slot.childrenRect.width

    clip: true
    layer.enabled: fadeEnabled && contentWidth > width
    layer.effect: ShaderEffect {
        property real fadeStart: root.width > 0 ? 1 - root.fadeWidth / root.width : 1
        property real fadeEnd: 1
        fragmentShader: Qt.resolvedUrl("shaders/fade.frag.qsb")
    }

    Item {
        id: slot

        anchors.fill: parent
    }
}
