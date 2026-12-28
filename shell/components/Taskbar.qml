import QtQuick
import QtQuick.Controls

Item {
    id: bar
    property var apps: []
    signal startRequested()
    signal appRequested(string appName)
    width: 430
    height: 62

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#df151b24"
        border.color: "#55ffffff"
    }

    Row {
        anchors.centerIn: parent
        spacing: 12
        Rectangle {
            width: 42; height: 42; radius: 14
            color: "#e7edf5"
            Text { anchors.centerIn: parent; text: "N"; color: "#27364a"; font.pixelSize: 21; font.bold: true }
            MouseArea { anchors.fill: parent; onClicked: bar.startRequested() }
        }
        Repeater {
            model: bar.apps
            delegate: Rectangle {
                width: 42; height: 42; radius: 13
                color: "#36ffffff"
                Text { anchors.centerIn: parent; text: modelData.glyph; color: modelData.color; font.pixelSize: 22 }
                MouseArea { anchors.fill: parent; onClicked: bar.appRequested(modelData.name) }
            }
        }
    }
}
