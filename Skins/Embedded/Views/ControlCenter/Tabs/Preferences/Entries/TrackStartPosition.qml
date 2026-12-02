import QtQuick 2.12
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("Track Start Position") : "Track Start Position")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/DefaultPlayBackPosition")
}
