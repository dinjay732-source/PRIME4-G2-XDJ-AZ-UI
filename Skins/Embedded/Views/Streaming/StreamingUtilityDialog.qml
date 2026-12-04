import QtQuick
import QtQuick.Layouts
import Planck 1.0
import UIKit.Style 1.0
import UIKit.Icons 1.0 as Icons
import UIKit.Elements 1.0 as Elements
import UIKit.Elements.Settings 1.0 as ElementsSettings

ElementsSettings.SettingsOverlay {
    id: dialog
    objectName: "StreamingUtility"

    readonly property StreamingProviderInterface provider: Planck.librarianController.streamingInterfaceController
        .selectedProvider
    readonly property StreamingReAnalysisViewModelInterface reAnalysis: PlanckGUI.views.streamingReAnalysis

    Connections {
        target: Planck.librarianController.streamingInterfaceController

        function onShowUtility() {
            fetchQualities()
            dialog.open()
        }

        function onHideUtility() {
            dialog.close()
        }

        function onLoggedOut() {
            dialog.close()
        }
    }

    Connections {
        target: Planck.librarianController.streamingConnectedAccountsController

        function onShowConnectedAccountsDialog() {
            dialog.close()
        }
    }

    function fetchQualities() {
        if (provider) {
            provider.fetchQualities()
        }
    }

    entries: ColumnLayout {
        spacing: 8

        Icons.ColoredImage {
            objectName: "Streaming_Utility_Logo"
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: root.scBranded(dialog.provider) ? 96 : -1
            Layout.preferredHeight: root.scBranded(dialog.provider) ? 96 : -1
            useOriginal: !!(root.scBranded(dialog.provider))
            color: Style.icon01Color
            source: dialog.provider ? (root.scBranded(dialog.provider) ? root.scIcon(root.scScope) : "qrc:/streaming/%1/Logo_Horizontal.png".arg(dialog.provider.providerType)) : ""
        }

        Item {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 16
        }

        Repeater {
            model: dialog.provider
                ? dialog.provider.configurationOptions === ""
                    ? 0
                    : JSON.parse(dialog.provider.configurationOptions)
                : 0

            ColumnLayout {
                spacing: 8
                Layout.fillWidth: true
                required property var modelData

                Elements.DropDownMenu {
                    id: dropDownMenu
                    objectName: "StreamingUtilitySelector"
                    selectedInput: modelData.selectedLabel
                    onOptionSelected: optionIndex => {
                        Planck.librarianController.streamingInterfaceController.setAccountConfigurationOption(
                            modelData.name,
                            options.get(optionIndex).value
                        )
                    }
                    options: ListModel {}
                    doneButton: null
                }

                ElementsSettings.ButtonsEntry {
                    objectName: "StreamingUtilityEntry"
                    Layout.fillWidth: true
                    label: modelData.label
                    buttons: [
                        {
                            display: modelData.selectedLabel,
                            hasDropDown: modelData.choices,
                        },
                    ]
                    onClicked: label => {
                        if (modelData.choices) {
                            dropDownMenu.options.clear()
                            modelData.choices.forEach(choice => {
                                dropDownMenu.options.append({
                                    optionName: choice.label,
                                    value: choice.value,
                                })
                            })
                            dropDownMenu.visible = true
                        } else {
                            Planck.librarianController.streamingInterfaceController.setAccountConfigurationOption(
                                modelData.name,
                                "triggered"
                            )
                        }
                    }
                }
                ElementsSettings.Separator {}
            }
        }

        ElementsSettings.ButtonsEntry {
            objectName: "ClearDataEntry"
            label: (Math.scI18n ? Math.scI18n.t("Clear Waveform/Cue/Loop data") : "Clear Waveform/Cue/Loop data")
            buttons: ["Clear"]
            onClicked: label => Planck.librarianController.streamingInterfaceController.displayClearDatabase()
        }
        ElementsSettings.Separator {}

        ElementsSettings.ButtonsEntry {
            objectName: "ReAnalyzeEntry"
            label: "Re-analyze streaming track on deck"
            buttonHorizontalPadding: 16
            // The default disabled surface is the modal's own background
            disabledButtonSurfaceColor: Style.surface03Color
            disabledButtonTextColor: Style.disabled01Color
            buttons: dialog.reAnalysis ? dialog.reAnalysis.deckButtons : []
            onClicked: (label, index) =>
                dialog.reAnalysis.requestReAnalysis(dialog.reAnalysis.deckButtons[index].deckIndex)
        }
        ElementsSettings.Separator {}

        ElementsSettings.ButtonsEntry {
            objectName: "AccountEntry"
            label: (Math.scI18n ? Math.scI18n.t("Account") : "Account")
            buttons: ["Log out"]
            onClicked: label => {
                Planck.getProperty("/Client/Librarian/Streaming/LogoutSpinner").translator.state = true
                Planck.librarianController.streamingInterfaceController.displayLogout(dialog.provider)
            }
            attachment: Elements.BusyIndicator {
                running: Planck.getProperty("/Client/Librarian/Streaming/LogoutSpinner").translator.state
                visible: running
            }
        }
        ElementsSettings.Separator {
            visible: authorizeForOfflineEntry.visible
        }
        OfflineLibraryAuthorizationEntry {
            id: authorizeForOfflineEntry
            provider: dialog.provider
            visible: dialog && dialog.provider && dialog.provider.supportsOfflineLibrary
        }
    }
    Component.onCompleted: dialog.fetchQualities()
}
