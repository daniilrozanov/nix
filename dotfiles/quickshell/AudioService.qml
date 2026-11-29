pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property string label: {
        if (!root.audio)
            return "";
        if (root.audio.muted)
            return Icons.muted;
        const percent = Math.round(root.audio.volume * 100);
        return Icons.volumeIcon(percent) + " " + percent + "%";
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    function toggleMute() {
        if (root.audio)
            root.audio.muted = !root.audio.muted;
    }

    function changeVolume(delta) {
        if (delta !== 0)
            Quickshell.execDetached(Config.volumeCommand.concat([delta > 0 ? "up" : "down"]));
    }
}
