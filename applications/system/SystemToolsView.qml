import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: toolsView
    property string appName: "System"
    property var detected: SystemBridge.integrations()
    property string report: ""

    function refreshReport() {
        detected = SystemBridge.integrations()
        if (appName === "App Store") report = SystemBridge.flatpakInventory()
        else if (appName === "Security") report = SystemBridge.firewallStatus()
        else if (appName === "Recovery") report = SystemBridge.snapshotStatus()
        else report = ""
    }
    Component.onCompleted: refreshReport()

    Rectangle { anchors.fill: parent; color: "#111923" }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 11

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Label { text: toolsView.appName; color: "#f0f3f6"; font.pixelSize: 20; font.weight: Font.DemiBold }
                Label { text: "Linux system integration"; color: "#8e9baa"; font.pixelSize: 10 }
            }
            Item { Layout.fillWidth: true }
            ToolButton { text: "↻"; onClicked: toolsView.refreshReport(); ToolTip.visible: hovered; ToolTip.text: "Refresh status" }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: 8
            rowSpacing: 8
            Repeater {
                model: [
                    { title: "CPU", value: SystemBridge.metrics.cpuPercent >= 0 ? Math.round(SystemBridge.metrics.cpuPercent) + "%" : "N/A" },
                    { title: "Memory", value: Math.round(SystemBridge.metrics.memoryUsedMb || 0) + " / " + Math.round(SystemBridge.metrics.memoryTotalMb || 0) + " MB" },
                    { title: "Disk", value: Math.round(SystemBridge.metrics.diskUsedGb || 0) + " / " + Math.round(SystemBridge.metrics.diskTotalGb || 0) + " GB" }
                ]
                delegate: Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 62
                    radius: 10; color: "#1b2733"; border.color: "#2b3a48"
                    Column {
                        anchors.centerIn: parent; spacing: 4
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.title; color: "#8e9baa"; font.pixelSize: 9 }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.value; color: "#e7edf3"; font.pixelSize: 12; font.weight: Font.DemiBold }
                    }
                }
            }
        }

        Label {
            text: toolsView.appName === "Performance" ? "Live resource overview (updates every 2 seconds)" :
                  toolsView.appName === "Control Center" ? "Detected system service interfaces" :
                  toolsView.appName === "App Store" ? "Installed Flatpak applications" :
                  toolsView.appName === "Gaming" ? "Gaming components detected on this system" :
                  toolsView.appName === "Security" ? "Firewall status and security integration availability" :
                  "Snapshot and recovery integration status"
            color: "#dce4eb"; font.pixelSize: 12; font.weight: Font.Medium
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            ColumnLayout {
                width: parent.width
                spacing: 7
                Repeater {
                    model: toolsView.appName === "Control Center"
                        ? ["nmcli", "wpctl", "bluetoothctl", "brightnessctl", "powerprofilesctl", "kscreen-doctor"]
                        : toolsView.appName === "Gaming"
                        ? ["steam", "gamescope", "gamemoderun"]
                        : toolsView.appName === "Security"
                        ? ["ufw", "firewall-cmd", "flatpak"]
                        : toolsView.appName === "Recovery"
                        ? ["snapper", "rsync"]
                        : []
                    delegate: Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 45
                        radius: 8; color: "#1a2531"; border.color: "#293746"
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                            Label { text: modelData; color: "#e4eaf0"; font.pixelSize: 11; Layout.fillWidth: true }
                            Label {
                                text: toolsView.detected[modelData] ? "Detected" : "Not detected"
                                color: toolsView.detected[modelData] ? "#9ec6a7" : "#d4aa83"
                                font.pixelSize: 10
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(96, reportText.implicitHeight + 28)
                    radius: 9; color: "#1a2531"; border.color: "#293746"
                    visible: toolsView.appName === "App Store" || toolsView.appName === "Security" || toolsView.appName === "Recovery"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 12; spacing: 6
                        Label {
                            text: toolsView.appName === "App Store" ? "Flatpak inventory" :
                                  toolsView.appName === "Security" ? "Firewall report" : "Snapshot report"
                            color: "#dce4eb"; font.pixelSize: 11; font.weight: Font.DemiBold
                        }
                        Label {
                            id: reportText
                            Layout.fillWidth: true
                            text: toolsView.report.length ? toolsView.report : "No report available."
                            color: "#93a1af"; font.pixelSize: 10
                            wrapMode: Text.Wrap
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 66
                    radius: 9; color: "#202b36"; border.color: "#344555"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 11; spacing: 3
                        Label { text: "Integration status, not a completion claim"; color: "#e3c49e"; font.pixelSize: 10; font.weight: Font.DemiBold }
                        Label {
                            Layout.fillWidth: true
                            text: toolsView.appName === "App Store" ? "This first pass lists installed Flatpaks only. Catalog search, installation, updates, and native package transactions are not wired yet." :
                                  toolsView.appName === "Recovery" ? "This first pass checks Snapper snapshots. Backup scheduling, restore, boot repair, and recovery media are not wired yet." :
                                  toolsView.appName === "Security" ? "Firewall reporting is read-only. Policy editing, Flatpak permission management, and encryption setup are not wired yet." :
                                  toolsView.appName === "Gaming" ? "Detection only. Steam library management, controller configuration, Proton metadata, and per-game profiles remain future work." :
                                  toolsView.appName === "Control Center" ? "Service detection only. Hardware controls will be enabled after safe D-Bus/service adapters and device testing are added." :
                                  "Metrics are read-only. Startup management, power profiles, cleanup previews, and Game Mode are not yet wired."
                            color: "#8f9eac"; font.pixelSize: 9; wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
        Label {
            text: "Host: " + (SystemBridge.metrics.hostname || "unknown") + "  ·  " + (SystemBridge.metrics.kernel || "kernel unavailable")
            color: "#718091"; font.pixelSize: 9
        }
    }
}
