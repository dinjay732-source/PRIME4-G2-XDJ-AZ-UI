import QtQuick 2.0
import Planck 1.0
import StateMap 1.0
import airQuick 1.0
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0
import EngineOS.UI.CompositeControls 1.0

import Common

import Embedded
import "EngineConnect"
import "LibraryView"
import "MainView"
import "MainView/Fx"
import "MixerMenu"
import "RecordingView"
import "JM08For3rdParty"
import "DeckInfos"
import "DeckPicker"
import "RemoteDeckPicker"
import "../StateNodes"
import "../PropertyFilter"

EmbeddedBase {
    id: base
    additionalOpenDialogs: (engineConnect.item && engineConnect.item.visible) ||
        (remoteDeck.item && remoteDeck.item.shown) ||
        loadToDeckMenu.shown ||
        (selectPlaylistDeckMenu.item && selectPlaylistDeckMenu.item.shown) ||
        (recordingView.item && recordingView.item.shown) ||
        PlanckGUI.views.controlCenter.isOpen ||
        (beatGridEditView.item && beatGridEditView.item.visible) ||
        touchFxView.isVisible ||
        (outputEQOverlay.item && outputEQOverlay.item.shown) ||
        (mixerMenuLoader.item && mixerMenuLoader.item.shown) ||
        (sweepFxSelectCarousel.item && sweepFxSelectCarousel.item.visible) ||
        (transitionFxSelectCarousel.item && transitionFxSelectCarousel.item.visible) ||
        padModeSelectVisible

    readonly property string currentCollectionCategory: Planck.getProperty("/Client/Librarian/CollectionCategories")
        .translator.string

    readonly property QObjProperty pSelectDatabaseSource: Planck.getProperty("/GUI/SelectDatabaseSource")
    readonly property int numberOfConnectedDevices: Planck.librarianController.devicesController
        .deviceModelCountObserver.count
    readonly property bool devicesConnected: numberOfConnectedDevices > 0
    onNumberOfConnectedDevicesChanged: {
        if (currentCollectionCategory === CollectionCategoryPlanck &&
            numberOfConnectedDevices > 0 &&
            currentDevice.length < 1 &&
            !pSelectDatabaseSource.translator.state) {
            pSelectDatabaseSource.translator.state = true
        }
    }

    readonly property QObjProperty pCurrentDevice: Planck.getProperty(
        "/Client/Librarian/DevicesController/CurrentDevice"
    )
    readonly property string currentDevice: pCurrentDevice && pCurrentDevice.translator
        ? pCurrentDevice.translator.string
        : ""
    readonly property bool failToLoginEaasSource: Planck.librarianController.devicesController.failToLoginEaasSource
    readonly property bool suppressFxPopups: base.dialogOpen || root.foregroundHasChildren

    property alias browser: responsiveBrowseView

    readonly property bool showLibraryView: !Planck.librarianController.browserSourceControllerPtr().usesLegacyUI

    onCurrentDeviceChanged: {
        if (currentCollectionCategory === CollectionCategoryPlanck ||
            currentCollectionCategory === CollectionCategoryOfflineLibrary) {
            if (currentDevice.length > 0) {
                pShowBrowseView.translator.state = true
            } else {
                if (numberOfConnectedDevices > 0) Planck.librarianController.devicesController.autoSelectDevice()
                if (currentDevice.length > 0) { pShowBrowseView.translator.state = true; return }
                if (!failToLoginEaasSource && !(() => { for (let i = 1; i <= 4; i++) { const p = Planck.getProperty("/Engine/Deck" + i + "/PlayState"); if (p && p.translator && p.translator.state) return true } return false })()) {
                    pShowBrowseView.translator.state = false
                    pSelectDatabaseSource.translator.state = true
                }
            }
        }
    }

    readonly property QObjProperty pPlaylistDeckActive: Planck.getProperty("/Client/Librarian/PlaylistDeck/Active")

    readonly property ControllerConnectionHandler controllerConnectionHandler: PlanckGUI.controllerConnectionHandler
    readonly property bool controllerConnected: controllerConnectionHandler &&
        controllerConnectionHandler.isControllerConnected

    property int sourceScreenTopOffset: libraryViewLoader.item && libraryViewLoader.active
        ? libraryViewLoader.item.statusBarHeight
        : statusBar.height
    sourceScreenViewOffset: Qt.point(responsiveBrowseView.sideBarWidth + 4, sourceScreenTopOffset)

    readonly property bool padModeSelectVisible: mainViewLayoutResponsiveWaveforms.padModeSelectVisible ?? false

    readonly property bool canToggleBrowseView: !Config.device.hasSideScreens ||
        PlanckGUI.views.performanceViewController.deckController.deckStyle !== PerformanceViewDeckInterface.Classic

    Repeater {
        model: decks.length

        Item {
            PlayFilter {
                deckIndex: parseInt(root.decks[index])
            }
        }
    }

    LegacyStatusBar {
        id: statusBar
        objectName: "StatusBar"
        z: 1
        width: parent.width
        showCollectionControl: canToggleBrowseView
        showTouchFxControl: Config.device.hasSideScreens
        showBrowerViewStemsRenderIndicator: Config.device.hasSideScreens || (typeof root !== "undefined" && !!root && !root.scIsAZ04 && !!root.scStemStreamed)
        height: base.showLibraryView ? 0 : 80
    }

    Component {
        id: microDecks

        DeckTabs {
            objectName: "Deck_Infos"
            height: 80
            viewController: PlanckGUI.views.libraryDecksTabViewController
            deckController: PlanckGUI.views.performanceViewController.deckController
            isTouchable: false
        }
    }

    Loader {
        id: libraryViewLoader
        anchors {
            left: parent.left
            right: parent.right
            top: statusBar.bottom
            bottom: parent.bottom
        }
        active: base.showLibraryView
        visible: active && !parent.playerViewVisible && PlanckGUI.views.controlCenter.dragPosition !== 1
        sourceComponent: LibraryView {
            anchors.fill: parent
            tracklistViewModel: PlanckGUI.views.libraryViewModel
                ? PlanckGUI.views.libraryViewModel.tracklistViewModel
                : null

            playlistViewModel: PlanckGUI.views.libraryViewModel
                ? PlanckGUI.views.libraryViewModel.playlistViewModel
                : null
        }
    }

    ResponsiveBrowser {
        id: responsiveBrowseView
        visible: !parent.playerViewVisible && PlanckGUI.views.controlCenter.dragPosition !== 1 && !showLibraryView
        anchors {
            left: parent.left
            right: parent.right
            top: statusBar.bottom
            bottom: parent.bottom
        }
        deckInfoSourceComponent: Config.device.hasSideScreens ? undefined : microDecks
        showBrowseViewFiltersPanel: false
        mainFXView: Config.device.hasSideScreens && planckQuickView.isMainScreen
            ? PlanckGUI.views.performanceViewController.mainFXView
            : null
        suppressFxPopups: base.suppressFxPopups
    }

    Loader {
        readonly property bool fxViewEnabled: Planck.getProperty("/GUI/FxViewEnabled").translator.state &&
            !Config.device.hasDJFxDisplays

        id: fxView
        height: 72
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            bottomMargin: 1
        }
        active: Config.ui.hasDJFxUI && !Config.device.hasSideScreens
        visible: fxView.active && fxView.fxViewEnabled && parent.playerViewVisible

        sourceComponent: FxView {
            suppressPopups: base.dialogOpen || root.foregroundHasChildren
        }
    }

    LoadOverlay {
        id: loadToDeckMenu
        objectName: "TrackLoadOverlay"
        z: ZValues.Overlay
        anchors.fill: parent
        view: PlanckGUI.views.trackLoadOverlayView
    }

    Loader {
        id: selectPlaylistDeckMenu
        z: ZValues.Overlay
        anchors.fill: parent
        active: Config.device.isConsole && !!PlanckGUI.views.playlistDeck
        sourceComponent: LoadOverlay {
            objectName: "PlaylistLoadOverlay"
            view: PlanckGUI.views.playlistDeck.selectDeck
        }
    }

    Loader {
        id: recordingView
        z: ZValues.Overlay
        anchors.fill: parent
        active: Config.device.isConsole
        sourceComponent: RecordingView {}
    }

    Loader {
        id: remoteDeck
        z: ZValues.Overlay
        anchors.fill: parent
        active: (Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0)
        sourceComponent: RemoteDeckPicker {}
    }

    Loader {
        id: engineConnect
        z: ZValues.Overlay
        anchors.fill: parent
        active: (Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0)
        sourceComponent: EngineConnect {}
    }

    Loader {
        id: beatGridEditView
        z: ZValues.Overlay
        anchors.fill: parent
        sourceComponent: BeatGridEditView {}
    }

    TouchFxViewLoader {
        id: touchFxView
        anchors.fill: parent
        z: ZValues.Overlay
    }

    SweepFxSelectCarousel {
        id: sweepFxSelectCarousel
        z: ZValues.Overlay
    }

    TransitionFxSelectCarousel {
        id: transitionFxSelectCarousel
        z: ZValues.Overlay
    }

    Loader {
        id: outputEQOverlay
        z: ZValues.Overlay
        anchors.fill: parent
        active: !!PlanckGUI.views.getOutputEQ() && !PlanckGUI.views.mixerMenu
        sourceComponent: OutputEQOverlay {}
    }

    Loader {
        id: mixerMenuLoader
        z: ZValues.Overlay
        anchors.fill: parent
        active: !!PlanckGUI.views.mixerMenu
        sourceComponent: MixerMenu {}
    }

    DspUpgrade {}

    QmlStateNode {
        ControlFocusNode {
            trackListEmpty: responsiveBrowseView.trackListEmpty
            trackListCollectionController: responsiveBrowseView.trackListCollectionController
            trackListObject: responsiveBrowseView.trackListObject
            browseViewObject: responsiveBrowseView.browseViewObject
            onBoardingWizardVisible: PlanckGUI.views.onBoardingController &&
                PlanckGUI.views.onBoardingController.onboardingScreenShown
        }

        EmbeddedCloseCurrentDialogStateProperty {}
        CloseCurrentDialogAndShowBrowseViewStateProperty {}

        StateProperty {
            name: "DspUpgrade"
            translatorType: 1
            Component.onCompleted: translator.state = false
        }

        StateProperty {
            name: "DspUpgradeProgress"
            translatorType: 0 // NormalizedFloat
            Component.onCompleted: {
                translator.format = "%.0f"
                translator.minimum = 0.0
                translator.maximum = 100.0
                translator.value = 0.0
            }
        }
    }

    JM08For3rdParty {}
    DeckPicker {
        z: ZValues.Overlay
    }

    ControlCenter {
        id: controlCenter
    }
    ControlCenterBlend {}

    MainViewResponsiveWaveforms {
        id: mainViewLayoutResponsiveWaveforms

        anchors {
            left: parent.left
            right: parent.right
            top: statusBar.bottom
            bottom: parent.bottom
        }

        visible: canToggleBrowseView && playerViewVisible && PlanckGUI.views.controlCenter.dragPosition !== 1
        control: PlanckGUI.views.performanceViewController
        suppressFxPopups: base.suppressFxPopups
    }

    CommonMessageBoxHandlers {
        RecordingPreventsPlaylistDeckMessageBox {}
        LowBatteryWarningMessageBox {}
        RecInterruptedDialog {}
        LayerBDisableDialog {
            readonly property QObjProperty pDeck2SongLoaded: Planck.getProperty("/Engine/Deck2/Track/SongLoaded")
            readonly property QObjProperty pDeck3SongLoaded: Planck.getProperty("/Engine/Deck3/Track/SongLoaded")
            readonly property QObjProperty pDeck4SongLoaded: Planck.getProperty("/Engine/Deck4/Track/SongLoaded")

            readonly property bool deck2SongLoaded: pDeck2SongLoaded && pDeck2SongLoaded.translator
                ? pDeck2SongLoaded.translator.state
                : false
            readonly property bool deck3SongLoaded: pDeck3SongLoaded && pDeck3SongLoaded.translator
                ? pDeck3SongLoaded.translator.state
                : false
            readonly property bool deck4SongLoaded: pDeck4SongLoaded && pDeck4SongLoaded.translator
                ? pDeck4SongLoaded.translator.state
                : false

            enabled: Config.device.isPlayer ? deck2SongLoaded : deck3SongLoaded || deck4SongLoaded
            warningMessage: (Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0)
                ? "Switching to single layer mode will<br/>remove any tracks from Layer B."
                : "Switching to 2 deck mode will remove<br/>any tracks from decks 3 and 4."
        }
    }

    Component.onCompleted: {
        Planck.librarianController.devicesController.checkAllDevicesForFirmwareUpdate()
        Planck.librarianController.devicesController.isQmlReadyForDeviceAutoSelection = true

        if (PlanckGUI.views.splashScreenController.viewModel.isUnlocked) {
            Planck.librarianController.devicesController.autoSelectDevice()

            if (numberOfConnectedDevices === 1) {
                var pAskToLoadProfile = Planck.getProperty("/GUI/AskToLoadProfile")
                if (pAskToLoadProfile && pAskToLoadProfile.translator) {
                    pAskToLoadProfile.translator.state = true
                }
            }
        }
    }
}
