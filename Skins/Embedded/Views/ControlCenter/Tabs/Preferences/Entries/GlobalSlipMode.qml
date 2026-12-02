import QtQuick 2.12
import StateMap 1.0
import "Base"

PrefsConditionalEntry {
    active: Config.audio.deck.hasGlobalSlipMode
    sourceComponent: SwitchEntry {
        readonly property QObjProperty pEnabled: Planck.getProperty("/Engine/GlobalSlipMode/Enabled")

        text: (Math.scI18n ? Math.scI18n.t("Smart Scratch") : "Smart Scratch")
        checked: pEnabled.translator.state
        onClicked: pEnabled.translator.state = !pEnabled.translator.state
    }
}
