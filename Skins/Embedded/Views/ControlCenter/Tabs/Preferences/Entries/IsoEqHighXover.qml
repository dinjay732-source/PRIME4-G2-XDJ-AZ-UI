import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.ui.preferences.hasEQXO
    sourceComponent: PrefsSliderEntry {
        text: (Math.scI18n ? Math.scI18n.t("ISO EQ High Xover") : "ISO EQ High Xover")
        prop: Planck.getProperty("/Client/Preferences/EQHighXO")
    }
}
