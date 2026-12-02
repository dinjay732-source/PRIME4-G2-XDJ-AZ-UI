import QtQuick 2.12
import "../../Entries/Base"

PrefsButtonEntry {
    text: "Force Heavy Audio Dropout"
    buttonText: (Math.scI18n ? Math.scI18n.t("Force") : "Force")
    onClicked: Planck.getProperty("/Client/TriggerAudioDropout").translator.state = true
}
