import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    active: Planck.hasStemsPreRenderedPlayback() || !(typeof root !== "undefined" && root && root.scIsAZ04)
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Stems List") : "Stems List")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/ShowStemsList")
    }
}
