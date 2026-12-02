import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.hasZoneOutChannel && !Config.ui.hasMixerMenu
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Send to Zone") : "Send to Zone")
        prop: Planck.getProperty("/Client/Preferences/SendMicToZone")
    }
}
