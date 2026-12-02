import QtQuick 2.15
import Planck 1.0

Item {
    Connections {
        target: PlanckGUI.views.featureView
        function onVisibleChanged() {
            if (PlanckGUI.views.featureView.visible) {
                let messageObject = {
                    title: (Math.scI18n ? Math.scI18n.t("New features available") : "New features available"),
                    message: (Math.scI18n ? Math.scI18n.t("Please reboot to activate.") : "Please reboot to activate."),
                    options: [
                        { text: "Ignore", role: Prompt.RejectRole },
                        { text: "Reboot", role: Prompt.AcceptRole },
                    ],
                }
                let prompt = PlanckGUI.views.prompts.post(messageObject)
                prompt.finished.connect(role => {
                    PlanckGUI.views.featureView.visible = false
                    if (role === Prompt.AcceptRole) {
                        Planck.quit(QuitReasons.FeatureUnlocked)
                    }
                })
            }
        }
    }
}
