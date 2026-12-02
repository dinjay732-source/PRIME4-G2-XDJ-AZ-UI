import QtQuick
import Planck
import "Base"

PrefsConditionalEntry {
    active: Config.device.hasTrackSpeed
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Track Speed") : "Track Speed")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/TrackSpeed")
    }
}
