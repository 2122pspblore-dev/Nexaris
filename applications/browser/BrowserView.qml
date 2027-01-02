import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: browser
    property string message: "Enter a website address to open it in Firefox."
    property string initialAddress: "https://www.mozilla.org/"
    Rectangle { anchors.fill: parent; color: "#111923" }
    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 560)
        spacing: 14
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 104
            radius: 18; color: "#1b2733"; border.color: "#344555"
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 18; spacing: 5
                Label { text: "Nexaris Browser"; color: "#f0f3f6"; font.pixelSize: 21; font.weight: Font.DemiBold }
                Label {
                    text: "Firefox opens as a native window managed by the desktop compositor."
                    color: "#96a4b2"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            TextField {
                id: addressField
                Layout.fillWidth: true
                text: browser.initialAddress
                placeholderText: "Search or enter a website"
                selectByMouse: true
                onAccepted: openAddress()
                color: "#edf1f5"
                background: Rectangle {
                    radius: 10; color: "#202a35"
                    border.color: addressField.activeFocus ? "#c9a77d" : "#344555"
                }
            }
            Button { text: "Open"; onClicked: openAddress() }
        }
        Button { Layout.fillWidth: true; text: "Open Firefox"; onClicked: openAddress() }
        Label {
            Layout.fillWidth: true
            text: browser.message
            color: "#aebbc8"; font.pixelSize: 11; wrapMode: Text.WordWrap
        }
    }
    function openAddress() {
        const ok = SystemBridge.launchBrowser(addressField.text)
        browser.message = ok
            ? "Opened in Firefox. You can keep using Nexaris while Firefox runs."
            : "Could not open that address. Check that Firefox is installed and the address uses http:// or https://."
    }
}
