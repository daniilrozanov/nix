pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
    readonly property int workspaceFontSize: 13
    readonly property int badgeFontSize: 10

    readonly property color barBackground: "#161a22"
    readonly property color text: "#e6edf7"
    readonly property color secondaryText: "#c9d1d9"
    readonly property color mutedText: "#9ca3af"
    readonly property color inactiveText: "#7d8596"
    readonly property color accent: "#93c5fd"
    readonly property color workspaceAccent: "#38bdf8"
    readonly property color workspaceHighlight: "#4538bdf8"
    readonly property color networkAccent: "#67e8f9"
    readonly property color clockAccent: "#1793d1"
    readonly property color warning: "#fde68a"
    readonly property color danger: "#fb7185"
    readonly property color success: "#86efac"
    readonly property color panelBackground: "#B0434343"
    readonly property color panelBorder: "#888888"
    readonly property color criticalBorder: "#bf616a"
    readonly property color criticalText: "#fca5a5"
    readonly property color inputBackground: "#2b2f36"

    readonly property int barHeight: 30
    readonly property int barMargin: 8
    readonly property int moduleSpacing: 6
    readonly property int modulePadding: 6
    readonly property int titleSpacing: 50
    readonly property int mediaTitleMaxWidth: 340
    readonly property int iconSize: 20
    readonly property int iconBadgeOverhang: 5
    readonly property int smallSpacing: 4
    readonly property int spacing: 8
    readonly property int actionSpacing: 12
    readonly property int panelRadius: 10
    readonly property int panelBorderWidth: 2
    readonly property int popupWidth: 300
    readonly property int popupGap: spacing
    readonly property int popupTopOffset: barHeight + popupGap
    readonly property int historyMaxHeight: 600
    readonly property int notificationIconSize: 32
    readonly property int notificationFadeWidth: 24
}
