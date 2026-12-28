import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: window
    property string appName: "Application"
    signal closed()
    width: 650
    height: 430

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#f0181d26"
        border.color: "#77ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        Rectangle {
            Layout.fillWidth: true
            height: 48
            color: "#22101820"
            radius: 18
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 12
                Text { text: window.appName; color: "#f4f6fa"; font.pixelSize: 14; font.bold: true }
                Item { Layout.fillWidth: true }
                Button { text: "—" }
                Button { text: "□" }
                Button { text: "×"; onClicked: window.closed() }
            }
        }
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Text {
                anchors.centerIn: parent
                text: window.appName + "\n\nNexaris application prototype"
                color: "#e8edf4"
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 18
            }
        }
    }
}
