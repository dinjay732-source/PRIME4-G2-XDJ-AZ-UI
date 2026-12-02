import QtQuick 2.15
import QtQuick.Layouts 1.15

import EngineOS.UI.Style 1.0

import Planck 1.0

import Common
import "../../Items"
import "../Streaming"

Item {
    id: profilesLoginContent
    objectName: "profilesStreamingProviderPairingContent"

    readonly property var controller: Planck.librarianController.profilesLoginController
    readonly property var streamingInterfaceController: Planck.librarianController.streamingInterfaceController
    readonly property var provider: controller.streamingProvider

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        StreamingLogo {
            Layout.preferredWidth: 430
            Layout.preferredHeight: 100
            Layout.alignment: Qt.AlignHCenter

            provider: profilesLoginContent.provider
            imageType: StreamingLogo.Horizontal_Large
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 10
        }

        Text {
            objectName: "ConnectMessage"
            Layout.fillWidth: true
            Layout.preferredHeight: 36

            text: "Connect to your Engine DJ Profile to use " +
                (profilesLoginContent.provider ? profilesLoginContent.provider.displayName : "this service")
            color: Style.font02Color
            font: Style.fontH1
            horizontalAlignment: Text.AlignHCenter
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 10
        }

        ProfilesPairingQR {
            id: qrCode
            Layout.preferredHeight: 400
            Layout.minimumWidth: 492
            Layout.alignment: Qt.AlignHCenter
            bland: provider && provider.providerType === "AppleMusic" ? true : false
            onLoggedIn: {
                controller.selectedView = ProfilesLoginController.ProfilesSuccess
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 36

            ColumnLayout {
                anchors.fill: parent

                Text {
                    id: legacyPairingButtonTextLine1
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    Layout.topMargin: 20
                    text: (Math.scI18n ? Math.scI18n.t("Note: Existing streaming/cloud logins will be removed and tracks loaded to deck will be ejected.") : "Note: Existing streaming/cloud logins will be removed and tracks loaded to deck will be ejected.")
                    color: Style.font01Color
                    font: Style.fontH3
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    visible: profilesLoginContent.provider && (profilesLoginContent.provider.supportLegacyPairing || (String(provider.name).toUpperCase() === "TIDAL" && !root.scQuiet() && root.scScope === "tidal"))
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Alternatively, <u>press here</u> if you do not wish to use an Engine DJ Profile."
                    color: Style.font01Color
                    font: Style.fontH3
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    visible: legacyPairingButtonTextLine1.visible

                    MouseArea {
                        objectName: "legacyPairingButton"
                        anchors.fill: parent
                        onClicked: {
                            profilesLoginContent.controller.selectedView = ProfilesLoginController.Idle
                            profilesLoginContent.controller.showDialog = false
                            Analytics.log(Analytics.streamingProviderLoginNoProfile)
                            Planck.librarianController.streamingInterfaceController.showPairingDialog(
                                profilesLoginContent.provider
                            )
                        }
                    }
                }
            }
        }
    }
}
