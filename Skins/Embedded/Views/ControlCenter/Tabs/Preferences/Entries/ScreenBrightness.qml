import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    readonly property PreferencesViewInterface view: PlanckGUI.views.preferencesView
    active: view
    sourceComponent: ListEntry {
        readonly property bool hasBattery: Planck.powerStatusControl.hasBattery

        text: hasBattery ? (Math.scI18n ? Math.scI18n.t("Screen (Plugged In)") : "Screen (Plugged In)") : (Math.scI18n ? Math.scI18n.t("Screen Brightness") : "Screen Brightness")
        values: view.screenBrightnessValues
        currentValue: view.screenBrightnessAcPower
        onSelected: index => {
            view.screenBrightnessAcPower = values[index]
        }
    }
}
