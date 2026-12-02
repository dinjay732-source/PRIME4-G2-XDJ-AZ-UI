import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.device.isJC11
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Talkover Resume") : "Talkover Resume")
        prop: Planck.getProperty("/Client/Preferences/MicTalkoverResume")
    }
}
