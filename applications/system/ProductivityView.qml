import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: view
    property string appName: "System"
    property string detail: ""
    property string report: ""

    function refreshReport() {
        if (appName === "System Information") report = SystemBridge.systemInformation()
        else if (appName === "Disk Manager") report = SystemBridge.diskInventory()
        else if (appName === "Network Manager") report = SystemBridge.networkStatus()
        else if (appName === "Controller Manager") report = SystemBridge.controllerInventory()
        else if (appName === "Device Manager") report = SystemBridge.gpuInventory() + "\n" + SystemBridge.controllerInventory() + "\n" + SystemBridge.networkStatus()
        else if (appName === "Firewall Manager") report = SystemBridge.firewallStatus()
        else if (appName === "Backup Center" || appName === "Recovery") report = SystemBridge.snapshotStatus()
        else if (appName === "Gaming") report = SystemBridge.steamLibraryInventory() + "\n" + SystemBridge.controllerInventory()
        else report = ""
    }

    property var sections: ({
        "Update Center": [
            { title: "Check for updates", description: "Check configured Arch repositories and the latest Nexaris release.", action: "updates" }
        ],
        "Device Manager": [
            { title: "Open display settings", description: "Configure monitors, resolution, scale, and refresh rate.", action: "display" },
            { title: "Open network devices", description: "Manage wired and wireless connections.", action: "network" },
            { title: "Open Bluetooth devices", description: "Manage paired and discoverable Bluetooth devices.", action: "bluetooth" }
        ],
        "Network Manager": [
            { title: "Network connections", description: "Open NetworkManager connection settings.", action: "network" }
        ],
        "Power Manager": [
            { title: "Power settings", description: "Open KDE power management settings.", action: "power" }
        ],
        "Clipboard History": [
            { title: "Clipboard settings", description: "Configure the desktop clipboard service. Nexaris does not persist clipboard contents yet.", action: "clipboard" }
        ],
        "Screenshot Studio": [
            { title: "Take a screenshot", description: "Open Spectacle for screen, window, and region captures.", action: "screenshot" },
            { title: "Screen recording", description: "Open an installed screen recording tool.", action: "record" }
        ],
        "Archive Manager": [
            { title: "Open Ark", description: "Browse and create compressed archives.", action: "archive" }
        ],
        "Terminal": [
            { title: "Open Konsole", description: "Launch a terminal window.", action: "terminal" }
        ],
        "Disk Manager": [
            { title: "Partition manager", description: "Open KDE Partition Manager if installed. Disk changes are handled by that application.", action: "partition" }
        ],
        "System Information": [
            { title: "System Monitor", description: "Open live process and resource monitoring.", action: "monitor" }
        ],
        "Controller Manager": [
            { title: "Controller settings", description: "Open available input-device settings. Inventory below is read-only.", action: "controller-settings" }
        ],
        "Backup Center": [
            { title: "Open file manager", description: "Browse files before choosing a backup tool. Automated backup and restore are not implemented yet.", action: "files" }
        ],
        "Recovery": [
            { title: "Refresh snapshot status", description: "Read available Snapper snapshots without changing them.", action: "recovery" }
        ],
        "Firewall Manager": [
            { title: "Refresh firewall status", description: "Read the detected firewall status. Rules are not changed.", action: "firewall" }
        ],
        "Accessibility Center": [
            { title: "Accessibility settings", description: "Open KDE accessibility preferences.", action: "accessibility" }
        ],
        "Compatibility Center": [
            { title: "Detect runtimes", description: "Inspect installed compatibility runtimes.", action: "compat-detect" },
            { title: "Compatibility guide", description: "Read supported formats and architecture limitations.", action: "compat-docs" }
        ],
        "Gaming": [
            { title: "Detect gaming components", description: "Inspect Steam games and connected controllers.", action: "gaming" }
        ],
        "Virtual Desktops": [
            { title: "Workspace settings", description: "Configure KWin virtual desktops and workspace behavior.", action: "overview" }
        ],
        "Window Management": [
            { title: "Window behavior settings", description: "Configure KWin snapping, tiling, focus, and window rules.", action: "kwin" }
        ],
        "Notification Center": [
            { title: "Notification preferences", description: "Open KDE notification settings. Native Nexaris notification history is not implemented yet.", action: "notifications" }
        ],
        "Theme Manager": [
            { title: "Appearance settings", description: "Change desktop appearance and themes.", action: "appearance" },
            { title: "Wallpaper settings", description: "Choose desktop wallpaper.", action: "wallpaper" }
        ]
    })

    Component.onCompleted: refreshReport()

    Rectangle { anchors.fill: parent; color: "#111923" }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10
        Label { text: view.appName; color: "#f0f3f6"; font.pixelSize: 20; font.weight: Font.DemiBold }
        Label { text: "Nexaris system workspace"; color: "#8e9baa"; font.pixelSize: 10 }
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            ColumnLayout {
                width: parent.width
                spacing: 8
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: reportLabel.implicitHeight + 24
                    visible: view.report.length > 0
                    radius: 9
                    color: "#1a2531"
                    border.color: "#2b3a48"
                    Label {
                        id: reportLabel
                        anchors.fill: parent
                        anchors.margins: 12
                        text: view.report
                        color: "#b9c5d0"
                        font.pixelSize: 10
                        font.family: "monospace"
                        wrapMode: Text.Wrap
                    }
                }
                Repeater {
                    model: view.sections[view.appName] || []
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 86
                        radius: 10
                        color: "#1a2531"
                        border.color: "#2b3a48"
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Label { text: modelData.title; color: "#e4eaf0"; font.pixelSize: 11; font.weight: Font.DemiBold }
                                Label { text: modelData.description; color: "#8e9baa"; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            }
                            Button {
                                text: "Open"
                                onClicked: {
                                    if (modelData.action === "recovery") view.refreshReport()
                                    else if (modelData.action === "firewall") view.refreshReport()
                                    else if (modelData.action === "gaming") view.refreshReport()
                                    else {
                                        const ok = SystemBridge.launchDesktopTool(modelData.action)
                                        view.detail = ok ? "Opened the requested desktop tool." : "The requested tool is not installed or could not be started."
                                    }
                                }
                            }
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: statusLabel.implicitHeight + 22
                    radius: 9
                    color: "#202b36"
                    border.color: "#344555"
                    Label {
                        id: statusLabel
                        anchors.fill: parent
                        anchors.margins: 10
                        text: view.detail.length ? view.detail : "System reports are read-only. Destructive disk, firewall, driver, and restore actions are not exposed here."
                        color: "#9aa8b5"
                        font.pixelSize: 9
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
