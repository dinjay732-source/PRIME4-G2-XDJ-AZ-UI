import QtQuick
import Planck 1.0

Item {
    Connections {
        target: Planck.librarianController
        enabled: !PlanckGUI.views.outOfBoxUpdateScreenShowing
        function onUnsupportedStorageDeviceDetected(name) {
			return
            let messageObject = {
                id: "UnsupportedStorageDeviceDetected" + name,
                title: (Math.scI18n ? Math.scI18n.t("Incompatible Format") : "Incompatible Format"),
                message: `${name} has an incompatible format. Please reformat the drive to exFAT or FAT32.`,
                options: Prompt.Ok,
            }
            PlanckGUI.views.prompts.post(messageObject)
        }
    }
}
