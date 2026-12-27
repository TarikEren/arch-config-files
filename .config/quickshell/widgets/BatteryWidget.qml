// widgets/BatteryWidget.qml
// Hidden on machines without a battery

import "../theme"
import Quickshell.Services.UPower

BarItem {
    readonly property var device: UPower.displayDevice
    readonly property real level: device ? device.percentage : 0 // 0 to 1
    readonly property var icons: ["\u{f244}", "\u{f243}", "\u{f242}", "\u{f241}", "\u{f240}"]

    visible: !!device && device.ready && device.isLaptopBattery
    color: Theme.battery
    textColor: UPower.onBattery && level <= 0.15 ? Theme.critical : Theme.fg
    text: Math.round(level * 100) + "% " + icons[Math.min(4, Math.floor(level * 5))]
}
