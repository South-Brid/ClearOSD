import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

ApplicationWindow {
    id: settings
    width: 580; height: 550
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
    readonly property bool narrow: width < 550
    Binding { target: Theme; property: "daylight"; value: brightnessBackend.daylight }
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
                Icon { visible: settings.width >= 390; glyph: Theme.iconBrightness; size: 22; color: Theme.accent }
                Label { text: "FuFu屏幕调节"; color: Theme.text; font.pixelSize: settings.narrow ? 16 : 20; font.bold: true }
                Item { Layout.fillWidth: true }
                SegmentedControl {
                    Layout.preferredWidth: 90
                    options: ["白天", "夜晚"]
                    currentIndex: Theme.daylight ? 0 : 1
                    onActivated: index => brightnessBackend.daylight = index === 0
                }
                UiButton {
                    Layout.preferredWidth: settings.width < 420 ? 54 : implicitWidth
                    text: settings.width < 420 ? "托盘" : "收起到托盘"
                    variant: "ghost"
                    onClicked: settings.hide()
                }
            }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.border }
        }
        ScrollView {
            id: scroll
            objectName: "brightnessScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: settings.narrow ? 9 : 14
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            BrightnessPage {
                width: scroll.availableWidth
                height: Math.max(implicitHeight, scroll.availableHeight)
                compact: settings.narrow
                controller: brightnessBackend
            }
        }
    }
}
