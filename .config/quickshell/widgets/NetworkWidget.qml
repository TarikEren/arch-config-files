// widgets/NetworkWidget.qml

import "../theme"
import Quickshell.Networking

BarItem {
    readonly property var connected: Networking.devices.values.filter(d => d.connected)
    readonly property bool wired: connected.some(d => d.type === DeviceType.Wired)
    readonly property var wifi: connected.find(d => d.type === DeviceType.Wifi)
    readonly property var wifiNetwork: wifi ? wifi.networks.values.find(n => n.connected) : null

    textColor: connected.length > 0 ? Theme.fg : Theme.critical
    text: {
        if (wired)
            return "\u{f0200}";
        if (wifi)
            return (wifiNetwork ? `(${Math.round(wifiNetwork.signalStrength * 100)}%) ` : "") + "\u{f1eb}";
        return "\u{f05aa}";
    }
}
