import QtQuick
import QtQuick.Controls
import "."

AbstractButton {
    id: chip

    property string hotkey
    property bool selected: false

    implicitHeight: 30
    hoverEnabled: true
    leftPadding: 11
    rightPadding: hotkey.length > 0 ? 7 : 11

    contentItem: Row {
        spacing: 6
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: chip.text
            color: chip.selected ? Theme.accentForeground : Theme.text
            font.pixelSize: Theme.fontCaption
            font.weight: chip.selected ? Font.DemiBold : Font.Normal
        }
        Rectangle {
            visible: chip.hotkey.length > 0
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: hotkeyLabel.implicitWidth + 10
            implicitHeight: 18
            radius: 4
            color: chip.selected ? "#29000000" : Theme.control
            Label {
                id: hotkeyLabel
                anchors.centerIn: parent
                text: Theme.formatHotkey(chip.hotkey)
                color: chip.selected ? Theme.accentForeground : Theme.textMuted
                font.pixelSize: Theme.fontTiny
                font.family: "Consolas"
            }
        }
    }

    background: Rectangle {
        radius: 8
        color: chip.selected ? Theme.accent : chip.down ? Theme.controlPressed
             : chip.hovered ? Theme.controlHover : Theme.window
        border.width: chip.selected ? 0 : 1
        border.color: chip.hovered || chip.visualFocus ? Theme.accent : Theme.border
        Behavior on color { ColorAnimation { duration: 110 } }
    }
}
