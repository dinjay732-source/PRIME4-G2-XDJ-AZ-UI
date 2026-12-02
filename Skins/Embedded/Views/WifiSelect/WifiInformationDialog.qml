import QtQuick
import QtQuick.Layouts
import Planck 1.0
import UIKit.Style 1.0
import UIKit.Elements.Settings 1.0 as ElementsSettings

ElementsSettings.SettingsOverlay {
    id: dialog
    objectName: "Wifi_InformationDialog"

    readonly property WifiController controller: Planck.librarianController.wifiController

    onClosed: controller.infoDialogVisible = false
    entries: ColumnLayout {
        spacing: 0

        Repeater {
            id: repeater
            model: dialog.controller ? dialog.controller.getSelectedModel() : 0
            delegate: ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: 32
                    verticalAlignment: Text.AlignVCenter
                    text: name || ""
                    color: Style.font02Color
                    font: Style.mainFont(40)
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: 22
                    verticalAlignment: Text.AlignVCenter
                    text: {
                        if (online) {
                            ;("Connected")
                        } else if (connected) {
                            ;("No Internet Connection")
                        } else {
                            ;("Not Connected")
                        }
                    }
                    color: {
                        if (online) {
                            Style.active01Color
                        } else if (connected) {
                            Style.systemYellow01Color
                        } else {
                            Style.disabled01Color
                        }
                    }
                    font: Style.mainFont(26)
                }

                ElementsSettings.SwitchEntry {
                    id: autoConnectEntry
                    Layout.preferredHeight: 80
                    font: Style.mainFont(26)
                    visible: favorite || false
                    label: (Math.scI18n ? Math.scI18n.t("Auto Connect") : "Auto Connect")
                    checkedExternally: autoConnect || false
                    onClicked: Planck.librarianController.wifiController.toggleAutoConnect(name)
                }

                ElementsSettings.Separator {
                    visible: strengthEntry.visible && autoConnectEntry.visible
                }
                ElementsSettings.ValueEntry {
                    id: strengthEntry
                    objectName: "Wifi_InformationDialog_StrengthEntry"
                    Layout.preferredHeight: 80
                    font: Style.mainFont(26)
                    label: (Math.scI18n ? Math.scI18n.t("Strength") : "Strength")
                    value: strength || 0
                    visible: value !== 0
                }

                ElementsSettings.Separator {
                    visible: securityEntry.visible
                }
                ElementsSettings.ValueEntry {
                    id: securityEntry
                    objectName: "Wifi_InformationDialog_SecurityEntry"
                    Layout.preferredHeight: 80
                    font: Style.mainFont(26)
                    label: (Math.scI18n ? Math.scI18n.t("Security") : "Security")
                    value: security || ""
                    visible: value !== ""
                }

                ElementsSettings.Separator {
                    visible: ipv4Entry.visible
                }
                ElementsSettings.ValueEntry {
                    id: ipv4Entry
                    Layout.preferredHeight: 80
                    font: Style.mainFont(26)
                    label: (Math.scI18n ? Math.scI18n.t("IP Version 4 Address") : "IP Version 4 Address")
                    value: ipv4 || ""
                    visible: value !== ""
                }

                ElementsSettings.Separator {
                    visible: forgetEntry.visible
                }
                ElementsSettings.ButtonsEntry {
                    id: forgetEntry
                    Layout.preferredHeight: 80
                    font: Style.mainFont(26)
                    visible: favorite || connected || false
                    label: (Math.scI18n ? Math.scI18n.t("Login Credentials") : "Login Credentials")
                    buttons: ["Forget"]
                    onClicked: label => {
                        Planck.librarianController.wifiController.forgetWifi(name)
                        dialog.close()
                    }
                }
            }
        }
    }

    Component.onDestruction: controller.infoDialogVisible = false
}
