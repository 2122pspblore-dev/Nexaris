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
        color: "#df1b222c"
        border.color: "#35ffffff"
    }

    Row {
        anchors.centerIn: parent
        spacing: 15
        Label { text: "◆"; color: "#d8b28b"; font.pixelSize: 11 }
        Label { text: "Nexaris"; color: "#e7ebf0"; font.pixelSize: 11; font.weight: Font.DemiBold }
        Rectangle { width: 1; height: 17; color: "#45ffffff"; anchors.verticalCenter: parent.verticalCenter }
        Label { text: "◉"; color: "#c5d0dc"; font.pixelSize: 12 }
        Label { text: "⌁"; color: "#c5d0dc"; font.pixelSize: 13 }
        Label { text: "◐"; color: "#c5d0dc"; font.pixelSize: 12 }
        Label { text: Qt.formatDateTime(new Date(), "ddd, d MMM  ·  h:mm AP"); color: "#e1e6ec"; font.pixelSize: 10 }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: control.quickCenterRequested()
        cursorShape: Qt.PointingHandCursor
    }
}
