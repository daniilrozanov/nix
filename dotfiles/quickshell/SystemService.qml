pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Networking
import Quickshell.Bluetooth

Singleton {
    id: root

    property string cpuValue: ""
    property var previousCpuSample: null
    readonly property string brightness: {
        const fields = backlight.value.split(",");
        return fields.length >= 4 ? fields[3] : "";
    }
    readonly property var batteries: UPower.devices.values.filter(device => device.isLaptopBattery && device.isPresent)
    readonly property var powerProfiles: [
        { profile: PowerProfile.PowerSaver, label: "saver" },
        { profile: PowerProfile.Balanced, label: "balanced" },
        { profile: PowerProfile.Performance, label: "perf" }
    ]
    readonly property string profileLabel: {
        const current = root.powerProfiles.find(item => item.profile === PowerProfiles.profile);
        return current ? current.label : "";
    }
    readonly property string networkLabel: {
        for (const device of Networking.devices.values) {
            if (device.type === DeviceType.Wifi) {
                for (const network of device.networks.values)
                    if (network.connected)
                        return network.name + " (" + Math.round(network.signalStrength * 100) + "%)";
            } else if (device.connected && device.network) {
                return device.network.name;
            }
        }
        return "Disconnected";
    }
    readonly property string bluetoothLabel: {
        const adapter = Bluetooth.defaultAdapter;
        if (!adapter)
            return "";
        if (!adapter.enabled)
            return Icons.bluetooth + " off";
        const device = Bluetooth.devices.values.find(device => device.connected);
        return Icons.bluetooth + (device ? " " + device.name : "");
    }
    readonly property alias date: clock.date

    function cyclePowerProfile() {
        const index = root.powerProfiles.findIndex(item => item.profile === PowerProfiles.profile);
        PowerProfiles.profile = root.powerProfiles[(index + 1) % root.powerProfiles.length].profile;
    }

    function batteryColor(percentage) {
        if (percentage < Config.batteryCriticalThreshold) return Theme.danger;
        if (percentage < Config.batteryWarningThreshold) return Theme.warning;
        return Theme.success;
    }

    function updateCpu(text) {
        const fields = text.split("\n")[0].trim().split(/\s+/);
        if (fields[0] !== "cpu" || fields.length < 9)
            return;
        const values = fields.slice(1, 9).map(Number);
        if (values.some(value => !Number.isFinite(value)))
            return;
        const idle = values[3];
        const total = values.reduce((sum, value) => sum + value, 0);
        const previous = root.previousCpuSample;
        if (previous && total > previous.total) {
            const usage = 100 * (1 - (idle - previous.idle) / (total - previous.total));
            root.cpuValue = String(Math.round(Math.max(0, Math.min(100, usage))));
        }
        root.previousCpuSample = { total: total, idle: idle };
    }

    function changeBrightness(delta) {
        if (delta === 0)
            return;
        Quickshell.execDetached(Config.brightnessCommand.concat(["set", Config.brightnessStep + (delta > 0 ? "+" : "-")]));
    }

    FileView {
        id: cpuStat
        path: "/proc/stat"
        onLoaded: root.updateCpu(cpuStat.text())
    }

    Timer {
        interval: Config.cpuInterval
        running: true
        repeat: true
        onTriggered: cpuStat.reload()
    }

    CommandOutput {
        id: backlight
        command: ["brightnessctl", "-m"]
    }

    Timer {
        id: backlightRefresh
        interval: Config.backlightDebounce
        onTriggered: backlight.refresh()
    }

    Process {
        id: backlightMonitor
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        running: true
        stdout: SplitParser {
            onRead: backlightRefresh.restart()
        }
    }

    Timer {
        id: monitorRestart
        interval: Config.monitorRestartInterval
        running: !backlightMonitor.running
        repeat: true
        onTriggered: backlightMonitor.running = true
    }

    // Only poll when the udev monitor is unavailable.
    Timer {
        interval: Config.backlightFallbackInterval
        running: !backlightMonitor.running
        repeat: true
        onTriggered: backlight.refresh()
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
