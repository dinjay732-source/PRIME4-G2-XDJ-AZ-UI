import QtQuick 2.12
import StateMap 1.0
import "Base"

CCConditionalEntry {
    active: Config.audio.deck.hasGlobalSlipMode
    sourceComponent: TwoStateTranslatorButtonEntry {
        prop: Planck.getProperty("/Engine/GlobalSlipMode/Enabled")
        text: (Math.scI18n ? Math.scI18n.t("Smart Scratch") : "Smart Scratch")
        icon.source: Qt.resolvedUrl("img/icon_smartscratch")
    }
}
