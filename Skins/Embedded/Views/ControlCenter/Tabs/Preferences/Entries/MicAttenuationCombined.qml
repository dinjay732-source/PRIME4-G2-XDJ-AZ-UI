import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.mic.attenuation === "Combined"
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Attenuation") : "Attenuation")
        prop: Planck.getProperty("/Client/Preferences/MicAttenuation")
    }
}
