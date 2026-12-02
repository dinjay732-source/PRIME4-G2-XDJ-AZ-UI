import QtQuick 2.12
import "../../Entries/Base"

PrefsButtonEntry {
    text: "Restart Network"
    buttonText: (Math.scI18n ? Math.scI18n.t("Restart") : "Restart")
    onClicked: Planck.restartNetwork()
}
