import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel

Item {
    id: files
    property url currentFolder: StandardPaths.writableLocation(StandardPaths.HomeLocation)
    property string searchQuery: ""

    FolderListModel {
        id: directoryModel
        folder: files.currentFolder
        showDirsFirst: true
        showDotAndDotDot: false
        showFiles: true
        showDirs: true
        sortField: FolderListModel.Name
        sortReversed: false
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            ToolButton {
                text: "↑"
                enabled: directoryModel.folder.toString() !== "file:///"
                onClicked: {
                    var path = directoryModel.folder.toString().replace(/\/$/, "")
                    var parentPath = path.substring(0, path.lastIndexOf("/"))
                    files.currentFolder = parentPath.length ? parentPath + "/" : "file:///"
                }
                ToolTip.text: "Parent folder"
                ToolTip.visible: hovered
            }
            TextField {
                id: location
                Layout.fillWidth: true
                text: directoryModel.folder.toString().replace("file://", "")
                selectByMouse: true
                onAccepted: {
                    var candidate = text.startsWith("file://") ? text : "file://" + (text.startsWith("/") ? "" : "/") + text
                    files.currentFolder = candidate.endsWith("/") ? candidate : candidate + "/"
                }
                background: Rectangle {
                    radius: 8
                    color: "#202a35"
                    border.color: location.activeFocus ? "#9aaaba" : "#283744"
                }
                color: "#edf1f5"
            }
            ToolButton {
                text: "↻"
                onClicked: directoryModel.folder = files.currentFolder
                ToolTip.text: "Refresh"
                ToolTip.visible: hovered
            }
        }

        TextField {
            Layout.fillWidth: true
            placeholderText: "Filter this folder by name"
            text: files.searchQuery
            onTextChanged: files.searchQuery = text
            selectByMouse: true
            color: "#edf1f5"
            background: Rectangle { radius: 8; color: "#202a35"; border.color: "#283744" }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 5
            Button { text: "Home"; onClicked: files.currentFolder = StandardPaths.writableLocation(StandardPaths.HomeLocation) }
            Button { text: "Downloads"; onClicked: files.currentFolder = StandardPaths.writableLocation(StandardPaths.DownloadLocation) }
            Button { text: "Documents"; onClicked: files.currentFolder = StandardPaths.writableLocation(StandardPaths.DocumentsLocation) }
            Button { text: "Pictures"; onClicked: files.currentFolder = StandardPaths.writableLocation(StandardPaths.PicturesLocation) }
        }
        RowLayout {
            Layout.fillWidth: true
            Label { text: "Name"; color: "#8f9baa"; font.pixelSize: 10; Layout.fillWidth: true }
            Label { text: "Type"; color: "#8f9baa"; font.pixelSize: 10; width: 75 }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#253441" }

        ListView {
            id: entries
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: directoryModel
            spacing: 2
            delegate: Rectangle {
                required property string fileName
                required property url fileURL
                required property bool fileIsDir
                width: entries.width
                visible: fileName.toLowerCase().indexOf(files.searchQuery.toLowerCase()) !== -1
                height: visible ? 42 : 0
                radius: 7
                color: rowMouse.containsMouse ? "#283b4a58" : "transparent"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10
                    Label {
                        text: fileIsDir ? "▰" : "▤"
                        color: fileIsDir ? "#e8bd7d" : "#9eb5c8"
                        font.pixelSize: 16
                    }
                    Label {
                        text: fileName
                        color: "#e5eaf0"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: fileIsDir ? "Folder" : "File"
                        color: "#8492a1"
                        font.pixelSize: 10
                        width: 75
                    }
                }
                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onDoubleClicked: {
                        if (fileIsDir) {
                            files.currentFolder = fileURL
                        } else {
                            Qt.openUrlExternally(fileURL)
                        }
                    }
                }
            }
            Label {
                anchors.centerIn: parent
                visible: directoryModel.count === 0
                text: "This folder is empty"
                color: "#8794a2"
                font.pixelSize: 12
            }
        }

        Label {
            text: files.searchQuery.length ? "Filtering " + directoryModel.count + " entries by name" : directoryModel.count + " items · Double-click to open"
            color: "#7f8c9a"
            font.pixelSize: 10
        }
    }
}