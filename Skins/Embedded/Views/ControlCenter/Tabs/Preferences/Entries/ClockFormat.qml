import QtQuick 2.12
import Planck 1.0
import "Base"

ButtonSwitchEntry {
    text: (Math.scI18n ? Math.scI18n.t("24 Hour Clock") : "24 Hour Clock")
    property TimeDateController controller: Planck.timeDateController
    checked: controller.is24Hours
    onClicked: controller.toggleTimeFormat()
}
