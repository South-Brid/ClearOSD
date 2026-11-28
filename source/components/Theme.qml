pragma Singleton
import QtQuick

QtObject {
    property bool daylight: false
    readonly property string fontFamily: "Microsoft YaHei UI"
    // Segoe Fluent Icons ships with Windows 11; MDL2 Assets shares its glyph codes on Windows 10.
    readonly property string iconFamily: Qt.fontFamilies().indexOf("Segoe Fluent Icons") >= 0
                                         ? "Segoe Fluent Icons" : "Segoe MDL2 Assets"

    readonly property color window: daylight ? "#f2f5f3" : "#101517"
    readonly property color sidebar: daylight ? "#f2f5f3" : "#101517"
    readonly property color surface: daylight ? "#ffffff" : "#181e21"
    readonly property color surfaceRaised: daylight ? "#ffffff" : "#2b3437"
    readonly property color control: daylight ? "#f2f5f3" : "#222a2d"
    readonly property color controlHover: daylight ? "#e4ede7" : "#303c3d"
    readonly property color controlPressed: daylight ? "#d7e5dd" : "#384743"
    readonly property color border: daylight ? "#cdd7d1" : "#323c3e"
    readonly property color borderStrong: daylight ? "#93a69a" : "#546361"
    readonly property color track: daylight ? "#c3d1c8" : "#3c4849"

    readonly property color text: daylight ? "#18241e" : "#edf2f0"
    readonly property color textSecondary: daylight ? "#43594d" : "#c3ceca"
    readonly property color textMuted: daylight ? "#506558" : "#a3b0af"
    readonly property color textDisabled: daylight ? "#67796e" : "#81928a"

    readonly property color accent: daylight ? "#196940" : "#8ce3ba"
    readonly property color accentHover: daylight ? "#20784b" : "#a3efcb"
    readonly property color accentPressed: daylight ? "#11552f" : "#71cc9f"
    readonly property color accentSoft: daylight ? "#deefe4" : "#223a2f"
    readonly property color accentBorder: daylight ? "#94b59f" : "#527664"
    readonly property color accentForeground: daylight ? "#ffffff" : "#123222"

    readonly property color warning: "#f0b86e"
    readonly property color danger: daylight ? "#a52d35" : "#f2777a"
    readonly property color dangerSoft: "#1ff2777a"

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
