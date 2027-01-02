import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../applications/files"
import "../../applications/browser"
import "../../applications/settings"
import "../../applications/calculator"
import "../../applications/gallery"
import "../../applications/system"

Item {
    id: window
    property string appName: "Application"
    signal closed()
    property bool maximized: false
    property real restoreX: 0
    property real restoreY: 0
    property real restoreWidth: 760
    property real restoreHeight: 520
    width: maximized ? parent.width - 36 : restoreWidth
    height: maximized ? parent.height - 100 : restoreHeight
    x: maximized ? 18 : restoreX
    y: maximized ? 18 : restoreY

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: "#f0192029"
        border.color: "#55ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        Rectangle {
            Layout.fillWidth: true
            height: 48
            color: "#18232e"
            radius: 16
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 17
                anchors.rightMargin: 10
                Label { text: window.appName; color: "#eef2f6"; font.pixelSize: 13; font.weight: Font.DemiBold }
                Item { Layout.fillWidth: true }
                ToolButton { text: "—"; onClicked: window.visible = false }
                ToolButton { text: window.maximized ? "❐" : "□"; onClicked: window.maximized = !window.maximized }
                ToolButton { text: "×"; onClicked: window.closed() }
            }
            DragHandler {
                target: window
                enabled: !window.maximized
                onActiveChanged: if (active) window.z = 20
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#25ffffff" }
        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            sourceComponent: window.appName === "Browser" ? browserComponent : window.appName === "Files" ? filesComponent : window.appName === "Settings" ? settingsComponent : window.appName === "Calculator" ? calculatorComponent : window.appName === "Gallery" ? galleryComponent : systemApps.indexOf(window.appName) >= 0 ? systemToolsComponent : productivityApps.indexOf(window.appName) >= 0 ? productivityComponent : placeholderComponent
        }
    }

    Component {
        id: browserComponent
        BrowserView { }
    }
    Component {
        id: filesComponent
        FilesView { }
    }
    Component {
        id: settingsComponent
        SettingsView { }
    }
    Component {
        id: calculatorComponent
        CalculatorView { }
    }
    Component {
        id: galleryComponent
        GalleryView { }
    }
    property var systemApps: ["Control Center", "Performance", "System Monitor", "App Store", "Gaming", "Security", "Recovery"]
    property var productivityApps: ["Update Center", "Device Manager", "Network Manager", "Power Manager", "Clipboard History", "Screenshot Studio", "Archive Manager", "Terminal", "Disk Manager", "System Information", "Controller Manager", "Backup Center", "Firewall Manager", "Accessibility Center", "Compatibility Center", "Virtual Desktops", "Window Management", "Theme Manager", "Notification Center"]
    Component {
        id: systemToolsComponent
        SystemToolsView { appName: window.appName === "System Monitor" ? "Performance" : window.appName }
    }
    Component {
        id: productivityComponent
        ProductivityView { appName: window.appName }
    }
    Component {
        id: placeholderComponent
        Item {
            Column {
                anchors.centerIn: parent
                spacing: 8
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: window.appName; color: "#e9edf2"; font.pixelSize: 20; font.weight: Font.Medium }
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: "This application is not implemented yet."; color: "#9ba8b6"; font.pixelSize: 11 }
            }
        }
    }
}