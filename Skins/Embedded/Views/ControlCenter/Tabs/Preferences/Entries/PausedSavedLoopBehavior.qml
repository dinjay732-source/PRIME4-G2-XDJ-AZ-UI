import QtQuick 2.12
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("Paused Saved Loop Behavior") : "Paused Saved Loop Behavior")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/PausedSavedLoopBehavior")
}
