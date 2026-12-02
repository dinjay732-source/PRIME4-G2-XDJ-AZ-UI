import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.ui.preferences.hasCueSolo
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Cue Solo Mode") : "Cue Solo Mode")
        prop: Planck.getProperty("/Client/Preferences/CueSolo")
    }
}
