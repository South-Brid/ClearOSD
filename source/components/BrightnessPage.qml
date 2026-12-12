import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "."

Rectangle {
    id: page
    required property var controller
    required property bool compact
    property bool creating: false
    property bool confirmDelete: false
    readonly property bool hasDisplays: controller.monitors.length > 0
    implicitHeight: body.implicitHeight + 2 * body.anchors.margins
    radius: 10; color: Theme.surface; border.color: Theme.border

    Connections {
        target: page.controller
        function onSelectedProfileChanged() {
            page.confirmDelete = false
        }
        function onSelectedHotkeyChanged() {
            hotkey.text = page.controller.selectedHotkey
        }
    }

    Timer {
        id: confirmTimeout
        interval: 3000
        onTriggered: page.confirmDelete = false
    }

    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: page.compact ? 10 : 15
        spacing: 10

        // Header: Title + Monitor ComboBox + Startup Switch
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Label { text: "亮度调节"; color: Theme.text; font.pixelSize: 20; font.bold: true }
            UiComboBox {
                visible: !page.compact
                Layout.preferredWidth: 168
                enabled: page.hasDisplays
                model: page.controller.monitors.map((m, i) => "显示器 " + (i + 1) + (m.primary ? " · 主屏" : " · 扩展屏"))
                displayText: page.hasDisplays ? currentText : "未检测到显示器"
                currentIndex: page.controller.currentMonitorIndex
                onActivated: index => page.controller.currentMonitorIndex = index
            }
            Item { Layout.fillWidth: true }
            UiSwitch { text: "开机启动"; checked: page.controller.startupEnabled; onToggled: page.controller.startupEnabled = checked }
        }

        RowLayout {
            visible: page.compact
            Layout.fillWidth: true
            Caption { Layout.fillWidth: true; text: "调节屏幕" }
            UiComboBox {
                Layout.preferredWidth: 164; enabled: page.hasDisplays
                model: page.controller.monitors.map((m, i) => "显示器 " + (i + 1) + (m.primary ? " · 主屏" : " · 扩展屏"))
                displayText: page.hasDisplays ? currentText : "未检测到显示器"
                currentIndex: page.controller.currentMonitorIndex
                onActivated: index => page.controller.currentMonitorIndex = index
            }
        }

        ColumnLayout {
            enabled: page.hasDisplays
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: profileBox.implicitHeight + 20
                radius: 10
                color: Theme.surfaceRaised
                border.color: Theme.border

                ColumnLayout {
                    id: profileBox
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Caption {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: page.compact ? "预设方案" : "预设方案（点击切换，修改后点右侧保存）"
                        }
                        Rectangle {
                            visible: page.controller.modified
                            implicitWidth: dirtyLabel.implicitWidth + 14
                            implicitHeight: 20
                            radius: 10
                            color: "#26f59e0b"
                            Label {
                                id: dirtyLabel
                                anchors.centerIn: parent
                                text: "● 参数已修改未保存"
                                color: Theme.warning
                                font.pixelSize: Theme.fontTiny
                                font.weight: Font.Medium
                            }
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: page.controller.profiles
                            ProfileChip {
                                required property string modelData
                                text: modelData
                                hotkey: (page.controller.profileHotkeys && page.controller.profileHotkeys[modelData])
                                        ? page.controller.profileHotkeys[modelData] : ""
                                selected: page.controller.selectedProfile === modelData
                                onClicked: page.controller.selectProfile(modelData)
                            }
                        }

                        AbstractButton {
                            id: addProfileBtn
                            text: page.creating ? "取消" : "+ 新建方案"
                            implicitHeight: 30
                            implicitWidth: addLabel.implicitWidth + 20
                            hoverEnabled: true
                            onClicked: {
                                page.creating = !page.creating
                                if (page.creating) {
                                    newProfileName.text = ""
                                    newProfileName.forceActiveFocus()
                                }
                            }
                            contentItem: Label {
                                id: addLabel
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: addProfileBtn.text
                                color: addProfileBtn.hovered ? Theme.text : Theme.textMuted
                                font.pixelSize: Theme.fontCaption
                            }
                            background: Rectangle {
                                radius: 8
                                color: "transparent"
                                border.width: 1
                                border.color: addProfileBtn.hovered ? Theme.accent : Theme.borderStrong
                            }
                        }
                    }

                    RowLayout {
                        visible: page.creating
                        Layout.fillWidth: true
                        spacing: 6
                        UiTextField {
                            id: newProfileName
                            Layout.fillWidth: true
                            placeholderText: "输入新方案名称"
                            onAccepted: {
                                if (text.trim().length > 0 && page.controller.saveProfile(text, ""))
                                    page.creating = false
                            }
                        }
                        UiButton {
                            text: "创建"
                            variant: "primary"
                            enabled: newProfileName.text.trim().length > 0
                            onClicked: {
                                if (page.controller.saveProfile(newProfileName.text, ""))
                                    page.creating = false
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: page.compact ? 4 : 6

                        Caption { visible: !page.compact; text: "快捷键" }
                        HotkeyField {
                            id: hotkey
                            Layout.preferredWidth: page.compact ? 100 : 152
                            Layout.fillWidth: page.compact
                            text: page.controller.selectedHotkey
                        }
                        UiButton {
                            Layout.preferredWidth: page.compact ? 40 : implicitWidth
                            text: "解绑"
                            variant: "ghost"
                            enabled: page.controller.selectedHotkey.length > 0
                            onClicked: page.controller.unbindHotkey(page.controller.selectedProfile)
                        }
                        Item { visible: !page.compact; Layout.fillWidth: true }
                        UiButton {
                            Layout.preferredWidth: page.compact ? (page.confirmDelete ? 64 : 44) : implicitWidth
                            text: page.confirmDelete ? "确认删除" : "删除"
                            variant: "danger"
                            enabled: page.controller.selectedProfile !== "default"
                            onClicked: {
                                if (page.confirmDelete) page.controller.deleteProfile(page.controller.selectedProfile)
                                else { page.confirmDelete = true; confirmTimeout.restart() }
                            }
                        }
                        UiButton {
                            Layout.preferredWidth: page.compact ? 44 : implicitWidth
                            text: page.compact ? "保存" : "保存当前方案"
                            variant: "primary"
                            enabled: page.hasDisplays && page.controller.selectedProfile.length > 0
                            onClicked: page.controller.saveProfile(page.controller.selectedProfile, hotkey.text)
                        }
                    }
                }
            }

            // Live Grayscale Preview
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 16
                    radius: 6
                    clip: true
                    color: "transparent"
                    border.color: Theme.border
                    Row {
                        id: grayscale
                        anchors.fill: parent
                        Repeater {
                            model: 16
                            Rectangle {
                                required property int index
                                width: grayscale.width / 16; height: 16
                                // Windows applies the selected monitor's gamma ramp to these reference levels.
                                color: Qt.rgba(index / 15, index / 15, index / 15, 1)
                            }
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Caption { visible: !page.compact; Layout.fillWidth: true; text: "灰阶实时预览" }
                    Caption {
                        font.family: "Consolas"
                        text: "Gamma " + Number(page.controller.gamma).toFixed(2)
                            + " · 亮度 " + Math.round(page.controller.brightness)
                            + " · 对比度 " + Number(page.controller.contrast).toFixed(2)
                    }
                }
            }

            GammaSlider {
                Layout.fillWidth: true
                label: "Gamma"
                from: 0.2; to: 3.0; stepSize: 0.01; decimals: 2; defaultValue: 1.0
                currentValue: page.controller.gamma
                onChangeRequested: value => page.controller.gamma = value
                onResetRequested: page.controller.resetParameter("gamma")
            }
            GammaSlider {
                Layout.fillWidth: true
                label: "亮度"
                from: -128; to: 128; stepSize: 1; decimals: 0; defaultValue: 0
                currentValue: page.controller.brightness
                onChangeRequested: value => page.controller.brightness = value
                onResetRequested: page.controller.resetParameter("brightness")
            }
            GammaSlider {
                Layout.fillWidth: true
                label: "对比度"
                from: 0.1; to: 3.0; stepSize: 0.01; decimals: 2; defaultValue: 1.0
                currentValue: page.controller.contrast
                onChangeRequested: value => page.controller.contrast = value
                onResetRequested: page.controller.resetParameter("contrast")
            }
        }

        Item { Layout.fillHeight: true }

        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }
        GridLayout {
            Layout.fillWidth: true
            columns: page.compact ? 3 : 4
            columnSpacing: 6
            Caption {
                Layout.columnSpan: page.compact ? 3 : 1
                Layout.fillWidth: true
                text: page.controller.statusText
                wrapMode: Text.Wrap
                maximumLineCount: 1
                elide: Text.ElideRight
            }
            UiButton { Layout.fillWidth: page.compact; text: "恢复当前屏"; enabled: page.hasDisplays; onClicked: page.controller.resetCurrent() }
            UiButton { Layout.fillWidth: page.compact; text: "同步全部屏"; enabled: page.controller.monitors.length > 1; onClicked: page.controller.syncAll() }
            UiButton { Layout.fillWidth: page.compact; text: "恢复全部屏"; enabled: page.hasDisplays; onClicked: page.controller.resetAll() }
        }
    }
}
