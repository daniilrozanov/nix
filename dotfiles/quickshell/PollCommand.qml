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

    function refresh() {
        proc.running = true;
    }

    Timer {
        interval: root.interval
        running: root.interval > 0
        repeat: true
        onTriggered: root.refresh()
    }
}
