import QtQuick 2.12
import StateMap 1.0
import "Base"

CCConditionalEntry {
    active: Config.ui.controlCenter.showSplitCue
    sourceComponent: TwoStateTranslatorButtonEntry {
        prop: Planck.getProperty("/Engine/Mixer/Cue/CueMix/Split")
        text: (Math.scI18n ? Math.scI18n.t("Split Cue") : "Split Cue")
        icon.source: Qt.resolvedUrl("img/icon_splitcue.png")
    }
}
