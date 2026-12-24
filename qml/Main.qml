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

    Label {
        anchors.centerIn: parent
        width: parent.width - 48
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        visible: grid.count === 0
        text: backend.connected ? qsTr("Aucun équipement dans cette pièce.") : backend.status
    }

    GridView {
        id: grid
        anchors.fill: parent
        anchors.margins: 8
        anchors.bottomMargin: banner.visible ? banner.height : 8
        clip: true
        readonly property int columns: Math.max(1, Math.floor(width / 340))
        cellWidth: width / columns
        cellHeight: 310
        model: backend.devices
        delegate: Item {
            required property var device
            width: grid.cellWidth
            height: grid.cellHeight
            DeviceCard {
                anchors.fill: parent
                anchors.margins: 6
                device: parent.device
            }
        }
    }

    Label {
        id: banner
        anchors.bottom: parent.bottom
        width: parent.width
        padding: 10
        wrapMode: Text.Wrap
        visible: backend.status !== "" && grid.count > 0
        text: backend.status
        color: "#f87171"
        background: Rectangle { color: "#450a0a" }
    }

    Dialog {
        id: settings
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, 380)
        title: qsTr("Réglages")
        standardButtons: Dialog.Ok | Dialog.Cancel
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
        }
    }
}
