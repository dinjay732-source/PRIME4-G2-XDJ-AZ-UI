import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.hasSpeakerChannel
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Send to Speakers") : "Send to Speakers")
        prop: Planck.getProperty("/Client/Preferences/SendMicToSpeakers")
    }
}
