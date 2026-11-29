import QtQuick
import Quickshell
import Quickshell.Io

// Run once at creation, then only on refresh(). No implicit polling or external
// writes to value. Coalesce refreshes during a running command without losing one.
Scope {
    id: root

    property var command: []
    readonly property string value: root.result
    readonly property alias running: process.running
    property string result: ""

    function refresh() {
        // Process queues a restart when running is set during an active run.
        process.running = true;
    }

    Component.onCompleted: root.refresh()

    Process {
        id: process
        command: root.command
        stdout: StdioCollector { id: output }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0)
                root.result = output.text.trim();
            else
                console.warn("Command failed:", root.command, "exit code:", exitCode);
        }
    }
}
