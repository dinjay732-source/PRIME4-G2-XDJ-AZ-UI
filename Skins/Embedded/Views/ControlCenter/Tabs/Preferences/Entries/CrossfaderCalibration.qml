import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    readonly property CrossfaderCalibrationInterface view: PlanckGUI.views.crossfaderCalibration
    active: Config.device.hasCrossfaderCalibration && view
    sourceComponent: PrefsButtonEntry {
        text: (Math.scI18n ? Math.scI18n.t("Calibrate Crossfader") : "Calibrate Crossfader")
        buttonText: (Math.scI18n ? Math.scI18n.t("Calibrate") : "Calibrate")
        onClicked: view.startCalibration()
    }
}
