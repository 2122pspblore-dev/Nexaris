import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: settings
    property string selectedSection: "Personalization"
    property string accent: "#d18a45"
    property bool reduceMotion: false
    property var detected: SystemBridge.integrations()
    property var audio: SystemBridge.audioStatus()
    property var brightness: SystemBridge.brightnessStatus()
    property string statusMessage: ""

    function refresh() {
        detected = SystemBridge.integrations()
        audio = SystemBridge.audioStatus()
        brightness = SystemBridge.brightnessStatus()
    }
    function actionForSection() {
        switch (selectedSection) {
        case "Personalization": return "appearance"
        case "Display": return "display"
        case "Sound": return "sound"
        case "Network": return "network"
        case "Bluetooth": return "bluetooth"
        case "Power": return "power"
        case "Accessibility": return "accessibility"
        case "Notifications": return "notifications"
        case "Privacy & Security": return "firewall"
        case "Keyboard & Mouse": return "keyboard"
        case "Updates": return "updates"
        default: return ""
        }
    }
    function sectionDescription() {
        switch (selectedSection) {
        case "Personalization": return "Choose the desktop look, accent color, and motion preferences."
        case "Display": return "Manage screen resolution, refresh rate, orientation, and brightness."
        case "Sound": return "Adjust output volume and open the full audio mixer."
        case "Network": return "Check network interfaces and manage Wi-Fi connections."
        case "Bluetooth": return "Check Bluetooth power and open device pairing controls."
        case "Power": return "Choose a system power profile and open power-management settings."
        case "Accessibility": return "Open accessibility tools for keyboard, visual, and input assistance."
        case "Notifications": return "Configure desktop notification behavior."
        case "Privacy & Security": return "Review firewall status and the security tools available on this system."
        case "Keyboard & Mouse": return "Configure keyboard layouts, pointer behavior, and input devices."
        case "Updates": return "Check for Nexaris updates and review the update helper status."
        default: return "System version and hardware information."
        }
    }
    function statusForSection() {
        switch (selectedSection) {
        case "Network": return SystemBridge.networkStatus()
        case "Sound": return audio.available ? "Default output: " + Math.round(audio.volumePercent) + "% volume" : "PipeWire audio controls were not detected."
        case "Bluetooth": return detected.bluetoothctl ? (detected.bluetoothPowered ? "Bluetooth radio is on." : "Bluetooth radio is off.") : "bluetoothctl was not detected."
        case "Power": return "Current profile: " + (detected.powerProfile || "unavailable")
        case "Privacy & Security": return SystemBridge.firewallStatus()
        case "Updates": return "Nexaris update checker is available through the Update Center."
        case "About": return SystemBridge.systemInformation()
        default: return ""
        }
    }
    function openSectionSettings() {
        const action = actionForSection()
        if (!action.length) return
        const ok = SystemBridge.launchDesktopTool(action)
        statusMessage = ok ? "Opened " + selectedSection + " settings." : "The required system settings utility is not installed or could not be started."
    }

    Rectangle { anchors.fill: parent; color: "#111923" }
    RowLayout {
        anchors.fill: parent; anchors.margins: 14; spacing: 13
        Rectangle {
            Layout.preferredWidth: 184; Layout.fillHeight: true
            radius: 15; color: "#1a2531"; border.color: "#293746"
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 10; spacing: 4
                Label { text: "NEXARIS SETTINGS"; color: "#91a0ae"; font.pixelSize: 9; font.bold: true; Layout.bottomMargin: 8 }
                Repeater {
                    model: ["Personalization", "Display", "Sound", "Network", "Bluetooth", "Power", "Accessibility", "Notifications", "Privacy & Security", "Keyboard & Mouse", "Updates", "About"]
                    delegate: Button {
                        Layout.fillWidth: true
                        text: modelData; flat: true
                        highlighted: settings.selectedSection === modelData
                        onClicked: {
                            settings.selectedSection = modelData
                            settings.statusMessage = ""
                            settings.refresh()
                        }
                    }
                }
                Item { Layout.fillHeight: true }
                Label { text: "Nexaris · Alpha 0.2 preview"; color: "#718091"; font.pixelSize: 9 }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 11
            Label { text: settings.selectedSection; color: "#f0f3f6"; font.pixelSize: 22; font.weight: Font.DemiBold }
            Label { Layout.fillWidth: true; text: settings.sectionDescription(); color: "#96a4b2"; font.pixelSize: 11; wrapMode: Text.WordWrap }
            ScrollView {
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                ColumnLayout {
                    width: parent.width; spacing: 10
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: accentColumn.implicitHeight + 26
                        visible: settings.selectedSection === "Personalization"
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            id: accentColumn
                            anchors.fill: parent; anchors.margins: 14; spacing: 9
                            Label { text: "Accent color preview"; color: "#e7edf3"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            RowLayout {
                                Repeater {
                                    model: ["#d18a45", "#80aeca", "#8fb99b", "#b69bd3", "#d68c96", "#d7c36f"]
                                    delegate: Rectangle {
                                        required property string modelData
                                        width: 29; height: 29; radius: 15
                                        color: modelData
                                        border.width: settings.accent === modelData ? 3 : 1
                                        border.color: "#ffffff"
                                        MouseArea { anchors.fill: parent; onClicked: settings.accent = modelData }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Label { text: "Reduce motion"; color: "#e7edf3"; font.pixelSize: 11 }
                                    Label { text: "Session preference for calmer transitions."; color: "#8d9baa"; font.pixelSize: 9 }
                                }
                                Switch { checked: settings.reduceMotion; onToggled: settings.reduceMotion = checked }
                            }
                            Label { text: "Theme and wallpaper are managed by the platform appearance panel."; color: "#8d9baa"; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: displayColumn.implicitHeight + 24
                        visible: settings.selectedSection === "Display"
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            id: displayColumn
                            anchors.fill: parent; anchors.margins: 14; spacing: 8
                            Label { text: "Screen brightness"; color: "#e7edf3"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            RowLayout {
                                Label { text: "Brightness"; color: "#aab6c3"; font.pixelSize: 10; Layout.fillWidth: true }
                                Label { text: settings.brightness.available ? Math.round(settings.brightness.percent) + "%" : "Not supported"; color: "#dce4eb"; font.pixelSize: 10 }
                            }
                            Slider {
                                Layout.fillWidth: true; from: 1; to: 100
                                value: Math.max(1, Math.min(100, Number(settings.brightness.percent || 1)))
                                enabled: !!settings.brightness.available && Number(settings.brightness.percent) >= 0
                                onPressedChanged: if (!pressed) {
                                    const ok = SystemBridge.setBrightnessPercent(Math.round(value))
                                    settings.refresh()
                                    settings.statusMessage = ok ? "Brightness changed." : "Could not change brightness."
                                }
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: soundColumn.implicitHeight + 24
                        visible: settings.selectedSection === "Sound"
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            id: soundColumn
                            anchors.fill: parent; anchors.margins: 14; spacing: 8
                            Label { text: "Output volume"; color: "#e7edf3"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            Slider {
                                Layout.fillWidth: true; from: 0; to: 100
                                value: Math.max(0, Math.min(100, Number(settings.audio.volumePercent || 0)))
                                enabled: !!settings.audio.available && Number(settings.audio.volumePercent) >= 0
                                onPressedChanged: if (!pressed) {
                                    const ok = SystemBridge.setAudioVolume(Math.round(value))
                                    settings.audio = SystemBridge.audioStatus()
                                    settings.statusMessage = ok ? "Volume changed." : "Could not change volume."
                                }
                            }
                            RowLayout {
                                Label { text: "Mute output"; color: "#cbd5df"; font.pixelSize: 10; Layout.fillWidth: true }
                                Switch {
                                    checked: !!settings.audio.muted; enabled: !!settings.audio.available
                                    onToggled: {
                                        const ok = SystemBridge.setAudioMuted(checked)
                                        settings.audio = SystemBridge.audioStatus()
                                        settings.statusMessage = ok ? "" : "Could not change mute state."
                                    }
                                }
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: networkColumn.implicitHeight + 24
                        visible: settings.selectedSection === "Network"
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            id: networkColumn
                            anchors.fill: parent; anchors.margins: 14; spacing: 8
                            RowLayout {
                                Label { text: "Wi-Fi radio"; color: "#e7edf3"; font.pixelSize: 11; Layout.fillWidth: true }
                                Switch {
                                    checked: !!settings.detected.wifiEnabled; enabled: !!settings.detected.nmcli
                                    onToggled: {
                                        const ok = SystemBridge.setWifiEnabled(checked)
                                        settings.refresh()
                                        settings.statusMessage = ok ? "" : "Could not change Wi-Fi state."
                                    }
                                }
                            }
                            Label { text: SystemBridge.networkStatus(); color: "#aab7c5"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: bluetoothColumn.implicitHeight + 24
                        visible: settings.selectedSection === "Bluetooth"
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            id: bluetoothColumn
                            anchors.fill: parent; anchors.margins: 14; spacing: 8
                            RowLayout {
                                Label { text: "Bluetooth radio"; color: "#e7edf3"; font.pixelSize: 11; Layout.fillWidth: true }
                                Switch {
                                    checked: !!settings.detected.bluetoothPowered; enabled: !!settings.detected.bluetoothctl
                                    onToggled: {
                                        const ok = SystemBridge.setBluetoothEnabled(checked)
                                        settings.refresh()
                                        settings.statusMessage = ok ? "" : "Could not change Bluetooth state."
                                    }
                                }
                            }
                            Label { text: settings.detected.bluetoothctl ? "Bluetooth command interface detected." : "Bluetooth command interface not detected."; color: "#aab7c5"; font.pixelSize: 10 }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: powerColumn.implicitHeight + 24
                        visible: settings.selectedSection === "Power"
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            id: powerColumn
                            anchors.fill: parent; anchors.margins: 14; spacing: 8
                            Label { text: "Power profile"; color: "#e7edf3"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            ComboBox {
                                Layout.fillWidth: true
                                model: ["power-saver", "balanced", "performance"]
                                enabled: !!settings.detected.powerprofilesctl
                                currentIndex: Math.max(0, model.indexOf(settings.detected.powerProfile || "balanced"))
                                onActivated: {
                                    const ok = SystemBridge.setPowerProfile(currentText)
                                    settings.refresh()
                                    settings.statusMessage = ok ? "Power profile updated." : "Power profile change failed."
                                }
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 118
                        visible: ["Accessibility", "Notifications", "Privacy & Security", "Keyboard & Mouse", "Updates"].indexOf(settings.selectedSection) >= 0
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 14; spacing: 7
                            Label { text: "System integration"; color: "#e7edf3"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            Label {
                                Layout.fillWidth: true
                                text: settings.selectedSection === "Privacy & Security" ? "The firewall report is read-only. Policy editing is not enabled in this preview." :
                                      settings.selectedSection === "Updates" ? "The Nexaris update checker runs through the existing update helper." :
                                      "This opens the matching platform control module when it is installed."
                                color: "#9aa8b6"; font.pixelSize: 10; wrapMode: Text.WordWrap
                            }
                            Button { text: "Open " + settings.selectedSection; onClicked: settings.openSectionSettings() }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: infoColumn.implicitHeight + 24
                        visible: settings.selectedSection === "About"
                        radius: 13; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            id: infoColumn
                            anchors.fill: parent; anchors.margins: 14; spacing: 7
                            Label { text: "Nexaris"; color: "#f0f3f6"; font.pixelSize: 18; font.weight: Font.DemiBold }
                            Label { text: "Alpha 0.2 development preview"; color: "#d18a45"; font.pixelSize: 11 }
                            Label { Layout.fillWidth: true; text: SystemBridge.systemInformation(); color: "#aab7c5"; font.pixelSize: 10; wrapMode: Text.WordWrap; font.family: "monospace" }
                            Label { text: "A Linux desktop project. No AI components are included."; color: "#8796a5"; font.pixelSize: 9 }
                        }
                    }
                }
            }
            Label {
                Layout.fillWidth: true
                text: settings.statusMessage.length ? settings.statusMessage : settings.statusForSection()
                color: "#d3b88f"; font.pixelSize: 9; wrapMode: Text.WordWrap
            }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Button { visible: !!settings.actionForSection().length; text: "Open system settings"; onClicked: settings.openSectionSettings() }
            }
        }
    }
}
