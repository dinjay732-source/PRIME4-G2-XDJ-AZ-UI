import QtQuick 2.12
import "../../Entries/Base"

PrefsButtonEntry {
    text: "Start System Test"
    buttonText: (Math.scI18n ? Math.scI18n.t("Start") : "Start")
    onClicked: Planck.getProperty("/QmlTesting/StartSystemTest").translator.state = true
}
