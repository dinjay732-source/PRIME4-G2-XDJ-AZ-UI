import QtQuick
import QtQuick.Layouts
import Planck 1.0
import UIKit.Style 1.0
import UIKit.Elements.Settings 1.0 as ElementsSettings

ElementsSettings.SettingsOverlay {
    id: dialog
    objectName: "OfflineLibraryManagement"

    readonly property OfflineLibraryViewModelInterface viewModel: PlanckGUI.views.offlineLibrary
    readonly property StreamingReAnalysisViewModelInterface reAnalysis: PlanckGUI.views.offlineReAnalysis

    Connections {
        target: dialog.viewModel

        function onShowRequested() {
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
            value: dialog.viewModel ? dialog.viewModel.storageUsedLabel : ""
        }
        ElementsSettings.Separator {}

        ElementsSettings.ValueEntry {
            objectName: "OfflineLibrary_TrackTotalEntry"
            Layout.preferredHeight: 80
            Layout.fillWidth: true
            label: (Math.scI18n ? Math.scI18n.t("Offline Track Total") : "Offline Track Total")
            value: dialog.viewModel ? dialog.viewModel.trackCount : 0
        }
        ElementsSettings.Separator {}

        ElementsSettings.ButtonsEntry {
            objectName: "OfflineLibrary_RemoveAllEntry"
            Layout.preferredHeight: 80
            Layout.fillWidth: true
            label: (Math.scI18n ? Math.scI18n.t("Remove All Tracks") : "Remove All Tracks")
            buttons: ["Remove"]
            onClicked: () => {
                if (dialog.viewModel) {
                    dialog.viewModel.requestRemoveAll()
                }
            }
        }
        ElementsSettings.Separator {}

        ElementsSettings.ButtonsEntry {
            objectName: "OfflineLibrary_ReAnalyzeEntry"
            Layout.preferredHeight: 80
            Layout.fillWidth: true
            label: "Re-analyze streaming track on deck"
            buttonHorizontalPadding: 16
            // The default disabled surface is the modal's own background
            disabledButtonSurfaceColor: Style.surface03Color
            disabledButtonTextColor: Style.disabled01Color
            buttons: dialog.reAnalysis ? dialog.reAnalysis.deckButtons : []
            onClicked: (label, index) =>
                dialog.reAnalysis.requestReAnalysis(dialog.reAnalysis.deckButtons[index].deckIndex)
        }
    }
}
