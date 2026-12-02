import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    property MicFxViewInterface view
    active: view && view.micFxEnabledVisible

    sourceComponent: SwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Mic FX") : "Mic FX")
        checked: view.micFxEnabled
        onClicked: view.micFxEnabled = !view.micFxEnabled
    }
}
