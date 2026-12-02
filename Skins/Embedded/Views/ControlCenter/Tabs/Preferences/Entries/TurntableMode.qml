import QtQuick
import Planck
import "Base"

PrefsConditionalEntry {
    active: Config.device.hasTurntableMode
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Turntable Mode") : "Turntable Mode")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/TurntableMode")
    }
}
