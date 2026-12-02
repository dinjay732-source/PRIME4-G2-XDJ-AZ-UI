import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    active: !!Planck.bluetooth
    sourceComponent: ButtonSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Bluetooth") : "Bluetooth")
        checkedExternally: Planck.bluetooth.isBluetoothEnabled
        onClicked: Planck.bluetooth.toggleBluetoothEnabled()
        buttonUrl: Qt.resolvedUrl("img/icon_settings.png")
        onButtonClicked: PlanckGUI.views.bluetoothSelect.show()
    }
}
