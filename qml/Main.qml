import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: window
    width: 420
    height: 760
    visible: true
    visibility: startFullScreen ? Window.FullScreen : Window.AutomaticVisibility
    title: "morfDesktop"
    Material.theme: Material.Dark
    Material.accent: "#38bdf8"
    color: "#0f172a"

    header: ToolBar {
        Material.background: "#1e293b"
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            ComboBox {
                id: roomBox
                Layout.fillWidth: true
                model: [qsTr("Toute la maison")].concat(backend.rooms)
                Accessible.name: qsTr("Pièce affichée")
                // Reprendre la piece memorisee quand la liste arrive.
                function sync() {
                    var i = backend.rooms.indexOf(backend.room)
                    currentIndex = i < 0 ? 0 : i + 1
                }
                Component.onCompleted: sync()
                onModelChanged: sync()
                onActivated: backend.room = currentIndex === 0 ? "" : currentText
            }
            ToolButton {
                text: "\u2699"
                font.pixelSize: 22
                Accessible.name: qsTr("Réglages")
                onClicked: settings.open()
            }
        }
    }

    // Tant que rien ne repond, une animation montre que l'application cherche.
    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 48
        spacing: 16
        visible: cards.count === 0
        BusyIndicator {
            Layout.alignment: Qt.AlignHCenter
            running: visible
            visible: !backend.connected
        }
        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: backend.connected ? qsTr("Aucun équipement dans cette pièce.") : backend.status
        }
    }

    // Flow plutot que grille : chaque carte a la hauteur de son contenu.
    // ponytail: toutes les cartes sont creees ; une vue virtualisee s'il y en a des centaines.
    Flickable {
        id: scroller
        anchors.fill: parent
        anchors.margins: 8
        anchors.bottomMargin: banner.visible ? banner.height : 8
        clip: true
        contentWidth: width
        contentHeight: flow.height
        ScrollBar.vertical: ScrollBar {}
        Flow {
            id: flow
            width: scroller.width
            spacing: 10
            readonly property int columns: Math.max(1, Math.floor(width / 340))
            Repeater {
                id: cards
                model: backend.devices
                delegate: DeviceCard {
                    required device
                    width: (flow.width - (flow.columns - 1) * flow.spacing) / flow.columns
                }
            }
        }
    }

    Label {
        id: banner
        anchors.bottom: parent.bottom
        width: parent.width
        padding: 10
        wrapMode: Text.Wrap
        visible: backend.status !== "" && cards.count > 0
        text: backend.status
        color: "#f87171"
        background: Rectangle { color: "#450a0a" }
    }

    Dialog {
        id: settings
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, 380)
        title: qsTr("Réglages")
        // Boutons ecrits ici : les boutons standards de Qt restent en anglais sans traduction.
        footer: DialogButtonBox {
            Button {
                flat: true
                text: qsTr("Annuler")
                DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
            }
            Button {
                flat: true
                text: qsTr("OK")
                DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
            }
        }
        onOpened: address.text = backend.address
        onAccepted: backend.address = address.text
        ColumnLayout {
            width: parent.width
            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("Adresse de morfIoT (vide : découverte automatique)")
            }
            TextField {
                id: address
                Layout.fillWidth: true
                placeholderText: "192.168.1.10:8796"
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
            }
            // Ici plutot que dans le titre : Android n'a pas de barre de titre.
            Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 12
                opacity: 0.6
                text: "morfDesktop " + Qt.application.version
            }
        }
    }
}
