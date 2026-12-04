import QtQuick 2.0
import airQuick 1.0
import Planck 1.0
import StateMap 1.0

import EngineOS.UI.Style 1.0
import "../../Items"
import "../../Items/Base"

Loader {
    id: service
    objectName: "StreamingPairingDialogLoader"

    property QObjProperty pShowPairingPanel: Planck.getProperty("/Client/Librarian/Streaming/ShowPairingPanel")
    property bool showLoginPanel: pShowPairingPanel &&
        pShowPairingPanel.translator &&
        pShowPairingPanel.translator.state

    property int timeLeft: -1

    readonly property StreamingInterfaceController controller: Planck.librarianController.streamingInterfaceController
    property StreamingProviderInterface provider: null

    readonly property QObjProperty pSystemTestsRunning: Planck.getProperty("/QmlTesting/StartSystemTest")
    readonly property bool systemTestRunning: pSystemTestsRunning.translator && pSystemTestsRunning.translator.state

    anchors.fill: parent
    visible: showLoginPanel

    onVisibleChanged: {
		if(!visible && service.provider && !service.provider.loggedIn && controller.selectedProvider === service.provider) {
            controller.cancelPairing()
            controller.restorePreviouslySelectedSource()
        }
    }

    sourceComponent: OverlayWithHeader {
        id: pairing
        objectName: "StreamingPairingDialog"
        anchors.fill: parent
        decorator: ""
        pShow: service.pShowPairingPanel

        Connections {
            target: service.controller
            function onShowPairingDialog(provider) {
				if (root.scCarries(provider) && root.scQuiet()) return
                service.timeLeft = -1
                service.provider = provider
                pShow.translator.state = true
            }
            function onLoginSuccessful() {
                pShow.translator.state = false
            }
        }

        contentComponent: Item {
            readonly property string hint: systemTestRunning && codeText.text && activationLink.text
                ? `${service.provider ? service.provider.displayName : ""} requests the code "${codeText.text}" to be activated via ${activationLink.text}.`
                : ""
            onHintChanged: console.info(hint)

            MouseArea {
                anchors.fill: parent
                onPressed: mouse => {
                    mouse.accepted = false
                    forceActiveFocus()
                }
            }

            Connections {
                target: service.provider
                function onLoginSucceeded() {
                    spinner.running = false
                }
            }

            Connections {
                target: service.controller
                function onPairingCode(code) {
                    codeText.text = code
                }
                function onPairingError(errorMessage) {
                    pShow.translator.state = false
                    spinner.running = false
                }
                function onPairingURI(pairingURI) {
                    activationLink.text = pairingURI
                } // yes overriding the binding is intended.
                function onPairingCountdown(timeLeft) {
                    service.timeLeft = timeLeft
                }
            }

            FocusScope {
                anchors.horizontalCenter: parent.horizontalCenter
                y: activeFocus ? -120 : 0
                width: layout.width
                height: layout.height

                Behavior on y {
                    NumberAnimation {
                        duration: 150
                    }
                }

                Column {
                    id: layout
                    spacing: 20

                    StreamingLogo {
                        objectName: "StreamingPairingDialogLogo"
                        width: 430
                        height: 100
                        anchors.horizontalCenter: parent.horizontalCenter

                        color: Style.icon01Color
                        provider: service.provider
                        imageType: StreamingLogo.ImageType.Horizontal_Large
                    }

                    PairingMessageText {
                        id: messageOne
                        text: (Math.scI18n ? Math.scI18n.t("Using a web browser on your mobile device or computer, please go to:") : "Using a web browser on your mobile device or computer, please go to:")
                        font: Style.fontH1
                    }

                    PairingMessageText {
                        id: activationLink
                        objectName: "StreamingPairingDialogActivationLink"
                        text: service.provider ? service.provider.activationLink : ""
                        font: Style.fontTitle
                    }

                    PairingMessageText {
                        id: messageTwo
                        text: (Math.scI18n ? Math.scI18n.t("and use the code below to activate this device.") : "and use the code below to activate this device.")
                        font: Style.fontH1
                    }

                    Item {
                        height: 2
                        width: 2
                    }

                    PairingMessageText {
                        id: codeText
                        objectName: "StreamingPairingDialogCodeText"
                        text: ""
                        font: Style.fontDisplay
                    }

                    Item {
                        height: 2
                        width: 2
                    }

                    Row {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            horizontalCenterOffset: spinner.visible ? spinner.width / 2 : 0
                        }

                        Spinner {
                            id: spinner
                            anchors.verticalCenter: parent.verticalCenter
                            width: 40
                            height: 40
                            visible: opacity > 0
                            opacity: running ? 1 : 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 150
                                }
                            }
                        }
                    }

                    PairingMessageText {
                        id: messageThree
                        visible: service.timeLeft >= 0
                        text: `Code expires in ${service.timeLeft} seconds.`
                        font: Style.fontH1
                    }

                    PairingMessageText {
                        id: messageFour
                        visible: service.timeLeft >= 0
                        text: (Math.scI18n ? Math.scI18n.t("The pairing process may require a short wait time after approval.") : "The pairing process may require a short wait time after approval.")
                        font: Style.fontH1
                    }
                }
            }
        }
    }
}
