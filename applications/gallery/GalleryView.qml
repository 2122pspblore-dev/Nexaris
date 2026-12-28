import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel

Item {
    id: gallery
    property url pictureFolder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
    FolderListModel {
        id: pictures
        folder: gallery.pictureFolder
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.gif"]
        showDirs: false
        showFiles: true
        sortField: FolderListModel.Name
    }
    Rectangle { anchors.fill: parent; color: "#111923" }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 14; spacing: 10
        RowLayout {
            Layout.fillWidth: true
            Label { text: "Gallery"; color: "#f0f3f6"; font.pixelSize: 20; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            ToolButton { text: "↻"; onClicked: pictures.folder = gallery.pictureFolder }
        }
        Label { text: pictures.folder.toString().replace("file://", ""); color: "#8e9baa"; font.pixelSize: 10; elide: Text.ElideMiddle; Layout.fillWidth: true }
        GridView {
            id: grid
            Layout.fillWidth: true; Layout.fillHeight: true
            clip: true; cellWidth: 132; cellHeight: 116
            model: pictures
            delegate: Rectangle {
                required property url fileURL
                required property string fileName
                width: 122; height: 106; radius: 9
                color: "#1b2733"; border.color: "#2b3a48"
                Column {
                    anchors.fill: parent; anchors.margins: 7; spacing: 4
                    Image { width: parent.width; height: 69; source: fileURL; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                    Label { width: parent.width; text: fileName; color: "#dce3ea"; font.pixelSize: 9; elide: Text.ElideRight }
                }
                MouseArea { anchors.fill: parent; onDoubleClicked: Qt.openUrlExternally(fileURL) }
            }
            Label {
                anchors.centerIn: parent
                visible: pictures.count === 0
                text: "No pictures found in your Pictures folder"
                color: "#8e9baa"; font.pixelSize: 12
            }
        }
        Label { text: pictures.count + " pictures"; color: "#788797"; font.pixelSize: 10 }
    }
}
