import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    property MicAntiFeedbackViewInterface view
    active: view

    sourceComponent: SwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Feedback Suppressor") : "Feedback Suppressor")
        checked: view.micAntiFeedbackEnabled
        onClicked: view.micAntiFeedbackEnabled = !view.micAntiFeedbackEnabled
    }
}
