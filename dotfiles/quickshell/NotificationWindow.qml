import Quickshell
import Quickshell.Wayland

PanelWindow {
    screen: HyprService.focusedScreen
    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.popupTopOffset
        right: Theme.popupGap
    }
    implicitWidth: Theme.popupWidth
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
}
