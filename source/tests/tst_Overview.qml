import QtQuick
import QtTest
import ".." as App
import "../components" as C

TestCase {
    id: test
    name: "ScreenHelmBrightness"
    when: windowShown
    property QtObject brightnessBackend: QtObject {
        property bool daylight: false
        property var monitors: [{primary:true}]
        property bool startupEnabled: false
        property int currentMonitorIndex: 0
        property real gamma: 1
        property int brightness: 0
        property real contrast: 1
        property var profiles: ["default", "方案1", "方案2", "方案3", "默认"]
        property string selectedProfile: "default"
        property string selectedHotkey: ""
        property var profileHotkeys: ({"default":"Ctrl+1", "方案1":"Ctrl+2", "方案2":"Ctrl+3", "方案3":"Ctrl+4"})
        property bool modified: false
        property string statusText: "就绪"
        function selectProfile(name) { selectedProfile = name }
        property int saveCount: 0
        function saveProfile(name, hotkey) { saveCount++; return true }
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
        wait(100)
        verify(!app.narrow)
        checkBounds(app.contentItem)
        press("白天")
        tryCompare(C.Theme, "daylight", true)
        press("夜晚")
        tryCompare(C.Theme, "daylight", false)
        press("+ 新建方案")
        checkBounds(app.contentItem)
        press("取消")
        press("保存当前方案")
        compare(brightnessBackend.saveCount, 1)
        app.width = 320; app.height = 700; wait(80)
        verify(app.narrow)
        checkBounds(app.contentItem)
        press("保存")
        compare(brightnessBackend.saveCount, 2)
        press("+ 新建方案")
        checkBounds(app.contentItem)
        press("取消")
        app.height = app.minimumHeight
        wait(80)
        const scroll = findChild(app.contentItem, "brightnessScroll")
        verify(scroll.contentHeight > scroll.availableHeight)
        scroll.contentItem.contentY = scroll.contentHeight - scroll.availableHeight
        const reset = findControl(app.contentItem, "恢复当前屏")
        verify(reset.mapToItem(app.contentItem, 0, reset.height).y <= app.height)
    }
}
