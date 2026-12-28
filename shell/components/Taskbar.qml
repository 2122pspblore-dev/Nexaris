import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: bar
    property var apps: []
    property string activeApp: ""
    signal startRequested()
    signal appRequested(string appName)
    width: Math.min(620, Math.max(430, content.implicitWidth + 34))
    height: 68

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: "#e91b2028"
        border.color: "#35ffffff"
        Rectangle {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * 0.72
            height: 1
            color: "#24ffffff"
        }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 9

        ToolButton {
            width: 46
            height: 46
            onClicked: bar.startRequested()
            background: Rectangle {
                radius: 14
                color: parent.hovered ? "#354b596d" : "#263b4a5e"
                border.color: "#30ffffff"
            }
            contentItem: Text {
                text: "N"
                color: "#f2f4f7"
                font.pixelSize: 22
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Rectangle { width: 1; height: 30; color: "#35ffffff"; anchors.verticalCenter: parent.verticalCenter }

        Repeater {
            model: bar.apps
            delegate: ToolButton {
                width: 46
                height: 46
                onClicked: bar.appRequested(modelData.name)
                background: Rectangle {
                    radius: 14
                    color: bar.activeApp === modelData.name ? "#46536372" : (parent.hovered ? "#283d4a5b" : "transparent")
                    border.color: bar.activeApp === modelData.name ? "#45ffffff" : "transparent"
                }
                contentItem: Text {
                    text: modelData.glyph
                    color: modelData.color
                    font.pixelSize: 21
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 4
                    height: 4
                    radius: 2
                    color: "#e6b47b"
                    visible: bar.activeApp === modelData.name
                }
                ToolTip.visible: hovered
                ToolTip.text: modelData.name
                ToolTip.delay: 550
            }
        }
    }
}
