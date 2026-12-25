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

    // Etat d'un capteur ou d'une camera en une pastille. Rouge : alarme ou plus de
    // nouvelles (on ne surveille plus rien) ; orange : a entretenir ; vert : tout va bien.
    readonly property bool watched: has("sensor") || has("camera")
    readonly property string health: {
        if (state_.alarm === true) return qsTr("ALARME")
        if (!device.reachable) return qsTr("Hors ligne")
        if (state_.fault === true) return qsTr("Défaut")
        if (state_.end_of_life === true) return qsTr("À remplacer")
        if (state_.battery_low === true) return qsTr("Pile faible")
        if (state_.muted === true) return qsTr("Sirène coupée")
        return qsTr("En ligne, tout va bien")
    }
    readonly property color healthColor: state_.alarm === true || !device.reachable ? "#ef4444"
        : state_.fault === true || state_.end_of_life === true || state_.battery_low === true
          || state_.muted === true ? "#f59e0b" : "#22c55e"
    // Carte hors ligne attenuee, sauf capteur : sa pastille rouge doit rester lisible.
    opacity: device.reachable || watched ? 1 : 0.55

    // Le contenu donne sa hauteur a la carte : une sonde reste basse, une lampe
    // couleur ou une camera prend la place de ses commandes.
    contentItem: ColumnLayout {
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
        RowLayout {
            visible: card.watched
            spacing: 8
            Rectangle {
                width: 14; height: 14; radius: 7
                color: card.healthColor
            }
            Label {
                text: card.health
                font.bold: card.state_.alarm === true
                font.pixelSize: card.state_.alarm === true ? 22 : 14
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

        // Scenes en liste deroulante : la carte garde sa taille. La cle texte evite de
        // reconstruire la liste, et de la refermer sous le doigt, a chaque relecture.
        ComboBox {
            visible: card.has("scene")
            Layout.fillWidth: true
            readonly property string scenes: JSON.stringify(card.state_.scenes || [])
            model: JSON.parse(scenes)
            textRole: "name"
            currentIndex: -1
            onModelChanged: currentIndex = -1
            displayText: qsTr("Choisir une scène")
            Accessible.name: qsTr("Scène de %1").arg(card.device.name || "")
            onActivated: index => {
                card.send("scene", model[index].id)
                currentIndex = -1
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
        // Au choix quand elles different : la derniere image ou celle du dernier evenement.
        ComboBox {
            id: which
            visible: card.has("camera") && card.state_.event_image_time !== undefined
                     && card.state_.event_image_time !== card.state_.image_time
            Layout.fillWidth: true
            model: [qsTr("Dernière image"), qsTr("Dernier événement")]
            Accessible.name: qsTr("Image affichée pour %1").arg(card.device.name || "")
        }
        // Derniere vignette d'une camera. L'adresse est signee et peut changer a chaque lecture :
        // ne recharger que lorsque l'image elle-meme est plus recente.
        Image {
            visible: card.has("camera") && source != ""
            Layout.fillWidth: true
            // Toute la largeur, hauteur selon les proportions de l'image.
            Layout.preferredHeight: implicitWidth > 0 ? width * implicitHeight / implicitWidth : 0
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            readonly property bool onEvent: which.visible && which.currentIndex === 1
            property var stamp: onEvent ? card.state_.event_image_time : card.state_.image_time
            function load() { source = (onEvent ? card.state_.event_image : card.state_.image) || "" }
            onStampChanged: load()
            Component.onCompleted: load()
            Accessible.name: qsTr("Dernière image de %1").arg(card.device.name || "")
        }
        Label {
            visible: card.has("camera") && stampText !== ""
            readonly property var at: which.visible && which.currentIndex === 1
                                      ? card.state_.event_image_time : card.state_.image_time
            readonly property string stampText: at ? new Date(at * 1000).toLocaleString(Qt.locale(), Locale.ShortFormat) : ""
            text: qsTr("Image du %1").arg(stampText)
            opacity: 0.7
        }
        RowLayout {
            visible: card.has("camera")
            Button {
                text: qsTr("Actualiser l'image")
                onClicked: card.send("refresh", true)
            }
            Button {
                text: qsTr("Direct")
                onClicked: Qt.openUrlExternally(backend.liveUrl(card.device.ref))
            }
        }
        Label {
            visible: card.has("camera") && card.state_.motion_count !== undefined
            text: qsTr("Mouvements sur 24 h : %1").arg(card.state_.motion_count)
                  + (card.state_.battery_percent !== undefined
                     ? "  \u00b7  " + qsTr("batterie %1 %").arg(card.state_.battery_percent) : "")
        }
    }
}
