import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: view
    property string appName: "System"
    property string detail: ""\n    property string report: ""
    property var sections: ({
        "Update Center": [
            { title: "Check for updates", description: "Check configured Arch repositories and the latest Nexaris release.", action: "updates" },
            { title: "Open system settings", description: "Manage system software and repositories using KDE tools.", action: "settings" }
        ],
        "Device Manager": [
            { title: "Display configuration", description: "Open KDE display settings for monitor layout, scale and refresh rate.", action: "display" },
            { title: "Network connections", description: "Manage Wi-Fi and wired connections through NetworkManager.", action: "network" },
            { title: "Bluetooth devices", description: "Open the available Bluetooth device manager.", action: "bluetooth" },
            { title: "Hardware inventory", description: "View detected graphics and controller devices.", action: "inventory" }
        ],
        "Network Manager": [
            { title: "Network connections", description: "Open NetworkManager connection editor.", action: "network" },
            { title: "Network status", description: "Read current NetworkManager device status.", action: "netstatus" }
        ],
        "Power Manager": [
            { title: "Power settings", description: "Open KDE power management settings.", action: "power" },
            { title: "Power profile", description: "Open the Nexaris Control Center for available power profiles.", action: "control" }
        ],
        "Clipboard History": [
            { title: "Clipboard privacy", description: "Clipboard history is not persisted by Nexaris yet. Sensitive clipboard contents should not be stored without explicit user control.", action: "clipboard" },
            { title: "Open clipboard settings", description: "Configure the clipboard service provided by the desktop environment.", action: "settings" }
        ],
        "Screenshot Studio": [
            { title: "Take a screenshot", description: "Open Spectacle for region, window, and screen captures.", action: "screenshot" },
            { title: "Screen recording", description: "Use the screen recorder available in the desktop environment, if installed.", action: "record" }
        ],
        "Archive Manager": [
            { title: "Open Archive Manager", description: "Open KDE Ark to browse and create archives.", action: "archive" }
        ],
        "Terminal": [
            { title: "Open terminal", description: "Launch Konsole in your current desktop session.", action: "terminal" }
        ],
        "Disk Manager": [
            { title: "Disk inventory", description: "Read-only list of detected block devices and partitions.", action: "disks" },
            { title: "Open partition manager", description: "Open KDE Partition Manager if installed. Destructive operations require separate confirmation.", action: "partition" }
        ],
        "System Information": [
            { title: "System report", description: "Kernel, host, memory, storage, and desktop information.", action: "info" },
            { title: "System monitor", description: "Open KDE System Monitor for process and resource details.", action: "monitor" }
        ],
        "Controller Manager": [
            { title: "Controller inventory", description: "Read-only discovery of Linux joystick device nodes.", action: "controllers" },
            { title: "Controller configuration", description: "Controller mapping and per-game profiles are not implemented yet.", action: "controller-settings" }
        ],
        "Backup Center": [
            { title: "Backup tools", description: "Open the file manager. No backup or restore operation is performed by this preview.", action: "files" },
            { title: "Recovery status", description: "Check whether Snapper snapshots are available.", action: "recovery" }
        ],
        "Recovery": [
            { title: "Snapshot status", description: "Read-only Snapper snapshot inventory.", action: "recovery" },
            { title: "Recovery documentation", description: "Review the project's recovery and safety notes.", action: "docs" }
        ],
        "Firewall Manager": [
            { title: "Firewall status", description: "Read-only firewall status. No rules are changed.", action: "firewall" },
            { title: "Firewall settings", description: "Policy editing is not enabled in this preview.", action: "firewall-settings" }
        ],
        "Accessibility Center": [
            { title: "Accessibility settings", description: "Open KDE accessibility settings for keyboard, visual, and input options.", action: "accessibility" },
            { title: "Reduce motion", description: "Use the Nexaris appearance settings to adjust supported shell animation preferences.", action: "settings" }
        ],
        "Compatibility Center": [
            { title: "Compatibility runtimes", description: "Inspect available Wine, QEMU, DOSBox, ScummVM, Waydroid, and CPU translation tools.", action: "compat-detect" },
            { title: "Compatibility documentation", description: "See supported formats, architecture limits, and runtime setup notes.", action: "compat-docs" }
        ],
        "Gaming": [
            { title: "Gaming components", description: "Inspect installed Steam, Gamescope, GameMode, and controller devices.", action: "gaming" },
            { title: "Gaming settings", description: "Open KDE settings for display and input configuration.", action: "display" }
        ],
        "Virtual Desktops": [
            { title: "Workspace overview", description: "Virtual desktops are managed by KWin. Use the compositor's workspace shortcuts or overview.", action: "overview" },
            { title: "Window management", description: "Open KDE workspace and window behavior settings.", action: "settings" }
        ],
        "Window Management": [
            { title: "KWin settings", description: "Configure snapping, tiling, focus, and window rules using KDE's compositor settings.", action: "kwin" },
            { title: "Display configuration", description: "Configure monitor placement and scaling.", action: "display" }
        ],
        "Notification Center": [\n            { title: "Notification preferences", description: "Open KDE notification settings. Native Nexaris notification history and Do Not Disturb controls are not implemented yet.", action: "notifications" }\n        ],\n        "Theme Manager": [
            { title: "Appearance settings", description: "Open KDE appearance settings. Nexaris shell currently defaults to dark mode.", action: "appearance" },
            { title: "Wallpaper settings", description: "Choose wallpaper using KDE desktop settings.", action: "wallpaper" }
        ]
    })

    Component.onCompleted: {\n        if (appName === "System Information") report = SystemBridge.systemInformation()\n        else if (appName === "Disk Manager") report = SystemBridge.diskInventory()\n        else if (appName === "Network Manager") report = SystemBridge.networkStatus()\n        else if (appName === "Controller Manager") report = SystemBridge.controllerInventory()\n        else if (appName === "Device Manager") report = SystemBridge.gpuInventory() + "\\n" + SystemBridge.controllerInventory() + "\\n" + SystemBridge.networkStatus()\n        else if (appName === "Firewall Manager") report = SystemBridge.firewallStatus()\n        else if (appName === "Backup Center" || appName === "Recovery") report = SystemBridge.snapshotStatus()\n    }\n\n    Rectangle { anchors.fill: parent; color: "#111923" }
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
                                    const result = SystemBridge.launchDesktopTool(modelData.action)
                                    view.detail = result ? "Request sent to the desktop session." : "This tool is unavailable or not supported on this system."
                                }
                            }
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 66
                    radius: 9
                    color: "#202b36"
                    border.color: "#344555"
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 3
                        Label { text: "Status"; color: "#e3c49e"; font.pixelSize: 10; font.weight: Font.DemiBold }
                        Label { text: view.detail.length ? view.detail : "Native tools are opened only when installed. Nexaris does not run destructive disk, firewall, or restore operations from this panel."; color: "#9aa8b5"; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    }
                }
            }
        }
    }
}
