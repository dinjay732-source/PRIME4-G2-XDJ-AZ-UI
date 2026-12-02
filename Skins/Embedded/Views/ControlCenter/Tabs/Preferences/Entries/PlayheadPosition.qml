import QtQuick 2.15
import "Base"

PrefsSliderEntry {
    text: (Math.scI18n ? Math.scI18n.t("Playhead Position") : "Playhead Position")
    prop: Planck.getProperty("/Client/Preferences/PlayheadPosition")
    from: prop.translator.minimum
    to: prop.translator.maximum
    sliderValueItem: null
}
