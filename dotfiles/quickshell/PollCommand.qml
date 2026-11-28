import QtQuick
import Quickshell.Io

Item {
    id: root

    property var command: []
    property int interval: 5000
    property string value: ""

    Process {
        id: proc

        command: root.command
        running: true

        stdout: StdioCollector {
            onStreamFinished: root.value = this.text.trim()
        }
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        onTriggered: proc.running = true
    }
}
