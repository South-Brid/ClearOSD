import QtQuick
import QtTest
import ".." as App
import "../components" as C

TestCase {
    id: test
    name: "ScreenHelmOverview"
    when: windowShown
    property QtObject backend: QtObject {
        signal showSettings()
        property var config: ({daylight:false, metrics:["fps","gpu"], screen:0, anchor:"topRight", hidden:false, locked:false, fontSize:18, backgroundOpacity:0.42, textColor:"#ffffff", backgroundColor:"#111820", edgeMargin:14, refreshIntervalMs:700})
        property string status: "RTSS 已连接"
        property string sensorNote: "硬件数据来自 LHM"
        property var screenNames: ["1 · 主屏"]
        property bool desktopVisible: !config.hidden
        property var overlayStyle: ({fontFamily:"Consolas",fontWeight:500,fontSize:config.fontSize,textColor:config.textColor,backgroundColor:config.backgroundColor,backgroundOpacity:config.backgroundOpacity,text:"FPS 144  |  GPU 68%"})
        function change(key, value) { const c = Object.assign({}, config); c[key] = value; config = c }
    }
    property QtObject brightnessBackend: QtObject {
        property var monitors: [{primary:true}]
        property bool startupEnabled: false
        property int currentMonitorIndex: 0
        property real gamma: 1
        property int brightness: 0
        property real contrast: 1
        property var profiles: ["default"]
        property string selectedProfile: "default"
        property string selectedHotkey: ""
        property var profileHotkeys: ({})
        property bool modified: false
        property string statusText: "就绪"
        function selectProfile(name) { selectedProfile = name }
        function saveProfile(name, hotkey) { return true }
    }
    App.Main { id: app }

    function findControl(item, text) {
        if (item.visible && item.text === text && typeof item.clicked === "function") return item
        for (const child of item.children) {
            if (!child.visible) continue
            const found = findControl(child, text)
            if (found) return found
        }
        return null
    }
    function press(text) {
        const button = findControl(app.contentItem, text)
        verify(button !== null, text)
        mouseClick(button)
        wait(40)
    }
    function checkBounds(item) {
        for (const child of item.children) {
            if (!child.visible || child.opacity === 0) continue
            if (typeof child.clicked === "function" && child.text) {
                const p = child.mapToItem(app.contentItem, 0, 0)
                verify(p.x >= -1 && p.y >= -1 && p.x + child.width <= app.width + 1 && p.y + child.height <= app.height + 1,
                       child.text + " outside " + app.width + "x" + app.height + " at " + p + " " + child.width + "x" + child.height)
            }
            checkBounds(child)
        }
    }
    function test_layoutAndThemes() {
        app.width = 880; app.height = 620; wait(100)
        verify(!app.narrow)
        checkBounds(app.contentItem)
        press("白天")
        tryCompare(C.Theme, "daylight", true)
        compare(backend.config.textColor, "#ffffff")
        compare(backend.config.backgroundColor, "#111820")
        press("夜晚")
        tryCompare(C.Theme, "daylight", false)
        press("屏幕与位置 ↗"); checkBounds(app.contentItem); press("← 返回指标与外观")
        press("+ 新建方案"); checkBounds(app.contentItem); press("取消")
        app.width = 320; app.height = 568; wait(80)
        verify(app.narrow)
        checkBounds(app.contentItem)
        press("指标、配色与位置"); compare(app.expanded,0); checkBounds(app.contentItem)
        press("← 返回双模块总览")
        press("显示参数、方案与快捷键"); compare(app.expanded,1); checkBounds(app.contentItem)
        press("保存"); checkBounds(app.contentItem)
    }
}
