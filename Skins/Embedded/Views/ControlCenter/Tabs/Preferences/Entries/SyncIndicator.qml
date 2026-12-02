import QtQuick
import StateMap
import Planck
import "Base"

PrefsConditionalEntry {
    active: Config.ui.hasConfigurableSyncIndicator
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Sync Indicator") : "Sync Indicator")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/SyncIndicator")
    }
}
