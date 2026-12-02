import QtQuick 2.12
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("Pitch Bend Behavior") : "Pitch Bend Behavior")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/PitchBendBehavior")
}
