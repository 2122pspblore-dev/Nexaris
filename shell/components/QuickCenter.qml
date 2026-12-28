import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: panel
    signal dismissed()
    width: 340
    height: 410

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#ed171c25"
        border.color: "#66ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14
        RowLayout {
            Text { text: "Quick Center"; color: "#f2f5f9"; font.pixelSize: 18; font.bold: true }
            Item { Layout.fillWidth: true }
            Button { text: "×"; onClicked: panel.dismissed() }
        }
        GridLayout {
            columns: 2
            Layout.fillWidth: true
            columnSpacing: 10
            rowSpacing: 10
            Repeater {
                model: ["Wi-Fi", "Bluetooth", "Night light", "Do not disturb"]
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 66
                    radius: 13
                    color: "#35ffffff"
                    border.color: "#25ffffff"
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        Text { text: "●"; color: "#f0b36d"; font.pixelSize: 12 }
                        Text { text: modelData; color: "#edf2f8"; font.pixelSize: 12 }
                    }
                }
            }
        }
        Text { text: "BRIGHTNESS"; color: "#aab6c5"; font.pixelSize: 10 }
        Slider { Layout.fillWidth: true; from: 0; to: 100; value: 72 }
        Text { text: "VOLUME"; color: "#aab6c5"; font.pixelSize: 10 }
        Slider { Layout.fillWidth: true; from: 0; to: 100; value: 58 }
        Item { Layout.fillHeight: true }
        Text { text: "Nexaris Alpha 0.1"; color: "#8e9bab"; font.pixelSize: 10 }
    }
}
