// widgets/Label.qml

import "../theme"
import QtQuick

Text {
    color: Theme.fg
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    font.bold: false
    textFormat: Text.PlainText // Song titles and device names could contain HTML
}
