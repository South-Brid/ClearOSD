pragma Singleton
import QtQuick

QtObject {
    property bool daylight: false
    readonly property string fontFamily: "Microsoft YaHei UI"
    // Segoe Fluent Icons ships with Windows 11; MDL2 Assets shares its glyph codes on Windows 10.
    readonly property string iconFamily: Qt.fontFamilies().indexOf("Segoe Fluent Icons") >= 0
                                         ? "Segoe Fluent Icons" : "Segoe MDL2 Assets"

    readonly property color window: daylight ? "#f2f5f8" : "#0f141b"
    readonly property color sidebar: daylight ? "#f2f5f8" : "#0f141b"
    readonly property color surface: daylight ? "#ffffff" : "#161d27"
    readonly property color surfaceRaised: daylight ? "#f7f9fb" : "#1c2532"
    readonly property color control: daylight ? "#e9eff5" : "#222d3d"
    readonly property color controlHover: daylight ? "#dde6ef" : "#2a374a"
    readonly property color controlPressed: daylight ? "#d0dce8" : "#324157"
    readonly property color border: daylight ? "#dce3ec" : "#283344"
    readonly property color borderStrong: daylight ? "#b6c3d4" : "#3a495f"
    readonly property color track: daylight ? "#cfd9e4" : "#2c384b"

    readonly property color text: daylight ? "#16202d" : "#eef2f7"
    readonly property color textSecondary: daylight ? "#334155" : "#d5deea"
    readonly property color textMuted: daylight ? "#64748b" : "#8f9db2"
    readonly property color textDisabled: daylight ? "#94a3b8" : "#5e6d82"

    readonly property color accent: daylight ? "#0f9f76" : "#2dd4bf"
    readonly property color accentHover: daylight ? "#12b586" : "#4ee2cf"
    readonly property color accentPressed: daylight ? "#0c8562" : "#1ebea9"
    readonly property color accentSoft: daylight ? "#e0f5ee" : "#183938"
    readonly property color accentBorder: daylight ? "#8fd4be" : "#2b6f6a"
    readonly property color accentForeground: daylight ? "#ffffff" : "#06231f"

    readonly property color warning: "#f59e0b"
    readonly property color danger: daylight ? "#dc2626" : "#f87171"
    readonly property color dangerSoft: daylight ? "#14dc2626" : "#1af87171"

    readonly property int radiusLarge: 16
    readonly property int radiusMedium: 6
    readonly property int radiusSmall: 6
    readonly property int controlHeight: 28

    readonly property int fontTitle: 22
    readonly property int fontSection: 15
    readonly property int fontBody: 13
    readonly property int fontCaption: 12
    readonly property int fontTiny: 11

    // "ctrl+alt+1" -> "Ctrl+Alt+1"; stored hotkeys may come from older versions.
    function formatHotkey(sequence) {
        return String(sequence || "").split("+").map(function(part) {
            part = part.trim()
            return part.length > 0 ? part.charAt(0).toUpperCase() + part.slice(1) : part
        }).join("+")
    }

    // Segoe Fluent Icons / MDL2 code points.
    readonly property string iconMonitor: "\uE9D9"
    readonly property string iconBrightness: "\uE706"
    readonly property string iconDisplay: "\uE7F4"
    readonly property string iconEye: "\uE890"
    readonly property string iconList: "\uE8FD"
    readonly property string iconColor: "\uE790"
    readonly property string iconPosition: "\uE81E"
    readonly property string iconLock: "\uE72E"
    readonly property string iconInfo: "\uE946"
    readonly property string iconCheck: "\uE73E"
    readonly property string iconChevronDown: "\uE70D"
    readonly property string iconReset: "\uE777"
    readonly property string iconCopy: "\uE8C8"
    readonly property string iconSave: "\uE74E"
    readonly property string iconDelete: "\uE74D"
    readonly property string iconKeyboard: "\uE765"
    readonly property string iconUnlink: "\uE711"
    readonly property string iconMinimize: "\uE921"
    readonly property string iconAdd: "\uE710"
    readonly property string iconRemove: "\uE738"
    readonly property string iconEdit: "\uE70F"
    readonly property string iconProfile: "\uE8F1"
}
