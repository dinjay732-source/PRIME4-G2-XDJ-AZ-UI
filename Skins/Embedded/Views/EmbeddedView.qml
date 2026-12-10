import QtQuick 2.0
import QtQuick.Window 2.15
import Planck 1.0
import StateMap 1.0
import airQuick 1.0
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0
import EngineOS.UI.CompositeControls 1.0
import UIKit.Compounds 1.0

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
        padModeSelectVisible ||
        librarySearchScreen.active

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

    readonly property LibraryViewModelInterface libraryViewModel: PlanckGUI.views.libraryViewModel
    readonly property SearchViewModel librarySearchViewModel: libraryViewModel ? libraryViewModel.searchViewModel : null
    readonly property SortViewModel librarySearchSortViewModel: libraryViewModel
        ? libraryViewModel.searchSortViewModel
        : null
    readonly property bool librarySearchOpen: librarySearchViewModel
        ? librarySearchViewModel.isOpen && !PlanckGUI.views.isPortrait
        : false

    property bool startupSourceHold: true
    Timer {
        id: startupSourceHoldTimer
        interval: 6000
        running: true
        repeat: false
        onTriggered: startupSourceHold = false
    }

    onCurrentDeviceChanged: {
        if (currentCollectionCategory === CollectionCategoryPlanck ||
            currentCollectionCategory === CollectionCategoryOfflineLibrary) {
            if (startupSourceHold) {
                pShowBrowseView.translator.state = false
                pSelectDatabaseSource.translator.state = true
                return
            }
            if (currentDevice.length > 0) {
                pShowBrowseView.translator.state = true
            } else {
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
        showBrowerViewStemsRenderIndicator: Config.device.hasSideScreens || (typeof root !== "undefined" && !!root && !!root.scStemStreamed)
        height: base.showLibraryView ? 0 : 80
        visible: height > 0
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

    QtObject {
        id: libraryPreview

        readonly property var viewModel: PlanckGUI.views.libraryViewModel
            ? PlanckGUI.views.libraryViewModel.previewViewModel
            : null

        readonly property bool libraryOnScreen: libraryViewLoader.visible ||
            (PlanckGUI.views.performanceViewController &&
                PlanckGUI.views.performanceViewController.libraryView &&
                PlanckGUI.views.performanceViewController.libraryView.visible)
    }

    ActionTranslatorStateChangeNotifier {
        prop: Planck.getProperty("/GUI/Scripted/ToggleTrackPreview")
        enabled: libraryPreview.viewModel !== null &&
            PlanckGUI.views.libraryViewModel &&
            PlanckGUI.views.libraryViewModel.usesNewLibraryUI &&
            libraryPreview.libraryOnScreen

        onChanged: {
            if (libraryPreview.viewModel) {
                libraryPreview.viewModel.toggle()
            }
        }
    }

    Connections {
        target: libraryPreview.viewModel

        function onLoadFailed() {
            PlanckGUI.views.prompts.post({
                id: "FileMissing",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Failed to load track") : "Failed to load track"),
                message: (Math.scI18n ? Math.scI18n.t("File unavailable.") : "File unavailable."),
                options: Prompt.Ok,
            })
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
            objectName: "OneLibraryView"
            anchors.fill: parent
            tracklistViewModel: base.libraryViewModel ? base.libraryViewModel.tracklistViewModel : null
            playlistViewModel: base.libraryViewModel ? base.libraryViewModel.playlistViewModel : null
            previewViewModel: base.libraryViewModel ? base.libraryViewModel.previewViewModel : null
            showDeckInfos: !Config.device.hasSideScreens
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

    // Step 2 perf telemetry only: uninstantiated unless debug_telemetry=1 or /tmp/enginex-debug.
    Loader {
        id: scPerfTelemetry
        active: typeof root !== "undefined" && !!root && !!root.scShadowDebug
        sourceComponent: scPerfTelemetryComp
    }
    Component {
        id: scPerfTelemetryComp
        Item {
            id: pt
            visible: false
            property real lastSwap: 0
            property var lswPending: null
            property var prevIdx: ({D: -1, L: -1, R: -1})
            property real gSecStart: 0
            property real gPrevSwap: 0
            property real gMaxDt: 0
            property int gOver33: 0
            property int gFrames: 0
            property int gJogTicks: 0
            property int gMutBase: 0
            property bool gSawShift: false
            property int gLastDeck: 0
            function tr(p) { const o = Planck.getProperty(p); return o && o.translator ? o.translator : null }
            readonly property var pDeckL: tr("/GUI/Decks/Deck/Layer")
            readonly property var pLeftL: tr("/GUI/Decks/DeckLeft/Layer")
            readonly property var pRightL: tr("/GUI/Decks/DeckRight/Layer")
            readonly property var pJog1: tr("/Engine/Deck1/ExternalScratchWheelPhaseMove")
            readonly property var pJog2: tr("/Engine/Deck2/ExternalScratchWheelPhaseMove")
            readonly property var pJog3: tr("/Engine/Deck3/ExternalScratchWheelPhaseMove")
            readonly property var pJog4: tr("/Engine/Deck4/ExternalScratchWheelPhaseMove")
            readonly property var pOff1F: tr("/Engine/Deck1/Track/OffsetPhaseForward")
            readonly property var pOff1B: tr("/Engine/Deck1/Track/OffsetPhaseBackward")
            readonly property var pOff2F: tr("/Engine/Deck2/Track/OffsetPhaseForward")
            readonly property var pOff2B: tr("/Engine/Deck2/Track/OffsetPhaseBackward")
            readonly property var pOff3F: tr("/Engine/Deck3/Track/OffsetPhaseForward")
            readonly property var pOff3B: tr("/Engine/Deck3/Track/OffsetPhaseBackward")
            readonly property var pOff4F: tr("/Engine/Deck4/Track/OffsetPhaseForward")
            readonly property var pOff4B: tr("/Engine/Deck4/Track/OffsetPhaseBackward")
            Component.onCompleted: {
                if (typeof root !== "undefined" && root && root.scSyncPerfDebug) root.scSyncPerfDebug()
                if (pDeckL) prevIdx.D = pDeckL.index
                if (pLeftL) prevIdx.L = pLeftL.index
                if (pRightL) prevIdx.R = pRightL.index
            }
            onPDeckLChanged: if (pDeckL && prevIdx.D < 0) prevIdx.D = pDeckL.index
            onPLeftLChanged: if (pLeftL && prevIdx.L < 0) prevIdx.L = pLeftL.index
            onPRightLChanged: if (pRightL && prevIdx.R < 0) prevIdx.R = pRightL.index
            function activeGridDeck() {
                const ed = PlanckGUI.views.beatGridEditor(planckQuickView.screenLocation)
                if (ed && ed.isOpen) {
                    const st = ed.currentDeckState
                    if (st && st.deckNumber > 0) return st.deckNumber
                    return 1
                }
                for (let d = 1; d <= 4; d++) {
                    const bp = tr("/GUI/TrackDeckEditBPM" + d)
                    if (bp && bp.state) return d
                }
                return 0
            }
            function onLayer(side, t) {
                if (!t || !root.scShadowDebug) return
                const to = t.index, from = prevIdx[side]
                prevIdx[side] = to
                if (from < 0 || from === to) return
                const now = Date.now()
                const pr = tr("/GUI/Scripted/EngineXLayerPress")
                const age = pr ? root.scPerfPressAge(now, pr.value) : -1
                let t0, setMs, src
                if (age >= 0) {
                    pr.value = 0
                    t0 = now - age; setMs = age; src = "btn"
                } else {
                    t0 = (lastSwap > 0 && now - lastSwap < 5000) ? lastSwap : now
                    setMs = Math.max(0, Math.round(now - t0)); src = "ui"
                }
                lswPending = {side: side, from: from, to: to, t0: t0, set: setMs, src: src}
            }
            function noteJog(d) { if (activeGridDeck() === d) gJogTicks++ }
            function noteOff(d, t) { if (t && t.state && activeGridDeck() === d) gSawShift = true }
            Connections { target: pt.pDeckL; ignoreUnknownSignals: true; function onIndexChanged() { pt.onLayer("D", pt.pDeckL) } }
            Connections { target: pt.pLeftL; ignoreUnknownSignals: true; function onIndexChanged() { pt.onLayer("L", pt.pLeftL) } }
            Connections { target: pt.pRightL; ignoreUnknownSignals: true; function onIndexChanged() { pt.onLayer("R", pt.pRightL) } }
            Connections { target: pt.pJog1; ignoreUnknownSignals: true; function onValueChanged() { pt.noteJog(1) } }
            Connections { target: pt.pJog2; ignoreUnknownSignals: true; function onValueChanged() { pt.noteJog(2) } }
            Connections { target: pt.pJog3; ignoreUnknownSignals: true; function onValueChanged() { pt.noteJog(3) } }
            Connections { target: pt.pJog4; ignoreUnknownSignals: true; function onValueChanged() { pt.noteJog(4) } }
            Connections { target: pt.pOff1F; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(1, pt.pOff1F) } }
            Connections { target: pt.pOff1B; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(1, pt.pOff1B) } }
            Connections { target: pt.pOff2F; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(2, pt.pOff2F) } }
            Connections { target: pt.pOff2B; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(2, pt.pOff2B) } }
            Connections { target: pt.pOff3F; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(3, pt.pOff3F) } }
            Connections { target: pt.pOff3B; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(3, pt.pOff3B) } }
            Connections { target: pt.pOff4F; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(4, pt.pOff4F) } }
            Connections { target: pt.pOff4B; ignoreUnknownSignals: true; function onStateChanged() { pt.noteOff(4, pt.pOff4B) } }
            Connections {
                target: pt.Window.window
                ignoreUnknownSignals: true
                function onFrameSwapped() {
                    const now = Date.now()
                    const d4 = !Config.device.isPlayer
                    if (pt.lswPending) {
                        const p = pt.lswPending; pt.lswPending = null
                        const pvc = PlanckGUI.views.performanceViewController
                        const ev = {
                            side: p.side, from: p.from, to: p.to,
                            ms: Math.max(0, Math.round(now - p.t0)), set: p.set, src: p.src,
                            d4: d4, copy: root.scPerfCopyCount(),
                            pads: !!(pvc && pvc.padViewController && pvc.padViewController.visible),
                            prx: !!(pvc && pvc.deckController && pvc.deckController.useLayoutProxyDeck)
                        }
                        root.scPerfEmit(root.scPerfLayerLine(ev), Object.assign({act: "perf-layer"}, ev))
                    }
                    const gd = pt.activeGridDeck()
                    if (gd > 0) {
                        if (root.scPerfGridShift) pt.gSawShift = true
                        if (pt.gSecStart <= 0 || gd !== pt.gLastDeck) {
                            pt.gSecStart = now; pt.gPrevSwap = now; pt.gMaxDt = 0; pt.gOver33 = 0
                            pt.gFrames = 0; pt.gJogTicks = 0; pt.gSawShift = !!root.scPerfGridShift
                            pt.gMutBase = root.scPerfGridMut; pt.gLastDeck = gd
                        } else {
                            const dt = now - pt.gPrevSwap
                            if (dt > pt.gMaxDt) pt.gMaxDt = dt
                            if (dt > 33) pt.gOver33++
                            pt.gFrames++
                            pt.gPrevSwap = now
                            if (now - pt.gSecStart >= 1000) {
                                const mut = root.scPerfGridMut - pt.gMutBase
                                const act = pt.gJogTicks > 0 ? "jog" : (pt.gSawShift ? "shift" : (mut > 0 ? "edit" : "idle"))
                                const ev = {
                                    d: gd, act: act, max: Math.round(pt.gMaxDt), o33: pt.gOver33, fps: pt.gFrames,
                                    bg: typeof mainViewLayoutResponsiveWaveforms !== "undefined" && !!mainViewLayoutResponsiveWaveforms && !!mainViewLayoutResponsiveWaveforms.visible,
                                    d4: d4, copy: root.scPerfCopyCount(), j: pt.gJogTicks
                                }
                                root.scPerfEmit(root.scPerfGridLine(ev), Object.assign({}, ev, {mode: ev.act, act: "perf-grid"}))
                                pt.gSecStart = now; pt.gMaxDt = 0; pt.gOver33 = 0; pt.gFrames = 0
                                pt.gJogTicks = 0; pt.gSawShift = !!root.scPerfGridShift; pt.gMutBase = root.scPerfGridMut
                            }
                        }
                    } else if (pt.gSecStart > 0) {
                        pt.gSecStart = 0; pt.gPrevSwap = 0; pt.gLastDeck = 0
                    }
                    pt.lastSwap = now
                }
            }
        }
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

    Loader {
        id: librarySearchScreen
        z: ZValues.Modal
        anchors.fill: parent
        active: base.showLibraryView && base.librarySearchOpen
        sourceComponent: SearchScreen {
            searchViewModel: base.librarySearchViewModel
            sortViewModel: base.librarySearchSortViewModel
        }
    }

    ActionTranslatorStateChangeNotifier {
        prop: Planck.getProperty("/Qml/CloseCurrentDialog")
        enabled: librarySearchScreen.active
        onChanged: librarySearchScreen.item.back()
    }

    DspUpgrade {}

    QmlStateNode {
        ControlFocusNode {
            trackListEmpty: responsiveBrowseView.trackListEmpty
            trackListCollectionController: responsiveBrowseView.trackListCollectionController
            trackListObject: responsiveBrowseView.trackListObject
            browseViewObject: responsiveBrowseView.browseViewObject
            librarySearchVisible: librarySearchScreen.active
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
        hasFullScreenGradient: false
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
        Planck.librarianController.devicesController.isQmlReadyForDeviceAutoSelection = false

        if (PlanckGUI.views.splashScreenController.viewModel.isUnlocked) {
            pShowBrowseView.translator.state = false
            pSelectDatabaseSource.translator.state = true

            if (numberOfConnectedDevices === 1) {
                var pAskToLoadProfile = Planck.getProperty("/GUI/AskToLoadProfile")
                if (pAskToLoadProfile && pAskToLoadProfile.translator) {
                    pAskToLoadProfile.translator.state = true
                }
            }
        }
    }
}
