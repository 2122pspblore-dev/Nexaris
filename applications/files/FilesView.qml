import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel

Item {
    id: files
    property url currentFolder: StandardPaths.writableLocation(StandardPaths.HomeLocation)
    property string searchQuery: ""
    property url selectedItemUrl: ""
    property string selectedItemName: ""
    property string operationMessage: ""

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
            Button { text: "New folder"; onClicked: newFolderDialog.open() }
            Button { text: "Rename"; enabled: files.selectedItemUrl.toString().length > 0; onClicked: { renameField.text = files.selectedItemName; renameDialog.open() } }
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
                color: files.selectedItemUrl.toString() === fileURL.toString() ? "#354a5b6b" : (rowMouse.containsMouse ? "#283b4a58" : "transparent")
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
                    onClicked: { files.selectedItemUrl = fileURL; files.selectedItemName = fileName }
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

        Label { text: files.operationMessage; color: "#d5b98e"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
    }
    Dialog {
        id: newFolderDialog
        title: "Create folder"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        contentItem: TextField { id: newFolderField; placeholderText: "Folder name"; selectByMouse: true }
        onOpened: newFolderField.text = ""
        onAccepted: {
            const ok = SystemBridge.createDirectory(files.currentFolder, newFolderField.text)
            files.operationMessage = ok ? "Folder created." : "Could not create folder. Check the name and write permissions."
            directoryModel.folder = files.currentFolder
        }
    }
    Dialog {
        id: renameDialog
        title: "Rename item"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        contentItem: TextField { id: renameField; placeholderText: "New name"; selectByMouse: true }
        onAccepted: {
            const ok = SystemBridge.renamePath(files.selectedItemUrl, renameField.text)
            files.operationMessage = ok ? "Item renamed." : "Could not rename item. Check the name, destination, and permissions."
            files.selectedItemUrl = ""
            files.selectedItemName = ""
            directoryModel.folder = files.currentFolder
        }
    }
}