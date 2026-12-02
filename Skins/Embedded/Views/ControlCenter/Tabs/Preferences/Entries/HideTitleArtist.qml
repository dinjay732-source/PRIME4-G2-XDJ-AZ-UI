import QtQuick 2.12
import StateMap 1.0
import "Base"

TwoStateTranslatorSwitchEntry {
    text: (Math.scI18n ? Math.scI18n.t("Hide Title/Artist") : "Hide Title/Artist")
    prop: Planck.getProperty("/Client/Preferences/HideTitleArtist")
}
