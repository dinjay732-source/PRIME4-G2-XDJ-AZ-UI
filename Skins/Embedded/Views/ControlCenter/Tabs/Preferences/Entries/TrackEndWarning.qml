import QtQuick 2.12
import "Base"

TimeSliderEntry {
    text: (Math.scI18n ? Math.scI18n.t("Track End Warning") : "Track End Warning")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/TrackEndWarningTime")
}
