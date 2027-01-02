import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: root
    width: 1440
    height: 900
    minimumWidth: 1000
    minimumHeight: 650
    visible: true
    visibility: Window.FullScreen
    flags: Qt.FramelessWindowHint
    title: "Nexaris"
    color: "#10141c"
    palette.window: "#10141c"
    palette.windowText: "#e8edf3"
    palette.base: "#171e29"
    palette.alternateBase: "#202a37"
    palette.text: "#e8edf3"
    palette.button: "#202a37"
    palette.buttonText: "#e8edf3"
    palette.highlight: "#52677e"
    palette.highlightedText: "#ffffff"

    property bool startMenuOpen: false
    property bool quickCenterOpen: false
    property string activeApp: ""
    property var pinnedApps: [
        { name: "Files", glyph: "▰", color: "#e8b85c" },
        { name: "Browser", glyph: "◎", color: "#d9a18d" },
        { name: "Settings", glyph: "⚙", color: "#b8c4d0" },
        { name: "Calculator", glyph: "▦", color: "#8ebbd1" },
        { name: "System Monitor", glyph: "⌁", color: "#91bca7" }
    ]

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#111925" }
            GradientStop { position: 0.55; color: "#171d27" }
            GradientStop { position: 1.0; color: "#101820" }
        }
    }

    Rectangle {
        width: parent.width * 0.62
        height: parent.height * 0.52
        x: parent.width * 0.24
        y: parent.height * 0.18
        radius: width / 2
        color: "#52677e"
        opacity: 0.055
    }

    Column {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 28
        spacing: 17
        Repeater {
            model: root.pinnedApps
            delegate: Item {
                width: 82
                height: 88
                Column {
                    anchors.centerIn: parent
                    spacing: 7
                    Rectangle {
                        width: 47; height: 47; radius: 13
                        color: "#252f3b"
                        border.color: "#354252"
                        anchors.horizontalCenter: parent.horizontalCenter
                        Label { anchors.centerIn: parent; text: modelData.glyph; color: modelData.color; font.pixelSize: 23 }
                    }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.name; color: "#e8edf3"; font.pixelSize: 11 }
                }
                MouseArea {
                    anchors.fill: parent
                    onDoubleClicked: root.activeApp = modelData.name
                }
            }
        }
    }

    TopBar {
        id: topBar
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 12
        onQuickCenterRequested: {
            root.quickCenterOpen = !root.quickCenterOpen
            root.startMenuOpen = false
        }
    }

    Taskbar {
        id: taskbar
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 12
        apps: root.pinnedApps
        activeApp: root.activeApp
        onStartRequested: {
            root.startMenuOpen = !root.startMenuOpen
            root.quickCenterOpen = false
        }
        onAppRequested: function(appName) {
            root.activeApp = root.activeApp === appName ? "" : appName
        }
    }

    StartMenu {
        id: startMenu
        anchors.left: parent.left
        anchors.bottom: taskbar.top
        anchors.leftMargin: 18
        anchors.bottomMargin: 10
        visible: root.startMenuOpen
        onAppRequested: function(appName) {
            root.activeApp = appName
            root.startMenuOpen = false
        }
        onDismissed: root.startMenuOpen = false
    }

    QuickCenter {
        id: quickCenter
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.rightMargin: 24
        anchors.topMargin: 12
        visible: root.quickCenterOpen
        onDismissed: root.quickCenterOpen = false
        onAppRequested: function(appName) { root.activeApp = appName; root.quickCenterOpen = false }
    }

    AppWindow {
        id: activeWindow
        x: 260
        y: 135
        visible: root.activeApp !== ""
        appName: root.activeApp
        onClosed: root.activeApp = ""
    }

    Shortcut {
        sequence: "Meta"
        onActivated: {
            root.startMenuOpen = !root.startMenuOpen
            root.quickCenterOpen = false
        }
    }
    Shortcut {
        sequence: "Escape"
        onActivated: {
            root.startMenuOpen = false
            root.quickCenterOpen = false
        }
    }
}
