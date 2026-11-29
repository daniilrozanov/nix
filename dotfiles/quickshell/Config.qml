pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property var terminalCommand: ["kitty"]
    readonly property var networkCommand: terminalCommand.concat(["-e", "nmtui"])
    readonly property var audioMixerCommand: ["pavucontrol"]
    readonly property var bluetoothCommand: ["blueman-manager"]
    // Shared with the independent Hyprland multimedia-key bindings.
    readonly property var volumeCommand: ["sh", Quickshell.env("HOME") + "/.config/hypr/volume.sh"]
    // -e4: perceptual (fourth-power) steps; -n2: at least 2 raw units.
    // Keep these in sync with hyprland.lua; hypridle also needs brightnessctl.
    readonly property var brightnessCommand: ["brightnessctl", "-e4", "-n2"]
    readonly property string brightnessStep: "5%"
    readonly property int cpuInterval: 3000
    readonly property int hyprlandDebounce: 30
    readonly property int backlightDebounce: 50
    readonly property int monitorRestartInterval: 2000
    readonly property int backlightFallbackInterval: 2000
    // freedesktop icon name (or absolute path) used when the player has no icon.
    readonly property string mediaFallbackIcon: "audio-x-generic"

    readonly property var layoutLabels: [
        { name: "Russian", label: "RU" },
        { name: "English", label: "EN" }
    ]
    readonly property real batteryCriticalThreshold: 0.15
    readonly property real batteryWarningThreshold: 0.3

    readonly property int popupLimit: 4
    readonly property int historyLimit: 10
    readonly property int defaultNotificationTimeout: 5000
    readonly property int criticalNotificationTimeout: 15000
    readonly property int replyNotificationTimeout: 10000
    // Prefix shared with the notification blur rule in hyprland.lua.
    readonly property string notificationNamespace: "quickshell:notification"
}
