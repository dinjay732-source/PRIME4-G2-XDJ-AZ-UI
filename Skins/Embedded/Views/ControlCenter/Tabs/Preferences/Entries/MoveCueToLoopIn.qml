import QtQuick 2.12
import "Base"

TwoStateTranslatorSwitchEntry {
    text: (Math.scI18n ? Math.scI18n.t("Move Cue to Loop In") : "Move Cue to Loop In")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/CueToLoopIn")
}
