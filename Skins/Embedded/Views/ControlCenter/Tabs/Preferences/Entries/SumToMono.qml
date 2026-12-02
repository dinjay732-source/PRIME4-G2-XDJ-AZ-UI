import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.hasSoftwareSumToMono && !Config.device.hasHardwareSumToMonoSwitch
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Sum Main Out to Mono") : "Sum Main Out to Mono")
        prop: Planck.getProperty("/Client/Preferences/SoftwareSumToMono")
    }
}
