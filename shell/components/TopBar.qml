import QtQuick
import QtQuick.Controls

Item {
    id: control
    signal quickCenterRequested()
    width: 390
    height: 42

    Rectangle {
        anchors.fill: parent
        radius: 21
        color: "#d91d2632"
        border.color: "#55ffffff"
        Row {
            anchors.centerIn: parent
            spacing: 17
            Repeater {
                model: ["●", "◉", "◌", "⌁"]
                delegate: Text { text: modelData; color: "#dce8f5"; font.pixelSize: 14 }
            }
            Rectangle { width: 1; height: 18; color: "#607080" }
            Text { text: Qt.formatDateTime(new Date(), "ddd, d MMM"); color: "#e5ebf3"; font.pixelSize: 11 }
            Text { text: "⌄"; color: "#e5ebf3"; font.pixelSize: 13 }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: control.quickCenterRequested()
        }
    }
}
