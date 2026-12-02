import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.hasPitchControl
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Pitch Control Type") : "Pitch Control Type")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/PitchBendAction")
    }
}
