import QtQuick 2.12
import Planck 1.0
import StateMap 1.0
import "Base"

PrefsStringListTranslatorEntry {
    readonly property QObjProperty pReset: Planck.getProperty("/Client/Preferences/EffectSelectBehavior")

    text: (Math.scI18n ? Math.scI18n.t("Effect Select Behavior") : "Effect Select Behavior")
    prop: Planck.getProperty("/Client/Preferences/EffectSelectBehavior")
}
