import QtQuick 2.12
import "Base"

UberConditionalEntry {
    active: !!Planck.bluetooth
    sourceComponent: UberButton {
        text: (Math.scI18n ? Math.scI18n.t("Bluetooth") : "Bluetooth")
        icon.source: "qrc:/Skins/UIKit/Icons/Bluetooth.png"
        onClicked: PlanckGUI.views.bluetoothSelect.show()
    }
}
