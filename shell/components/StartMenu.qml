import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: menu
    signal appRequested(string appName)
    signal dismissed()
    width: 390
    height: 540

    property var applications: [
        { name: "Files", category: "Utilities", glyph: "▰", detail: "Browse files and folders" },
        { name: "Browser", category: "Internet", glyph: "◎", detail: "Browse the web" },
        { name: "Settings", category: "System", glyph: "⚙", detail: "Personalize Nexaris" },
        { name: "Gallery", category: "Media", glyph: "▧", detail: "View images" },
        { name: "Calculator", category: "Utilities", glyph: "▦", detail: "Quick calculations" },
        { name: "Terminal", category: "System", glyph: ">_", detail: "Command line" },
        { name: "System Monitor", category: "System", glyph: "⌁", detail: "View system activity" },
        { name: "Music", category: "Media", glyph: "♫", detail: "Your music library" },\n        { name: "Control Center", category: "System", glyph: "☷", detail: "System settings and devices" },\n        { name: "Performance", category: "System", glyph: "⌁", detail: "Live resource monitor" },\n        { name: "App Store", category: "Applications", glyph: "▣", detail: "Installed application inventory" },\n        { name: "Gaming", category: "Games", glyph: "⌖", detail: "Gaming component status" },\n        { name: "Security", category: "System", glyph: "◇", detail: "Firewall and security status" },\n        { name: "Recovery", category: "System", glyph: "↶", detail: "Snapshot and recovery status" }
    ]
    property string query: ""

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#f0192029"
        border.color: "#43ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Label { text: "Applications"; color: "#f1f3f6"; font.pixelSize: 19; font.weight: Font.DemiBold }
                Label { text: "Your workspace"; color: "#929eac"; font.pixelSize: 11 }
            }
            Item { Layout.fillWidth: true }
            ToolButton {
                text: "×"
                onClicked: menu.dismissed()
                contentItem: Label { text: parent.text; color: "#aeb8c5"; font.pixelSize: 20 }
            }
        }

        TextField {
            id: searchField
            Layout.fillWidth: true
            placeholderText: "Search applications"
            text: menu.query
            onTextChanged: menu.query = text
            selectByMouse: true
            color: "#f2f4f7"
            placeholderTextColor: "#8995a4"
            leftPadding: 40
            background: Rectangle {
                radius: 11
                color: "#252f3b"
                border.color: searchField.activeFocus ? "#8b9bab" : "#28ffffff"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "⌕"
                color: "#aeb9c6"
                font.pixelSize: 19
            }
        }

        Label { text: menu.query.length ? "SEARCH RESULTS" : "PINNED"; color: "#8794a3"; font.pixelSize: 10; font.weight: Font.DemiBold; font.letterSpacing: 1.2 }

        GridView {
            id: appGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            cellWidth: 112
            cellHeight: 100
            clip: true
            model: menu.applications.filter(function(app) {
                return app.name.toLowerCase().indexOf(menu.query.toLowerCase()) !== -1
                    || app.category.toLowerCase().indexOf(menu.query.toLowerCase()) !== -1
            })
            delegate: Item {
                width: appGrid.cellWidth
                height: appGrid.cellHeight
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: 12
                    color: appMouse.containsMouse ? "#253d4b5b" : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }
                }
                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    Rectangle {
                        width: 43; height: 43; radius: 13
                        color: "#34435260"
                        border.color: "#25ffffff"
                        anchors.horizontalCenter: parent.horizontalCenter
                        Label { anchors.centerIn: parent; text: modelData.glyph; color: "#e8c49a"; font.pixelSize: 20 }
                    }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.name; color: "#e8edf2"; font.pixelSize: 11 }
                }
                MouseArea {
                    id: appMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: menu.appRequested(modelData.name)
                }
                ToolTip.visible: appMouse.containsMouse
                ToolTip.text: modelData.detail
                ToolTip.delay: 600
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: "#27ffffff" }
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Label { text: "Nexaris"; color: "#edf1f5"; font.pixelSize: 12; font.weight: Font.DemiBold }
                Label { text: "Alpha 0.3 · Local session"; color: "#8592a1"; font.pixelSize: 10 }
            }
            Item { Layout.fillWidth: true }
            ToolButton { text: "Settings"; onClicked: menu.appRequested("Settings") }
            ToolButton { text: "Power"; onClicked: menu.appRequested("Power") }
        }
    }

    onVisibleChanged: if (visible) { query = ""; searchField.text = ""; searchField.forceActiveFocus() }
}
