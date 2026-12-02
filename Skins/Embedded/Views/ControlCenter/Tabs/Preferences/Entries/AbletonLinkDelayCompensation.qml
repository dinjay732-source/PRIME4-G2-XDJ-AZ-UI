import QtQuick 2.12
import StateMap 1.0
import "Base"

PrefsSliderEntry {
    text: (Math.scI18n ? Math.scI18n.t("Ableton Link Offset") : "Ableton Link Offset")
    prop: Planck.getProperty("/Engine/Sync/Network/AbletonLink/DelayCompensationMs")
    sliderValueText: `${prop.translator.string} ms`
}
