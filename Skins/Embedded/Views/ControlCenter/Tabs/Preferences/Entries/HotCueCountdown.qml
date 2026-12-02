import QtQuick 2.12

import "Base"

PrefsConditionalEntry {
    active: Config.device.centerWheelDisplay.hasLedDisplays
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Hot Cue Countdown") : "Hot Cue Countdown")
        prop: Planck.getProperty("/Client/Preferences/HotCueCountdown")
    }
}
