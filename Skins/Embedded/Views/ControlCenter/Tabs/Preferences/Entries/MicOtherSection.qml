import QtQuick 2.12
import QtQuick.Layouts 1.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    id: micAntiFeedback
    readonly property MicAntiFeedbackViewInterface view: PlanckGUI.views.micAntiFeedback
    active: view && view.showInSettingsMenu
    sourceComponent: Section {
        label: (Math.scI18n ? Math.scI18n.t("Other") : "Other")
        MicAntiFeedback {
            view: micAntiFeedback.view
        }
    }
}
