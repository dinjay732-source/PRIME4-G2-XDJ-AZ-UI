import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.device.hasAutoLoop
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Saved Loop Behavior") : "Saved Loop Behavior")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/SavedLoopBehaviour")
    }
}
