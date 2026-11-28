import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "."

Rectangle {
    id: page
    required property var controller
    required property bool compact
    required property bool editing
    signal editRequested()
    property bool managing: false
    property bool confirmDelete: false
    readonly property bool hasDisplays: controller.monitors.length > 0
    readonly property bool showControls: !compact || editing
    radius: 10; color: Theme.surface; border.color: Theme.border
    Connections {
        target: page.controller
        function onSelectedProfileChanged() {
            profileName.text = page.controller.selectedProfile
            page.confirmDelete = false
        }
        function onSelectedHotkeyChanged() { hotkey.text = page.controller.selectedHotkey }
    }
    Timer {
        id: confirmTimeout
        interval: 3000
        onTriggered: page.confirmDelete = false
    }


    ColumnLayout {
        anchors.fill: parent; anchors.margins: page.compact ? 10 : 15; spacing: 7
        RowLayout {
            Layout.fillWidth: true
            Label { Layout.fillWidth: true; text: "亮度调节"; color: Theme.text; font.pixelSize: 21; font.bold: true }
            UiSwitch { text: "开机启动"; checked: page.controller.startupEnabled; onToggled: page.controller.startupEnabled = checked }
        }
        RowLayout {
            Layout.fillWidth: true
            Caption { Layout.fillWidth: true; text: "调节屏幕" }
            UiComboBox {
                Layout.preferredWidth: 164; enabled: page.hasDisplays
                model: page.controller.monitors.map((m,i) => "显示器 " + (i+1) + (m.primary ? " · 主屏" : " · 扩展屏"))
                displayText: page.hasDisplays ? currentText : "未检测到显示器"
                currentIndex: page.controller.currentMonitorIndex
                onActivated: index => page.controller.currentMonitorIndex = index
            }
        }
        Row {
            id: grayscale
            Layout.fillWidth: true; Layout.preferredHeight: 16
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    width: grayscale.width / 16; height: 16
                    // Windows applies the selected monitor's gamma ramp to these reference levels.
                    color: Qt.rgba(index/15, index/15, index/15, 1)
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Caption { Layout.fillWidth: true; text: "灰阶预览" }
            Caption { Layout.maximumWidth: page.width / 2; elide: Text.ElideRight; text: "方案 · " + page.controller.selectedProfile }
        }
        UiButton { visible: page.compact; Layout.fillWidth: true; text: page.editing ? "← 返回双模块总览" : "显示参数、方案与快捷键"; onClicked: page.editRequested() }
        ColumnLayout {
            visible: page.showControls && !page.managing; enabled: page.hasDisplays
            Layout.fillWidth: true; spacing: 9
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


            Flow {
                Layout.fillWidth: true; Layout.preferredHeight: childrenRect.height; spacing: 4
                UiButton { text: "恢复当前屏"; onClicked: page.controller.resetCurrent() }
                UiButton { text: "同步到全部屏"; enabled: page.controller.monitors.length > 1; onClicked: page.controller.syncAll() }
                UiButton { text: "恢复全部屏"; onClicked: page.controller.resetAll() }
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }
            RowLayout {
                Layout.fillWidth: true
                Label { Layout.fillWidth: true; text: "应用方案"; color: Theme.text }
                UiComboBox {
                    Layout.preferredWidth: 140; model: page.controller.profiles
                    currentIndex: page.controller.profiles.indexOf(page.controller.selectedProfile)
                    onActivated: index => page.controller.selectProfile(model[index])
                }
            }
            Caption { Layout.fillWidth: true; wrapMode: Text.Wrap; text: "临时参数退出时恢复，保存方案后可再次应用。" }
        }
        ColumnLayout {
            visible: page.showControls && page.managing; Layout.fillWidth: true
            Label { text: "方案与快捷键"; color: Theme.text; font.bold: true }
            UiComboBox {
                Layout.fillWidth: true; model: page.controller.profiles
                currentIndex: page.controller.profiles.indexOf(page.controller.selectedProfile)
                onActivated: index => page.controller.selectProfile(model[index])
            }
            Caption { text: "方案名称" }
            UiTextField { id: profileName; Layout.fillWidth: true; text: page.controller.selectedProfile }
            Caption { text: "快捷键（可选）" }
            HotkeyField { id: hotkey; Layout.fillWidth: true; text: page.controller.selectedHotkey }
            Flow {
                Layout.fillWidth: true; Layout.preferredHeight: childrenRect.height; spacing: 4
                UiButton { text: "保存当前参数"; variant: "primary"; enabled: page.hasDisplays && profileName.text.trim().length > 0; onClicked: page.controller.saveProfile(profileName.text, hotkey.text) }
                UiButton { text: "解绑快捷键"; enabled: page.controller.selectedHotkey.length > 0; onClicked: page.controller.unbindHotkey(page.controller.selectedProfile) }
                UiButton {
                    text: page.confirmDelete ? "确认删除" : "删除方案"; variant: "danger"; enabled: page.controller.selectedProfile !== "default"
                    onClicked: {
                        if (page.confirmDelete) page.controller.deleteProfile(page.controller.selectedProfile)
                        else { page.confirmDelete = true; confirmTimeout.restart() }
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
        Caption { visible: page.showControls; Layout.fillWidth: true; text: page.controller.statusText; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight }
        Rectangle { visible: page.showControls; Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }
        UiButton { visible: page.showControls; variant: "ghost"; text: page.managing ? "← 返回显示参数" : "方案与快捷键 ↗"; onClicked: page.managing = !page.managing }
    }
}
