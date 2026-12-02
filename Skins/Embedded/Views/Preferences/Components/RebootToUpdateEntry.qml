import QtQuick 2.0
import Planck 1.0

Entry {
    text: (Math.scI18n ? Math.scI18n.t("Update Firmware") : "Update Firmware")

    EntryButton {
        width: 150
        anchors {
            right: parent.right
            rightMargin: 40
            verticalCenter: parent.verticalCenter
        }
        text: (Math.scI18n ? Math.scI18n.t("Reboot") : "Reboot")
        onClicked: PlanckGUI.updater.checkAsyncAndStart()
    }
}
