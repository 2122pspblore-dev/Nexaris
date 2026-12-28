import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Nexaris

ApplicationWindow {
    id: root
    width: 1440
    height: 900
    minimumWidth: 1000
    minimumHeight: 650
    visible: true
    title: "Nexaris"
    color: "#11151d"

    property bool startMenuOpen: false
    property bool quickCenterOpen: false
    property string activeApp: ""
    property var pinnedApps: [
        { name: "Files", glyph: "▰", color: "#e8b85c" },
        { name: "Browser", glyph: "◉", color: "#e58b72" },
        { name: "Settings", glyph: "⚙", color: "#aab8cc" },
        { name: "Calculator", glyph: "▦", color: "#82b7d8" },
        { name: "System Monitor", glyph: "⌁", color: "#83c7a5" }
    ]

    // Atmospheric wallpaper gradient; replaceable with a user-selected image.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#29384a" }
            GradientStop { position: 0.48; color: "#65717b" }
            GradientStop { position: 1.0; color: "#1c2928" }
        }
    }

    Image {
        anchors.fill: parent
        source: ""
        fillMode: Image.PreserveAspectCrop
        visible: false
    }

    // Soft ambient highlights add depth without requiring external assets.
    Rectangle {
        width: parent.width * 0.7
        height: parent.height * 0.6
        x: parent.width * 0.18
        y: parent.height * 0.16
        radius: width / 2
        color: "#d9a879"
        opacity: 0.10
        layer.enabled: true
    }

    Column {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 28
        spacing: 20

        Repeater {
            model: root.pinnedApps
            delegate: Item {
                width: 82
                height: 88
                Column {
                    anchors.centerIn: parent
                    spacing: 7
                    Rectangle {
                        width: 48; height: 48; radius: 14
                        color: "#dce5ef"
                        opacity: 0.94
                        anchors.horizontalCenter: parent.horizontalCenter
                        Text {
                            anchors.centerIn: parent
                            text: modelData.glyph
                            color: modelData.color
                            font.pixelSize: 25
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.name
                        color: "#f4f6fa"
                        font.pixelSize: 12
                    }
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
        onStartRequested: {
            root.startMenuOpen = !root.startMenuOpen
            root.quickCenterOpen = false
        }
        onAppRequested: function(appName) { root.activeApp = appName }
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
    }

    AppWindow {
        anchors.centerIn: parent
        visible: root.activeApp !== ""
        appName: root.activeApp
        onClosed: root.activeApp = ""
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: {
            root.startMenuOpen = false
            root.quickCenterOpen = false
        }
    }
}
