import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: true
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Link Beat Jump / Loop Size Controls") : "Link Beat Jump / Loop Size Controls")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/LinkBeatJumpLoopSize")
    }
}
