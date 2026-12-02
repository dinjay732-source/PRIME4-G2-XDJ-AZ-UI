import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.device.hasVUMeterCombo
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("VU Meter Mode") : "VU Meter Mode")
        prop: Planck.getProperty("/Client/Preferences/VUMeterMode")
    }
}
