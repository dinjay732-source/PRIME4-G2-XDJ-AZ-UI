import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    id: smartHeadphoneCue
    readonly property PreferencesViewInterface view: PlanckGUI.views.preferencesView

    active: view && view.hasSmartHeadphoneCue
    sourceComponent: SwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Smart Headphone Cue") : "Smart Headphone Cue")
        checked: view.smartHeadphoneCue
        onClicked: view.smartHeadphoneCueClicked()
    }
}
