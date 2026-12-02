import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    active: Planck.stemsFxFeature && Config.device.hasStemsOverrideButtons
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Acapella/Instrumental FX") : "Acapella/Instrumental FX")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/StemFxBehavior")
    }
}
