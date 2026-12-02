import QtQuick 2.15
import Planck 1.0

Item {
    Connections {
        target: Planck.librarianController.wifiController
        function onNetworkNotConnected() {
            if ((() => { for (let i = 1; i <= 4; i++) { const p = Planck.getProperty("/Engine/Deck" + i + "/PlayState"); if (p && p.translator && p.translator.state) return true } return false })()) return
            let messageObject = {
                type: Prompt.Warning,
                message: (Math.scI18n ? Math.scI18n.t("Please connect to the internet to sync the time.") : "Please connect to the internet to sync the time."),
                options: Prompt.Ok,
            }
            PlanckGUI.views.prompts.post(messageObject)
        }
    }
}
