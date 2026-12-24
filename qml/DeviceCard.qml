import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

// Carte d'un equipement : uniquement les commandes que ses capacites annoncent.
Pane {
    id: card
    property var device: ({})
    readonly property var state_: device.state || ({})
    function has(c) { return (device.capabilities || []).indexOf(c) >= 0 }
    function send(c, v) { backend.command(device.ref, c, v) }

    Material.background: "#1e293b"
    Material.elevation: 2
    opacity: device.reachable ? 1 : 0.55

    ColumnLayout {
        anchors.fill: parent
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            Label {
                Layout.fillWidth: true
                text: card.device.name || ""
                font.pixelSize: 18
                font.bold: true
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
            Switch {
                visible: card.has("switch")
                checked: card.state_.on === true
                Accessible.name: card.device.name || ""
                onToggled: card.send("switch", checked)
            }
        }
        Label {
            Layout.fillWidth: true
            visible: !card.device.reachable
            text: card.device.error || qsTr("injoignable")
            textFormat: Text.PlainText
            color: "#f87171"
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }

        Label { visible: card.has("brightness"); text: qsTr("Luminosité") }
        Slider {
            id: brightness
            visible: card.has("brightness")
            Layout.fillWidth: true
            from: 1; to: 100; stepSize: 1
            Binding on value {
                when: !brightness.pressed
                value: card.state_.brightness || 1
            }
            onPressedChanged: if (!pressed) card.send("brightness", Math.round(value))
        }

        Label { visible: card.has("color_temperature"); text: qsTr("Blanc, chaud à froid") }
        Slider {
            id: kelvin
            visible: card.has("color_temperature")
            Layout.fillWidth: true
            from: 2000; to: 6500; stepSize: 100
            Binding on value {
                when: !kelvin.pressed
                value: card.state_.color_temperature || 2700
            }
            onPressedChanged: if (!pressed) card.send("color_temperature", Math.round(value))
        }

        Row {
            visible: card.has("color")
            spacing: 6
            Repeater {
                model: [0, 30, 55, 120, 190, 230, 280]
                delegate: Rectangle {
                    required property int modelData
                    width: 36; height: 36; radius: 18
                    color: Qt.hsva(modelData / 360, 0.9, 1, 1)
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Teinte %1").arg(modelData)
                    TapHandler { onTapped: card.send("color", { h: modelData, s: 100 }) }
                }
            }
        }

        Label {
            visible: card.state_.temperature !== undefined
            text: Number(card.state_.temperature).toFixed(1) + " \u00b0C"
                  + (card.state_.humidity !== undefined
                     ? "  \u00b7  " + Math.round(card.state_.humidity) + " %" : "")
            font.pixelSize: 24
        }
        RowLayout {
            visible: card.has("thermostat")
            property real target: card.state_.target !== undefined ? card.state_.target : 19
            Button {
                text: "-"
                Accessible.name: qsTr("Baisser la consigne")
                onClicked: card.send("thermostat", Math.max(5, parent.target - 0.5))
            }
            Label { text: parent.target.toFixed(1) + " \u00b0C"; font.pixelSize: 20 }
            Button {
                text: "+"
                Accessible.name: qsTr("Monter la consigne")
                onClicked: card.send("thermostat", Math.min(25, parent.target + 0.5))
            }
            Button { text: qsTr("Auto"); onClicked: card.send("thermostat", null) }
        }
        Item { Layout.fillHeight: true }
    }
}
