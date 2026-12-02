import QtQuick 2.12
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("Collection Browse Behavior") : "Collection Browse Behavior")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/CollectionBrowseBehavior")
}
