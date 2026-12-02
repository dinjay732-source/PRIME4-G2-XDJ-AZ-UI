import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.hasBoothOutput && !Config.ui.hasMixerMenu
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: Config.audio.speakerMirrorsBoothChannel ? (Math.scI18n ? Math.scI18n.t("Send to Booth & Speakers") : "Send to Booth & Speakers") : (Math.scI18n ? Math.scI18n.t("Send to Booth") : "Send to Booth")
        prop: Planck.getProperty("/Client/Preferences/SendMicBooth")
    }
}
