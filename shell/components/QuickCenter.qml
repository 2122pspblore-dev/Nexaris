import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: panel
    signal dismissed()
    signal appRequested(string appName)
    width: 390
    height: 590
    property var detected: SystemBridge.integrations()
    property var audio: SystemBridge.audioStatus()
    property var brightness: SystemBridge.brightnessStatus()
    property string actionMessage: ""
    property string dateText: Qt.formatDateTime(new Date(), "dddd, d MMMM")
    property string timeText: Qt.formatTime(new Date(), "h:mm")
    function refreshState() {
        detected = SystemBridge.integrations()
        audio = SystemBridge.audioStatus()
        brightness = SystemBridge.brightnessStatus()
    }
    onVisibleChanged: {
        if (visible) {
            refreshState()
            actionMessage = ""
        }
    }
    Timer {
        interval: 5000; running: panel.visible; repeat: true
        onTriggered: {
            panel.dateText = Qt.formatDateTime(new Date(), "dddd, d MMMM")
            panel.timeText = Qt.formatTime(new Date(), "h:mm")
            panel.refreshState()
        }
    }
    Rectangle { anchors.fill: parent; radius: 28; color: "#f018202b"; border.color: "#50ffffff" }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 18; spacing: 12
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Label { text: panel.timeText; color: "#f4f6f8"; font.pixelSize: 32; font.weight: Font.DemiBold }
                Label { text: panel.dateText; color: "#aab7c5"; font.pixelSize: 11 }
            }
            Item { Layout.fillWidth: true }
            ToolButton { text: "×"; font.pixelSize: 22; onClicked: panel.dismissed() }
        }
        GridLayout {
            Layout.fillWidth: true; columns: 2; columnSpacing: 10; rowSpacing: 10
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 104
                radius: 18; color: panel.detected.wifiEnabled ? "#334b68" : "#27313e"; border.color: "#50ffffff"
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 5
                    RowLayout {
                        Layout.fillWidth: true
                        Label { text: "◉"; color: "#ffffff"; font.pixelSize: 20 }
                        Item { Layout.fillWidth: true }
                        Switch {
                            checked: !!panel.detected.wifiEnabled; enabled: !!panel.detected.nmcli
                            onToggled: {
                                const ok = SystemBridge.setWifiEnabled(checked)
                                panel.refreshState()
                                panel.actionMessage = ok ? "" : "Wi-Fi change failed. Check NetworkManager."
                            }
                        }
                    }
                    Label { text: "Internet"; color: "#f3f6f8"; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Label {
                        text: !panel.detected.nmcli ? "Network service unavailable" : panel.detected.wifiEnabled ? "Wi-Fi is on" : "Wi-Fi is off"
                        color: "#c7d2dd"; font.pixelSize: 9; elide: Text.ElideRight
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 104
                radius: 18; color: panel.detected.bluetoothPowered ? "#334b68" : "#27313e"; border.color: "#50ffffff"
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 5
                    RowLayout {
                        Layout.fillWidth: true
                        Label { text: "ᛒ"; color: "#ffffff"; font.pixelSize: 20 }
                        Item { Layout.fillWidth: true }
                        Switch {
                            checked: !!panel.detected.bluetoothPowered; enabled: !!panel.detected.bluetoothctl
                            onToggled: {
                                const ok = SystemBridge.setBluetoothEnabled(checked)
                                panel.refreshState()
                                panel.actionMessage = ok ? "" : "Bluetooth change failed. Check the adapter and service."
                            }
                        }
                    }
                    Label { text: "Bluetooth"; color: "#f3f6f8"; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Label {
                        text: !panel.detected.bluetoothctl ? "Bluetooth service unavailable" : panel.detected.bluetoothPowered ? "Bluetooth is on" : "Bluetooth is off"
                        color: "#c7d2dd"; font.pixelSize: 9; elide: Text.ElideRight
                    }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 76
            radius: 17; color: "#252f3c"; border.color: "#3b4b5d"
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 11; spacing: 4
                RowLayout {
                    Label { text: "Power mode"; color: "#eef2f6"; font.pixelSize: 11; font.weight: Font.DemiBold }
                    Item { Layout.fillWidth: true }
                    ComboBox {
                        model: ["power-saver", "balanced", "performance"]
                        enabled: !!panel.detected.powerprofilesctl
                        currentIndex: Math.max(0, model.indexOf(panel.detected.powerProfile || "balanced"))
                        onActivated: {
                            const ok = SystemBridge.setPowerProfile(currentText)
                            panel.refreshState()
                            panel.actionMessage = ok ? "" : "Power profile change failed or is unsupported."
                        }
                    }
                }
                Label { text: "Choose battery saving or performance mode"; color: "#9eacba"; font.pixelSize: 9 }
            }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 86
            radius: 17; color: "#252f3c"; border.color: "#3b4b5d"
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 4
                RowLayout {
                    Label { text: "☀  Brightness"; color: "#edf2f6"; font.pixelSize: 11; Layout.fillWidth: true }
                    Label { text: panel.brightness.available ? Math.round(panel.brightness.percent) + "%" : "Unavailable"; color: "#aab8c6"; font.pixelSize: 10 }
                }
                Slider {
                    Layout.fillWidth: true; from: 1; to: 100
                    value: Math.max(1, Math.min(100, Number(panel.brightness.percent || 1)))
                    enabled: !!panel.brightness.available && Number(panel.brightness.percent) >= 0
                    onPressedChanged: if (!pressed) {
                        const ok = SystemBridge.setBrightnessPercent(Math.round(value))
                        panel.refreshState()
                        panel.actionMessage = ok ? "" : "Brightness change failed or is unsupported."
                    }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 86
            radius: 17; color: "#252f3c"; border.color: "#3b4b5d"
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 4
                RowLayout {
                    Label { text: "♫  Volume"; color: "#edf2f6"; font.pixelSize: 11; Layout.fillWidth: true }
                    Label { text: panel.audio.available ? Math.round(panel.audio.volumePercent) + "%" : "Unavailable"; color: "#aab8c6"; font.pixelSize: 10 }
                }
                Slider {
                    Layout.fillWidth: true; from: 0; to: 100
                    value: Math.max(0, Math.min(100, Number(panel.audio.volumePercent || 0)))
                    enabled: !!panel.audio.available && Number(panel.audio.volumePercent) >= 0
                    onPressedChanged: if (!pressed) {
                        const ok = SystemBridge.setAudioVolume(Math.round(value))
                        panel.audio = SystemBridge.audioStatus()
                        panel.actionMessage = ok ? "" : "Volume change failed or is unsupported."
                    }
                }
            }
        }
        GridLayout {
            Layout.fillWidth: true; columns: 2; columnSpacing: 8
            Button {
                Layout.fillWidth: true; text: "Display settings"
                onClicked: {
                    const ok = SystemBridge.launchDesktopTool("display")
                    panel.actionMessage = ok ? "Display settings opened." : "Display settings are unavailable."
                }
            }
            Button {
                Layout.fillWidth: true; text: "Sound settings"
                onClicked: {
                    const ok = SystemBridge.launchDesktopTool("sound")
                    panel.actionMessage = ok ? "Sound settings opened." : "Sound settings are unavailable."
                }
            }
        }
        Label { Layout.fillWidth: true; text: panel.actionMessage; color: "#d7ba91"; font.pixelSize: 9; wrapMode: Text.WordWrap }
        RowLayout {
            Layout.fillWidth: true
            Label { text: "Nexaris"; color: "#8795a4"; font.pixelSize: 9 }
            Item { Layout.fillWidth: true }
            Button { text: "Settings"; onClicked: panel.appRequested("Settings") }
        }
    }
}
