import QtQuick

// One entry of a sheet's legend: a small key cap, then what the key does now.
Row {
    id: root

    required property var theme
    required property string key
    required property string label
    property bool dangerous: false

    spacing: Math.round(theme.fontSize / 2) // 6

    PressKey {
        theme: root.theme
        compact: true
        text: root.key
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: root.dangerous ? root.theme.danger : root.theme.textMuted
        font.family: root.theme.fontFamily
        font.pixelSize: root.theme.captionSize
        font.bold: root.dangerous
    }
}
