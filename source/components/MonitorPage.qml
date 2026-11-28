import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "."

Rectangle {
    id: panel
    required property var controller
    required property bool compact
    required property bool editing
    signal editRequested()
    signal pickColor(string field, color value)
    property string page: "main"
    property string lastFixed: "topRight"
    readonly property var cfg: controller.config
    readonly property bool showControls: !compact || editing
    readonly property var groups: [
        { title: "帧率", keys: ["fps", "trueFps"], labels: ["RTSS 帧率", "真实帧率"] },
        { title: "占用率", keys: ["gpu", "cpu", "ram", "vram"], labels: ["GPU 使用率", "CPU 使用率", "内存使用率", "显存占用"] },
        { title: "温度", keys: ["gpuTemp", "cpuTemp"], labels: ["GPU 温度", "CPU 温度"] },
        { title: "功耗", keys: ["gpuPower", "cpuPower", "ramPower"], labels: ["GPU 功耗", "CPU 功耗", "内存功耗"] }
    ]
    onCfgChanged: if (cfg && cfg.anchor !== "custom") lastFixed = cfg.anchor
    radius: 10; color: Theme.surface; border.color: Theme.border

    component Swatch: AbstractButton {
        id: sw
        required property color sample
        implicitWidth: contentItem.implicitWidth; implicitHeight: 26
        contentItem: Row {
            spacing: 5
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 24; height: 16; color: sw.sample; border.color: sw.visualFocus ? Theme.accent : Theme.borderStrong }
            Label { anchors.verticalCenter: parent.verticalCenter; text: sw.text; color: Theme.text }
        }
    }

    ColumnLayout {
        anchors.fill: parent; anchors.margins: panel.compact ? 10 : 15; spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Label { Layout.fillWidth: true; text: "硬件监控"; color: Theme.text; font.pixelSize: 21; font.bold: true }
            UiSwitch { text: "桌面浮层"; checked: panel.controller.desktopVisible; onToggled: panel.controller.toggleHidden() }
        }
        Rectangle {
            id: preview
            Layout.fillWidth: true; Layout.preferredHeight: panel.compact ? 44 : 66
            color: Theme.daylight ? "#e1ece5" : "#101a17"; border.color: Theme.accentBorder; radius: 6
            Canvas {
                anchors.fill: parent
                property color dots: Theme.daylight ? "#b6cabc" : "#345145"
                onDotsChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.clearRect(0, 0, width, height)
                    c.fillStyle = dots
                    for (let y = 5; y < height; y += 9)
                        for (let x = 5; x < width; x += 9) c.fillRect(x, y, 1, 1)
                }
            }
            Flickable {
                anchors.fill: parent; anchors.margins: 4; clip: true
                contentWidth: Math.max(width, strip.width); contentHeight: height
                boundsBehavior: Flickable.StopAtBounds
                MetricStrip {
                    id: strip
                    presentation: panel.controller.overlayStyle
                    pixelRatio: Screen.devicePixelRatio
                    x: Math.max(0, (parent.width - width) / 2)
                    y: (preview.height - height) / 2 - 4
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Caption { Layout.fillWidth: true; elide: Text.ElideRight; text: panel.controller.screenNames[panel.cfg.screen] || "主显示器" }
            Caption { text: !panel.controller.desktopVisible ? "桌面已隐藏 · 预览继续" : panel.cfg.locked ? "已锁定 · 鼠标穿透" : "实时预览 · 可拖动" }
        }
        UiButton { visible: panel.compact; Layout.fillWidth: true; text: panel.editing ? "← 返回双模块总览" : "指标、配色与位置"; onClicked: panel.editRequested() }
        ColumnLayout {
            visible: panel.showControls && panel.page === "main"
            Layout.fillWidth: true; spacing: 6
            Label { text: "显示指标"; font.bold: true; color: Theme.text }
            Repeater {
                model: panel.groups
                delegate: RowLayout {
                    id: group
                    required property var modelData
                    Layout.fillWidth: true; spacing: 4
                    Caption { Layout.preferredWidth: 37; text: group.modelData.title }
                    Flow {
                        id: choices
                        Layout.fillWidth: true; Layout.preferredHeight: childrenRect.height; spacing: 4
                        Repeater {
                            model: group.modelData.keys
                            delegate: AbstractButton {
                                id: chip
                                required property int index
                                required property string modelData
                                readonly property bool active: panel.cfg.metrics.indexOf(modelData) >= 0
                                text: group.modelData.labels[index]
                                implicitHeight: 24; implicitWidth: contentItem.implicitWidth + 10
                                onClicked: panel.controller.toggleMetric(modelData, !active)
                                contentItem: Label { text: chip.text; color: chip.active ? Theme.accent : Theme.textSecondary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                                background: Rectangle { radius: 4; color: chip.active ? Theme.accentSoft : Theme.control; border.color: chip.visualFocus ? Theme.accent : chip.active ? Theme.accentBorder : Theme.border }
                            }
                        }
                    }
                }
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }
            Label { text: "浮层外观"; color: Theme.text; font.bold: true }
            RowLayout {
                Layout.fillWidth: true; spacing: 6
                Swatch { text: "文字色"; sample: panel.cfg.textColor; onClicked: panel.pickColor("textColor", sample) }
                Swatch { text: "背景色"; sample: panel.cfg.backgroundColor; onClicked: panel.pickColor("backgroundColor", sample) }
                Caption { text: "字号" }
                UiStepper { Layout.preferredWidth: 88; from: 10; to: 40; value: panel.cfg.fontSize; onValueModified: panel.controller.change("fontSize", value) }
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "背景不透明度"; color: Theme.text }
                UiSlider { Layout.fillWidth: true; value: panel.cfg.backgroundOpacity; onMoved: panel.controller.change("backgroundOpacity", value) }
                Caption { text: Math.round(panel.cfg.backgroundOpacity * 100) + "%" }
            }
        }
        ColumnLayout {
            visible: panel.showControls && panel.page === "position"; Layout.fillWidth: true
            UiComboBox { Layout.fillWidth: true; model: panel.controller.screenNames; currentIndex: panel.cfg.screen; onActivated: index => panel.controller.change("screen", index) }
            SegmentedControl { Layout.fillWidth: true; options: ["九宫格定位", "自由拖动"]; currentIndex: panel.cfg.anchor === "custom" ? 1 : 0; onActivated: index => panel.controller.change("anchor", index === 0 ? panel.lastFixed : "custom") }
            GridLayout {
                columns: 3; Layout.fillWidth: true
                Repeater {
                    model: ["topLeft", "topCenter", "topRight", "centerLeft", "center", "centerRight", "bottomLeft", "bottomCenter", "bottomRight"]
                    UiButton {
                        required property int index
                        required property string modelData
                        Layout.fillWidth: true; text: ["左上","上中","右上","左中","居中","右中","左下","下中","右下"][index]
                        variant: panel.cfg.anchor === modelData ? "primary" : "secondary"
                        onClicked: panel.controller.change("anchor", modelData)
                    }
                }
            }
            RowLayout {
                enabled: panel.cfg.anchor !== "custom"; Layout.fillWidth: true
                Caption { text: "边缘距离" }
                UiSlider { Layout.fillWidth: true; from: 0; to: 120; stepSize: 1; value: panel.cfg.edgeMargin; onMoved: panel.controller.change("edgeMargin", Math.round(value)) }
                Caption { text: panel.cfg.edgeMargin + " px" }
            }
            UiSwitch { text: "锁定位置并开启鼠标穿透"; checked: panel.cfg.locked; onToggled: panel.controller.change("locked", checked) }
        }
        ColumnLayout {
            visible: panel.showControls && panel.page === "sample"; Layout.fillWidth: true
            RowLayout {
                Caption { text: "刷新间隔（ms）" }
                UiStepper { from: 100; to: 10000; stepSize: 100; value: panel.cfg.refreshIntervalMs; onValueModified: panel.controller.change("refreshIntervalMs", value) }
            }
            Label { Layout.fillWidth: true; text: panel.controller.status; color: Theme.accent; wrapMode: Text.Wrap }
            Caption { Layout.fillWidth: true; text: panel.controller.sensorNote; wrapMode: Text.Wrap }
        }
        Item { Layout.fillHeight: true }
        Rectangle { visible: panel.showControls; Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }
        RowLayout {
            visible: panel.showControls; Layout.fillWidth: true
            UiButton { variant: "ghost"; text: panel.page === "position" ? "← 返回指标与外观" : "屏幕与位置 ↗"; onClicked: panel.page = panel.page === "position" ? "main" : "position" }
            Item { Layout.fillWidth: true }
            UiButton { variant: "ghost"; text: panel.page === "sample" ? "← 返回指标与外观" : "采样与状态 ↗"; onClicked: panel.page = panel.page === "sample" ? "main" : "sample" }
        }
    }
}
