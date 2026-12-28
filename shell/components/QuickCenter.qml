import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: panel
    signal dismissed()
    width: 352
    height: 446
    property var toggles: [
        { name: "Wi-Fi", glyph: "◉", enabled: true, detail: "Connected" },
        { name: "Bluetooth", glyph: "ᛒ", enabled: true, detail: "On" },
        { name: "Night light", glyph: "☼", enabled: false, detail: "Off" },
        { name: "Do not disturb", glyph: "⊖", enabled: false, detail: "Off" }
    ]

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#f0192029"
        border.color: "#43ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        RowLayout {
            Label { text: "Quick Center"; color: "#f0f3f6"; font.pixelSize: 18; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            ToolButton { text: "×"; onClicked: panel.dismissed() }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 9
            rowSpacing: 9
            Repeater {
                model: panel.toggles
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 67
                    radius: 12
                    color: modelData.enabled ? "#354b5a69" : "#202a3541"
                    border.color: modelData.enabled ? "#40ffffff" : "#20ffffff"
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 9
                        Label { text: modelData.glyph; color: modelData.enabled ? "#e9c39a" : "#9ba8b6"; font.pixelSize: 18 }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Label { text: modelData.name; color: "#edf1f5"; font.pixelSize: 11; elide: Text.ElideRight }
                            Label { text: modelData.enabled ? modelData.detail : "Off"; color: "#9aa6b4"; font.pixelSize: 9 }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            var copy = panel.toggles.slice()
                            copy[index] = Object.assign({}, copy[index], { enabled: !copy[index].enabled, detail: !copy[index].enabled ? "On" : "Off" })
                            panel.toggles = copy
                        }
                    }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: "#27ffffff" }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            RowLayout {
                Label { text: "Brightness"; color: "#cbd3dc"; font.pixelSize: 11 }
                Item { Layout.fillWidth: true }
                Label { text: Math.round(brightness.value) + "%"; color: "#8f9baa"; font.pixelSize: 10 }
            }
            Slider { id: brightness; Layout.fillWidth: true; from: 0; to: 100; value: 72 }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            RowLayout {
                Label { text: "Volume"; color: "#cbd3dc"; font.pixelSize: 11 }
                Item { Layout.fillWidth: true }
                Label { text: Math.round(volume.value) + "%"; color: "#8f9baa"; font.pixelSize: 10 }
            }
            Slider { id: volume; Layout.fillWidth: true; from: 0; to: 100; value: 58 }
        }
        Item { Layout.fillHeight: true }
        RowLayout {
            Label { text: Qt.formatDateTime(new Date(), "dddd, d MMMM"); color: "#a0acb9"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            Label { text: "Nexaris Alpha 0.2"; color: "#788695"; font.pixelSize: 9 }
        }
    }
}
