import QtQuick 2.12
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("Sync Button Action") : "Sync Button Action")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/SyncButtonAction")
}
