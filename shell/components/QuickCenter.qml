import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: panel
    signal dismissed()
    signal appRequested(string appName)
    width: 352
    height: 326
    property var detected: SystemBridge.integrations()
    property string actionMessage: ""
    property string dateText: Qt.formatDateTime(new Date(), "dddd, d MMMM")
    function refreshState() { detected = SystemBridge.integrations() }
    onVisibleChanged: if (visible) { refreshState(); actionMessage = "" }
    Timer { interval: 30000; running: panel.visible; repeat: true; onTriggered: panel.dateText = Qt.formatDateTime(new Date(), "dddd, d MMMM") }

    Rectangle { anchors.fill: parent; radius: 22; color: "#f0192029"; border.color: "#43ffffff" }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 18; spacing: 12
        RowLayout {
            Label { text: "Quick Center"; color: "#f0f3f6"; font.pixelSize: 18; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            ToolButton { text: "×"; onClicked: panel.dismissed() }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 154
            radius: 12; color: "#1a2531"; border.color: "#293746"
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 7
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Wi-Fi"; color: "#dce4eb"; font.pixelSize: 11; Layout.fillWidth: true }
                    Switch { checked: !!panel.detected.wifiEnabled; enabled: !!panel.detected.nmcli; onToggled: { const ok = SystemBridge.setWifiEnabled(checked); panel.refreshState(); panel.actionMessage = ok ? "" : "Wi-Fi change failed. Check NetworkManager." } }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Bluetooth"; color: "#dce4eb"; font.pixelSize: 11; Layout.fillWidth: true }
                    Switch { checked: !!panel.detected.bluetoothPowered; enabled: !!panel.detected.bluetoothctl; onToggled: { const ok = SystemBridge.setBluetoothEnabled(checked); panel.refreshState(); panel.actionMessage = ok ? "" : "Bluetooth change failed. Check the adapter and service." } }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Power profile"; color: "#dce4eb"; font.pixelSize: 11; Layout.fillWidth: true }
                    ComboBox { model: ["power-saver", "balanced", "performance"]; enabled: !!panel.detected.powerprofilesctl; currentIndex: Math.max(0, model.indexOf(panel.detected.powerProfile || "balanced")); onActivated: { const ok = SystemBridge.setPowerProfile(currentText); panel.refreshState(); panel.actionMessage = ok ? "" : "Power profile change failed or is unsupported." } }
                }
            }
        }
        Label { Layout.fillWidth: true; text: panel.actionMessage; color: "#d5b98e"; font.pixelSize: 9; wrapMode: Text.WordWrap }
        Button { Layout.fillWidth: true; text: "Open Control Center"; onClicked: panel.appRequested("Control Center") }
        Item { Layout.fillHeight: true }
        RowLayout {
            Label { text: panel.dateText; color: "#a0acb9"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            Label { text: "Nexaris Alpha 0.4"; color: "#788695"; font.pixelSize: 9 }
        }
    }
}
