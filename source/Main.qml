import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import "components"

ApplicationWindow {
    id: settings
    width: 960; height: 590
    minimumWidth: 320; minimumHeight: 540
    visible: true
    title: "FuFu屏幕调节"
    color: Theme.window
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontBody
    palette.window: Theme.window
    palette.windowText: Theme.text
    palette.base: Theme.control
    palette.alternateBase: Theme.surface
    palette.text: Theme.text
    palette.button: Theme.control
    palette.buttonText: Theme.text
    palette.highlight: Theme.accent
    palette.highlightedText: Theme.accentForeground
    palette.toolTipBase: Theme.surfaceRaised
    palette.toolTipText: Theme.text
    palette.placeholderText: Theme.textMuted
    palette.mid: Theme.controlPressed
    palette.light: Theme.controlHover
    palette.dark: Theme.border


    onClosing: function(close) { close.accepted = false; hide() }
    Connections {
        target: backend
        function onShowSettings() { settings.show(); settings.raise(); settings.requestActivate() }
    }
    ColorDialog {
        id: colorPicker
        property string field: "textColor"
        onAccepted: backend.change(field, selectedColor.toString())
    }

    readonly property bool narrow: width < 764
    property int expanded: -1
    onNarrowChanged: expanded = -1
    Binding { target: Theme; property: "daylight"; value: !!backend.config.daylight }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: settings.narrow ? 43 : 53
            color: Theme.surfaceRaised
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 12
                spacing: 8
                Rectangle {
                    implicitWidth: 29; implicitHeight: 27; radius: 6; color: "#b6efd0"
                    Row {
                        anchors.centerIn: parent; spacing: 3
                        Repeater {
                            model: [7, 13, 10]
                            Rectangle { required property int modelData; width: 3; height: modelData; y: 13 - height; radius: 1; color: "#163a2b" }
                        }
                    }
                }
                Label { text: "FuFu屏幕调节"; color: Theme.text; font.pixelSize: 20; font.bold: true }
                Item { Layout.fillWidth: true }
                SegmentedControl {
                    Layout.preferredWidth: 90
                    options: ["白天", "夜晚"]
                    currentIndex: Theme.daylight ? 0 : 1
                    onActivated: index => backend.change("daylight", index === 0)
                }
                UiButton { text: settings.width < 420 ? "托盘" : "收起到托盘"; variant: "ghost"; onClicked: settings.hide() }
            }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.border }
        }
        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: settings.narrow ? 9 : 14
            columns: settings.narrow ? 1 : 2
            rowSpacing: 8; columnSpacing: 12
            MonitorPage {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 5
                visible: !settings.narrow || settings.expanded !== 1
                compact: settings.narrow
                editing: settings.expanded === 0
                onEditRequested: settings.expanded = editing ? -1 : 0
                controller: backend
                onPickColor: function(field, value) { colorPicker.field = field; colorPicker.selectedColor = value; colorPicker.open() }
            }
            BrightnessPage {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 7
                visible: !settings.narrow || settings.expanded !== 0
                compact: settings.narrow
                editing: settings.expanded === 1
                onEditRequested: settings.expanded = editing ? -1 : 1
                controller: brightnessBackend
            }
        }
    }
    OverlayWindow { controller: backend }
}
