import QtQuick
import QtQuick.Layouts
import Planck 1.0
import UIKit.Style 1.0
import UIKit.Elements.Settings 1.0 as ElementsSettings

ElementsSettings.SettingsOverlay {
    id: dialog
    objectName: "OfflineLibraryManagement"

    readonly property OfflineLibraryController controller: Planck.librarianController.offlineLibraryController

    Connections {
        target: dialog.controller

        function onShowUtility() {
            if (dialog.controller) {
                dialog.controller.refresh()
            }
            dialog.open()
        }
    }

    entries: ColumnLayout {
        spacing: 8

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: 32
            verticalAlignment: Text.AlignVCenter
            text: (Math.scI18n ? Math.scI18n.t("Offline Library Management") : "Offline Library Management")
            color: Style.font02Color
            font: Style.mainFont(40)
        }

        Item {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 16
        }

        ElementsSettings.ValueEntry {
            objectName: "OfflineLibrary_UsedEntry"
            Layout.preferredHeight: 80
            Layout.fillWidth: true
            label: (Math.scI18n ? Math.scI18n.t("Storage Used") : "Storage Used")
            value: dialog.controller ? dialog.controller.offlineStorageUsed : ""
        }
        ElementsSettings.Separator {}

        ElementsSettings.ValueEntry {
            objectName: "OfflineLibrary_TrackTotalEntry"
            Layout.preferredHeight: 80
            Layout.fillWidth: true
            label: (Math.scI18n ? Math.scI18n.t("Offline Track Total") : "Offline Track Total")
            value: dialog.controller ? dialog.controller.offlineTrackCount : 0
        }
        ElementsSettings.Separator {}

        ElementsSettings.ButtonsEntry {
            objectName: "OfflineLibrary_RemoveAllEntry"
            Layout.preferredHeight: 80
            Layout.fillWidth: true
            label: (Math.scI18n ? Math.scI18n.t("Remove All Tracks") : "Remove All Tracks")
            buttons: ["Remove"]
            onClicked: () => {
                let messageObject = {
                    id: "RemoveOfflineTracksDialog",
                    type: Prompt.Warning,
                    title: (Math.scI18n ? Math.scI18n.t("Remove Offline Tracks") : "Remove Offline Tracks"),
                    message:
                        "Are you sure you want to remove all Offline Streaming tracks from your internal storage? ",
                    options: Prompt.Yes | Prompt.No,
                }

                let prompt = PlanckGUI.views.prompts.post(messageObject)
                prompt.finished.connect(role => {
                    if (role === Prompt.AcceptRole) {
                        if (dialog.controller) {
                            dialog.controller.removeAllTracks()
                        }
                    }
                })
            }
        }
    }
}
