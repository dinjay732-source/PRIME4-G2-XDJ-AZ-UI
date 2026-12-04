import QtQuick 2.0
import airQuick 1.0
import StateMap 1.0

Loader {
    id: splashscreenLoader
    anchors.fill: parent

    property url source

    active: !Planck.hasCommandLineArgument("noSplashScreen")
    sourceComponent: FocusScope {
        id: splashscreen

        AIRMouseEventBlocker {}

        property string geometryTag: `${PlanckGUI.views.isPortrait ? "_portrait" : PlanckGUI.views.isAspect16x9 ? "_16x9" : ""}`

        readonly property bool hasConfirmation: PlanckGUI.views.splashScreenController.viewModel.hasConfirmation
        readonly property bool isReady: PlanckGUI.views.splashScreenController.viewModel.isReady

		Image {
			anchors.fill: parent
			source: splashscreen.hasConfirmation && splashscreen.isReady
                ? Qt.resolvedUrl(`../img/SplashScreen_NoText${geometryTag}.png`)
                : splashscreenLoader.source
        }

        Image {
			id: overlay
			anchors.fill: parent
            visible: planckQuickView.isMainScreen &&
                source.toString().length > 0 &&
                !(splashscreen.hasConfirmation && !splashscreen.isReady)

            states: [
                State {
                    when: Planck.isInternalBuild()
                    PropertyChanges {
                        target: overlay
                        source: Qt.resolvedUrl(`../img/SplashScreen_InternalOverlay${geometryTag}.png`)
                    }
                },
                State {
                    when: Planck.isBetaBuild()
                    PropertyChanges {
                        target: overlay
                        source: Qt.resolvedUrl(`../img/SplashScreen_BetaOverlay${geometryTag}.png`)
                    }
                }
            ]
        }

        SequentialAnimation {
            running: PlanckGUI.views.splashScreenController.viewModel.isUnlocked

            PauseAnimation {
                duration: PlanckGUI.views.splashScreenController.viewModel.hasConfirmation ? 0 : 500
            }

            NumberAnimation {
                target: splashscreen
                property: "opacity"
                duration: PlanckGUI.views.splashScreenController.viewModel.hasConfirmation ? 1000 : 2000
                from: 1
                to: 0
                easing.type: Easing.OutQuad
            }

            PropertyAction {
                target: splashscreenLoader
                property: "active"
                value: false
            }
        }

        Loader {
            anchors.fill: parent
            sourceComponent: SplashScreenWithAcknowledgement {}
            active: splashscreen.hasConfirmation && splashscreen.isReady
        }
    }
}
