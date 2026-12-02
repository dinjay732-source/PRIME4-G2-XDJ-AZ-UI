import QtQuick
import Planck 1.0

Item {
    Connections {
        target: Planck.librarianController
        enabled: !PlanckGUI.views.outOfBoxUpdateScreenShowing
        function onDeviceEjectedImproperlyChanged(path) {
            if (!Planck.librarianController.deviceEjectedImproperly) {
                return
            }
            Planck.librarianController.deviceEjectedImproperly = false
      return
      let messageObject = {
                id: "ImproperDeviceEject",
                type: Prompt.Warning,
                message: (Math.scI18n ? Math.scI18n.t("Media not ejected properly. This can corrupt the database. Eject before removing.") : "Media not ejected properly. This can corrupt the database. Eject before removing."),
                options: Prompt.Ok,
            }
            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                Planck.librarianController.deviceEjectedImproperly = false
            })
        }
    }
}
