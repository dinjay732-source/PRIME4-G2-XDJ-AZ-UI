import QtQuick 2.12
import "Base"

PrefsButtonEntry {
    enabled: !PlanckGUI.views.updaterController.isChecking
    text: (Math.scI18n ? Math.scI18n.t("Firmware Update Mode") : "Firmware Update Mode")
    buttonText: PlanckGUI.views.updaterController.isChecking ? (Math.scI18n ? Math.scI18n.t("Checking...") : "Checking...") : (Math.scI18n ? Math.scI18n.t("Options") : "Options")
    onClicked: PlanckGUI.views.updaterController.updateFromComputer()
}
