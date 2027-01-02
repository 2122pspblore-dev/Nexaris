import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: toolsView
    property string appName: "System"
    property var detected: SystemBridge.integrations()
    property string report: ""
    property string packageQuery: ""
    property string packageResults: ""
    property string packageMessage: ""
    property string packageAppId: ""
    property bool packageBusy: false
    property var audio: SystemBridge.audioStatus()
    property var brightness: SystemBridge.brightnessStatus()

    function refreshReport() {
        detected = SystemBridge.integrations()
        audio = SystemBridge.audioStatus()
        brightness = SystemBridge.brightnessStatus()
        if (appName === "App Store") report = SystemBridge.flatpakInventory()
        else if (appName === "Security") report = SystemBridge.firewallStatus()
        else if (appName === "Recovery") report = SystemBridge.snapshotStatus()
        else if (appName === "Performance") report = SystemBridge.processInventory()
        else if (appName === "Gaming") report = SystemBridge.steamLibraryInventory()
        else report = ""
    }
    Component.onCompleted: refreshReport()
    Timer {
        interval: 1000
        repeat: true
        running: toolsView.appName === "Performance"
        onTriggered: toolsView.report = SystemBridge.processInventory()
    }
    Connections {
        target: SystemBridge
        function onFlatpakSearchFinished(output, error) { toolsView.packageBusy = false; toolsView.packageResults = output; toolsView.packageMessage = error.length ? error : "Search complete." }
        function onFlatpakOperationFinished(operation, success, details) { toolsView.packageBusy = false; toolsView.packageMessage = operation + (success ? " completed. " : " failed. ") + details; toolsView.refreshReport() }
    }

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
            Button {
                visible: toolsView.appName === "Performance"
                text: "Open full monitor"
                onClicked: {
                    const ok = SystemBridge.launchDesktopTool("monitor")
                    toolsView.packageMessage = ok ? "System Monitor opened." : "The platform System Monitor could not be started."
                }
            }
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

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: controlColumn.implicitHeight + 22
            visible: toolsView.appName === "Control Center"
            radius: 10
            color: "#1a2531"
            border.color: "#344555"
            ColumnLayout {
                id: controlColumn
                anchors.fill: parent
                anchors.margins: 11
                spacing: 8
                Label { text: "Device controls"; color: "#e4eaf0"; font.pixelSize: 11; font.weight: Font.DemiBold }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Wi-Fi radio"; color: "#cbd5df"; font.pixelSize: 10; Layout.fillWidth: true }
                    Switch {
                        checked: !!toolsView.detected.wifiEnabled
                        enabled: !!toolsView.detected.nmcli
                        onToggled: {
                            const ok = SystemBridge.setWifiEnabled(checked)
                            toolsView.refreshReport()
                            if (!ok) toolsView.report = "Could not change Wi-Fi. Check NetworkManager status and permissions."
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Bluetooth power"; color: "#cbd5df"; font.pixelSize: 10; Layout.fillWidth: true }
                    Switch {
                        checked: !!toolsView.detected.bluetoothPowered
                        enabled: !!toolsView.detected.bluetoothctl
                        onToggled: {
                            const ok = SystemBridge.setBluetoothEnabled(checked)
                            toolsView.refreshReport()
                            if (!ok) toolsView.report = "Could not change Bluetooth power. Check the Bluetooth service and adapter."
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Power profile"; color: "#cbd5df"; font.pixelSize: 10; Layout.fillWidth: true }
                    ComboBox {
                        id: powerProfile
                        model: ["power-saver", "balanced", "performance"]
                        enabled: !!toolsView.detected.powerprofilesctl
                        currentIndex: Math.max(0, model.indexOf(toolsView.detected.powerProfile || "balanced"))
                        onActivated: {
                            const ok = SystemBridge.setPowerProfile(currentText)
                            toolsView.refreshReport()
                            if (!ok) toolsView.report = "Could not change the power profile. The selected profile may not be supported."
                        }
                    }
                }
                Label {
                    Layout.fillWidth: true
                    text: "Controls use installed Linux command-line service clients. Unsupported controls stay disabled; changes may be limited by the active desktop session or hardware."
                    color: "#8493a2"; font.pixelSize: 9; wrapMode: Text.WordWrap
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: audioControls.implicitHeight + 22
            visible: toolsView.appName === "Control Center"
            radius: 10
            color: "#1a2531"
            border.color: "#344555"
            ColumnLayout {
                id: audioControls
                anchors.fill: parent
                anchors.margins: 11
                spacing: 7
                Label { text: "Audio and display"; color: "#e4eaf0"; font.pixelSize: 11; font.weight: Font.DemiBold }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Output volume"; color: "#cbd5df"; font.pixelSize: 10; Layout.preferredWidth: 100 }
                    Slider {
                        id: volumeSlider
                        Layout.fillWidth: true
                        from: 0; to: 100
                        value: Math.max(0, Math.min(100, Number(toolsView.audio.volumePercent || 0)))
                        enabled: !!toolsView.audio.available && Number(toolsView.audio.volumePercent) >= 0
                        onPressedChanged: if (!pressed) {
                            const ok = SystemBridge.setAudioVolume(Math.round(value))
                            toolsView.audio = SystemBridge.audioStatus()
                            if (!ok) toolsView.packageMessage = "Could not change audio volume. Check PipeWire and session permissions."
                        }
                    }
                    Label { text: Math.round(volumeSlider.value) + "%"; color: "#dce4eb"; font.pixelSize: 10 }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Mute output"; color: "#cbd5df"; font.pixelSize: 10; Layout.fillWidth: true }
                    Switch {
                        checked: !!toolsView.audio.muted
                        enabled: !!toolsView.audio.available
                        onToggled: {
                            const ok = SystemBridge.setAudioMuted(checked)
                            toolsView.audio = SystemBridge.audioStatus()
                            if (!ok) toolsView.packageMessage = "Could not change mute state."
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Screen brightness"; color: "#cbd5df"; font.pixelSize: 10; Layout.preferredWidth: 100 }
                    Slider {
                        id: brightnessSlider
                        Layout.fillWidth: true
                        from: 1; to: 100
                        value: Math.max(1, Math.min(100, Number(toolsView.brightness.percent || 1)))
                        enabled: !!toolsView.brightness.available && Number(toolsView.brightness.percent) >= 0
                        onPressedChanged: if (!pressed) {
                            const ok = SystemBridge.setBrightnessPercent(Math.round(value))
                            toolsView.brightness = SystemBridge.brightnessStatus()
                            if (!ok) toolsView.packageMessage = "Could not change brightness. Check backlight permissions and device support."
                        }
                    }
                    Label { text: Math.round(brightnessSlider.value) + "%"; color: "#dce4eb"; font.pixelSize: 10 }
                }
                Label {
                    Layout.fillWidth: true
                    text: "Audio uses the default PipeWire sink. Brightness uses the detected backlight device. Controls remain unavailable when the required service or permission is missing."
                    color: "#8493a2"; font.pixelSize: 9; wrapMode: Text.WordWrap
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: hardwareColumn.implicitHeight + 22
            visible: toolsView.appName === "Performance" || toolsView.appName === "Gaming"
            radius: 10
            color: "#1a2531"
            border.color: "#344555"
            ColumnLayout {
                id: hardwareColumn
                anchors.fill: parent
                anchors.margins: 11
                spacing: 6
                Label {
                    text: toolsView.appName === "Performance" ? "Graphics devices" : "Controller devices"
                    color: "#e4eaf0"; font.pixelSize: 11; font.weight: Font.DemiBold
                }
                TextArea {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 72
                    readOnly: true
                    wrapMode: TextEdit.Wrap
                    color: "#cbd5df"
                    text: toolsView.appName === "Performance" ? SystemBridge.gpuInventory() : SystemBridge.controllerInventory()
                    background: Rectangle { color: "#111923"; radius: 6 }
                }
            }
        }

        Label {
            text: toolsView.appName === "Performance" ? "Live resource overview (refreshes every second)" :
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
                    Layout.fillWidth: true; Layout.preferredHeight: 270
                    visible: toolsView.appName === "App Store"
                    radius: 9; color: "#1a2531"; border.color: "#293746"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 10; spacing: 6
                        Label { text: "Flatpak catalog"; color: "#dce4eb"; font.pixelSize: 11; font.weight: Font.DemiBold }
                        RowLayout {
                            Layout.fillWidth: true
                            TextField { Layout.fillWidth: true; placeholderText: "Search configured remotes"; text: toolsView.packageQuery; onTextChanged: toolsView.packageQuery = text }
                            Button { text: "Search"; enabled: !toolsView.packageBusy && !!toolsView.detected.flatpak; onClicked: { toolsView.packageResults = ""; toolsView.packageBusy = SystemBridge.searchFlatpak(toolsView.packageQuery); if (!toolsView.packageBusy) toolsView.packageMessage = "Enter at least two characters or wait for the current operation." } }
                        }
                        TextArea { Layout.fillWidth: true; Layout.fillHeight: true; readOnly: true; text: toolsView.packageResults.length ? toolsView.packageResults : toolsView.report; placeholderText: "Search results and installed applications"; wrapMode: TextEdit.Wrap; color: "#cbd5df" }
                        TextField { Layout.fillWidth: true; placeholderText: "Application ID (org.example.App)"; text: toolsView.packageAppId; onTextChanged: toolsView.packageAppId = text }
                        RowLayout {
                            Button { text: "Install"; enabled: !toolsView.packageBusy && toolsView.packageAppId.length > 0; onClicked: { packageDialog.action = "install"; packageDialog.open() } }
                            Button { text: "Update"; enabled: !toolsView.packageBusy && toolsView.packageAppId.length > 0; onClicked: { packageDialog.action = "update"; packageDialog.open() } }
                            Button { text: "Remove"; enabled: !toolsView.packageBusy && toolsView.packageAppId.length > 0; onClicked: { packageDialog.action = "uninstall"; packageDialog.open() } }
                        }
                        Label { Layout.fillWidth: true; text: toolsView.packageMessage; color: "#d5b98e"; font.pixelSize: 9; wrapMode: Text.WordWrap }
                        Label { Layout.fillWidth: true; text: "Only existing user remotes are used. Nexaris does not add repositories automatically."; color: "#8493a2"; font.pixelSize: 9; wrapMode: Text.WordWrap }
                    }
                }
                Dialog {
                    id: packageDialog; property string action: "install"; title: "Confirm " + action; modal: true
                    standardButtons: Dialog.Yes | Dialog.No
                    Label { width: 300; text: "Confirm Flatpak " + packageDialog.action + " for " + toolsView.packageAppId + " in your user account?"; wrapMode: Text.WordWrap }
                    onAccepted: {
                        let started = false
                        if (action === "install") started = SystemBridge.installFlatpak(toolsView.packageAppId)
                        else if (action === "update") started = SystemBridge.updateFlatpak(toolsView.packageAppId)
                        else started = SystemBridge.uninstallFlatpak(toolsView.packageAppId)
                        toolsView.packageBusy = started
                        toolsView.packageMessage = started ? "Operation started..." : "Could not start; check the ID, Flatpak availability, or running operation."
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(130, processText.implicitHeight + 48)
                    visible: toolsView.appName === "Performance"
                    radius: 9; color: "#1a2531"; border.color: "#293746"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 12; spacing: 7
                        Label { text: "Top processes by CPU"; color: "#dce4eb"; font.pixelSize: 11; font.weight: Font.DemiBold }
                        Label { id: processText; Layout.fillWidth: true; text: toolsView.report.length ? toolsView.report : "No process data available."; color: "#93a1af"; font.pixelSize: 10; font.family: "monospace"; wrapMode: Text.NoWrap }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(130, gamingText.implicitHeight + 48)
                    visible: toolsView.appName === "Gaming"
                    radius: 9; color: "#1a2531"; border.color: "#293746"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 12; spacing: 7
                        Label { text: "Steam library"; color: "#dce4eb"; font.pixelSize: 11; font.weight: Font.DemiBold }
                        Label { id: gamingText; Layout.fillWidth: true; text: toolsView.report.length ? toolsView.report : "No Steam library information available."; color: "#93a1af"; font.pixelSize: 10; wrapMode: Text.Wrap }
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
                            text: toolsView.appName === "App Store" ? "Flatpak search and confirmed user-level install, update, and removal are available for configured remotes. Native package support, publisher details, permissions, and rollback are not implemented yet." :
                                  toolsView.appName === "Recovery" ? "This first pass checks Snapper snapshots. Backup scheduling, restore, boot repair, and recovery media are not wired yet." :
                                  toolsView.appName === "Security" ? "Firewall reporting is read-only. Policy editing, Flatpak permission management, and encryption setup are not wired yet." :
                                  toolsView.appName === "Gaming" ? "Steam library game discovery is read-only. Controller configuration, Proton metadata, per-game profiles, and overlay remain future work." :
                                  toolsView.appName === "Control Center" ? "Service detection only. Hardware controls will be enabled after safe D-Bus/service adapters and device testing are added." :
                                  "CPU, memory, home-volume metrics, and a read-only top-process list are available. GPU/thermal/network views, startup management, cleanup previews, and reversible Game Mode are not yet wired."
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
