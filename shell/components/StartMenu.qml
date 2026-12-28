import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: menu
    signal appRequested(string appName)
    signal dismissed()
    width: 360
    height: 500

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#ed171c25"
        border.color: "#66ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 15

        TextField {
            Layout.fillWidth: true
            placeholderText: "Search apps and settings"
            color: "#f4f6fa"
            placeholderTextColor: "#aab4c2"
            background: Rectangle { radius: 12; color: "#27ffffff"; border.color: "#44ffffff" }
        }

        Text { text: "FAVORITES"; color: "#9eacbd"; font.pixelSize: 10; font.bold: true }
        GridLayout {
            Layout.fillWidth: true
            columns: 3
            rowSpacing: 12
            columnSpacing: 10
            Repeater {
                model: ["Files", "Browser", "Settings", "Gallery", "Calculator", "Terminal"]
                delegate: Item {
                    Layout.preferredWidth: 94
                    Layout.preferredHeight: 82
                    Column {
                        anchors.centerIn: parent
                        spacing: 7
                        Rectangle {
                            width: 42; height: 42; radius: 13
                            color: "#35ffffff"
                            anchors.horizontalCenter: parent.horizontalCenter
                            Text { anchors.centerIn: parent; text: "✦"; color: "#f2b36d"; font.pixelSize: 20 }
                        }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData; color: "#edf2f8"; font.pixelSize: 11 }
                    }
                    MouseArea { anchors.fill: parent; onClicked: menu.appRequested(modelData) }
                }
            }
        }

        Item { Layout.fillHeight: true }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#33ffffff" }
        RowLayout {
            Layout.fillWidth: true
            Text { text: "Nexaris"; color: "#eef2f7"; font.pixelSize: 13; font.bold: true }
            Item { Layout.fillWidth: true }
            Button {
                text: "Settings"
                onClicked: menu.appRequested("Settings")
            }
            Button {
                text: "Power"
                onClicked: menu.appRequested("Power")
            }
        }
    }
}
