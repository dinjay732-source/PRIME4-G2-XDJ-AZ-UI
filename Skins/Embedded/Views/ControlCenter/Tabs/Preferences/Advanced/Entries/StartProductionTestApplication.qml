import QtQuick 2.12
import Planck 1.0
import "../../Entries/Base"

PrefsConditionalEntry {
    active: Planck.isRadxa()
    sourceComponent: PrefsButtonEntry {
        text: "Start Production Test Application"
        buttonText: (Math.scI18n ? Math.scI18n.t("Start") : "Start")
        onClicked: Planck.quit(QuitReasons.TestApp)
    }
}
