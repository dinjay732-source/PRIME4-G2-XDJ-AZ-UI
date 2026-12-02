import QtQuick 2.15
import Planck 1.0
import "Base"

PrefsButtonEntry {
    buttonText: (Math.scI18n ? Math.scI18n.t("Factory Reset") : "Factory Reset")
    onClicked: {
        let messageObject = {
            type: Prompt.Warning,
            message:
                "This will wipe all user settings and passwords from this device and restore it to its factory default configuration. The device will reboot during this process.",
            options: Prompt.Cancel | Prompt.Ok,
        }
        let prompt = PlanckGUI.views.prompts.post(messageObject)
        prompt.finished.connect(role => {
            if (role === Prompt.AcceptRole) {
                Qt.callLater(() => Planck.quit(QuitReasons.FactoryReset, true))
            }
        })
    }
}
