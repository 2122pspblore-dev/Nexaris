import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: settings
    property string selectedSection: "Appearance"
    property string accent: "#c9a77d"
    property bool reduceMotion: false
    property bool showSeconds: false

    Rectangle { anchors.fill: parent; color: "#111923" }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        Rectangle {
            Layout.preferredWidth: 154
            Layout.fillHeight: true
            radius: 12
            color: "#1a2531"
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 5
                Label { text: "SETTINGS"; color: "#8393a3"; font.pixelSize: 9; font.bold: true; Layout.bottomMargin: 7 }
                Repeater {
                    model: ["Appearance", "Accessibility", "Desktop", "About"]
                    delegate: Button {
                        Layout.fillWidth: true
                        text: modelData
                        flat: true
                        highlighted: settings.selectedSection === modelData
                        onClicked: settings.selectedSection = modelData
                    }
                }
                Item { Layout.fillHeight: true }
                Label { text: "Nexaris · Alpha 0.3"; color: "#718091"; font.pixelSize: 9 }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            Label { text: settings.selectedSection; color: "#f0f3f6"; font.pixelSize: 21; font.weight: Font.DemiBold }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: "#96a4b2"
                font.pixelSize: 11
                text: settings.selectedSection === "Appearance" ? "Personalize the look and feel of your desktop." :
                      settings.selectedSection === "Accessibility" ? "Options that make the desktop easier to use." :
                      settings.selectedSection === "Desktop" ? "Choose how your workspace behaves." :
                      "Information about this Nexaris development build."
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                ColumnLayout {
                    width: parent.width
                    spacing: 10
                    visible: settings.selectedSection === "Appearance"
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 104
                        radius: 12; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 14; spacing: 9
                            Label { text: "Accent color"; color: "#e7edf3"; font.pixelSize: 12 }
                            RowLayout {
                                Repeater {
                                    model: ["#c9a77d", "#8eb8ce", "#9bbd9e", "#b39bd1", "#d58e91"]
                                    delegate: Rectangle {
                                        width: 25; height: 25; radius: 13
                                        color: modelData
                                        border.width: settings.accent === modelData ? 2 : 0
                                        border.color: "#ffffff"
                                        MouseArea { anchors.fill: parent; onClicked: settings.accent = modelData }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 72
                        radius: 12; color: "#1a2531"; border.color: "#293746"
                        RowLayout {
                            anchors.fill: parent; anchors.margins: 14
                            ColumnLayout { Layout.fillWidth: true; spacing: 3
                                Label { text: "Reduce motion"; color: "#e7edf3"; font.pixelSize: 12 }
                                Label { text: "Prefer fewer desktop animations."; color: "#8d9baa"; font.pixelSize: 10 }
                            }
                            Switch { checked: settings.reduceMotion; onToggled: settings.reduceMotion = checked }
                        }
                    }
                }
                ColumnLayout {
                    width: parent.width
                    spacing: 10
                    visible: settings.selectedSection === "Accessibility"
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 76
                        radius: 12; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 4
                            Label { text: "Accessibility options"; color: "#e7edf3"; font.pixelSize: 12 }
                            Label { text: "Keyboard navigation and high-contrast options are planned for a later implementation milestone."; color: "#8d9baa"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                        }
                    }
                }
                ColumnLayout {
                    width: parent.width
                    spacing: 10
                    visible: settings.selectedSection === "Desktop"
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 76
                        radius: 12; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 4
                            Label { text: "Desktop behavior"; color: "#e7edf3"; font.pixelSize: 12 }
                            Label { text: "Virtual desktops, multi-monitor controls, and window snapping require compositor integration and are not active yet."; color: "#8d9baa"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                        }
                    }
                }
                ColumnLayout {
                    width: parent.width
                    spacing: 10
                    visible: settings.selectedSection === "About"
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 100
                        radius: 12; color: "#1a2531"; border.color: "#293746"
                        ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 5
                            Label { text: "Nexaris"; color: "#f0f3f6"; font.pixelSize: 15; font.bold: true }
                            Label { text: "Alpha 0.3 development"; color: "#c9a77d"; font.pixelSize: 11 }
                            Label { text: "A Linux desktop project. No AI components are included."; color: "#8d9baa"; font.pixelSize: 10; wrapMode: Text.WordWrap }
                        }
                    }
                }
            }
        }
    }
}
