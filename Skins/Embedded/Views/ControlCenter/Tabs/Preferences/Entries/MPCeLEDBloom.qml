import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.device.hasQuadPads
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("MPCe LED Bloom") : "MPCe LED Bloom")
        prop: Planck.getProperty("/Client/Preferences/MPCeLEDBloom")
    }
}
