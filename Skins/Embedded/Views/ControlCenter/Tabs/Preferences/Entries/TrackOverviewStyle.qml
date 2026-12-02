import QtQuick 2.12
import StateMap 1.0
import Planck 1.0
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("Track Overview Style") : "Track Overview Style")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/TrackOverviewStyle")
}
