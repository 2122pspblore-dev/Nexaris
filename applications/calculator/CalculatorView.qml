import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: calc
    property string display: "0"
    property double stored: 0
    property string operation: ""
    property bool replaceDisplay: false

    function inputDigit(digit) {
        if (replaceDisplay || display === "0" || display === "Error") {
            display = digit
            replaceDisplay = false
        } else if (display.length < 16) {
            display += digit
        }
    }
    function chooseOperation(op) {
        stored = Number(display)
        operation = op
        replaceDisplay = true
    }
    function calculate() {
        var current = Number(display)
        var result = current
        if (operation === "+") result = stored + current
        else if (operation === "−") result = stored - current
        else if (operation === "×") result = stored * current
        else if (operation === "÷") result = current === 0 ? NaN : stored / current
        display = isFinite(result) ? String(Number(result.toPrecision(12))) : "Error"
        operation = ""
        replaceDisplay = true
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 36, 330)
        spacing: 10
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 88
            radius: 12; color: "#1a2531"; border.color: "#2c3a48"
            Label {
                anchors.right: parent.right; anchors.left: parent.left
                anchors.rightMargin: 15; anchors.leftMargin: 15
                anchors.verticalCenter: parent.verticalCenter
                text: calc.display
                color: "#f0f3f6"; font.pixelSize: 30
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideLeft
            }
        }
        GridLayout {
            Layout.fillWidth: true
            columns: 4
            rowSpacing: 7
            columnSpacing: 7
            Repeater {
                model: ["C", "±", "%", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "0", ".", "⌫", "="]
                delegate: Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 55
                    Layout.columnSpan: modelData === "0" ? 1 : 1
                    text: modelData
                    font.pixelSize: 17
                    onClicked: {
                        if (modelData >= "0" && modelData <= "9" && modelData.length === 1) calc.inputDigit(modelData)
                        else if (modelData === "C") { calc.display = "0"; calc.operation = ""; calc.stored = 0 }
                        else if (modelData === "±") calc.display = String(-Number(calc.display))
                        else if (modelData === "%") calc.display = String(Number(calc.display) / 100)
                        else if (modelData === ".") { if (calc.display.indexOf(".") < 0) calc.display += "." }
                        else if (modelData === "⌫") calc.display = calc.display.length > 1 ? calc.display.slice(0, -1) : "0"
                        else if (["+", "−", "×", "÷"].indexOf(modelData) >= 0) calc.chooseOperation(modelData)
                        else if (modelData === "=") calc.calculate()
                    }
                }
            }
        }
    }
}
