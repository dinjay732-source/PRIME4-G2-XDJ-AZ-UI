import QtQuick

import airQuick 1.0
import EngineOS.UI.Style
import Planck

AIRTouchListSwipeAction {
    id: swipeAction

    required property bool trackLoadPossible
    required property int rowIndex

    readonly property SwipeActionProviderInterface actionProvider: PlanckGUI.views.swipeActionProvider
    property list<SwipeActionInterface> leftActions: actionProvider.leftActions(row)

    function refreshActions() {
        if (!swipeAction.commitAnimating) {
            leftActions = actionProvider.leftActions(row)
        }
    }

    Connections {
        target: actionProvider
        function onActionsChanged() {
            swipeAction.refreshActions()
        }
    }
    onCommitAnimatingChanged: {
        if (!swipeAction.commitAnimating) {
            textCommitValid = ""
            textCommitInvalid = ""
            swipeAction.refreshActions()
        }
    }
    Connections {
        target: row
        function onModelDataChanged() {
            swipeAction.refreshActions()
        }
    }

    property bool scStemBusy: false
    readonly property bool scStem: !(typeof trackList !== "undefined" && trackList && trackList.isStemsList) && !Planck.librarianController.devicesController.isCurrentDeviceNetworkDrive && ((row.isStreamingTrack || row.streamingProviderName || /^streaming:\/\//i.test(String(row.modelData && row.modelData.uri || ""))) ? !(typeof root !== "undefined" && root && root.scScope === "tidal" && root.scTidalLoggedIn) && (row.modelData && row.modelData.uri ? /^streaming:\/\/TIDAL\/Track\/\d+$/.test(String(row.modelData.uri)) : !!(row.modelData && row.modelData.trackId > 0 && Planck.librarianController && Planck.librarianController.collectionController && Planck.librarianController.collectionController.getTrackUrisFromUniversalIds && /(?:^|[?&\r\n])uri=streaming:\/\/TIDAL\/Track\/(\d+)(?:#streaming%3A%2F%2FTIDAL%2FTrack%2F\1)?(?:$|[\r\n])/.test(String(Planck.librarianController.collectionController.getTrackUrisFromUniversalIds([row.modelData.trackId]) || "")))) : !(typeof root !== "undefined" && root && root.scIsAZ04) && !!(row.modelData && row.modelData.trackId > 0)) && !leftActions.some(action => /stem/i.test(String(action.display && action.display.label || "")))
    readonly property int scDeck: root.scSwipeDeck(false)
    function scLabel(s) { return scDeck > 0 ? String(s).replace(/\d+/, scDeck) : s }
    readonly property list<string> actionLabels: leftActions.map(action => /^stems?$/i.test(String(action.display && action.display.label || "")) ? root.scT("Stems") : scLabel(action.display.label)).concat(scStem ? [root.scT("Stems")] : [])
    readonly property list<string> actionCommitMessages: leftActions.map(action => /^stems?$/i.test(String(action.display && action.display.label || "")) ? root.scT(scStemBusy ? "Please wait..." : "Stems") : scLabel(action.display.commitMessage)).concat(scStem ? [root.scT(scStemBusy ? "Please wait..." : "Stems")] : [])
    readonly property list<color> actionColors: leftActions.map(action => action.display.color).concat(scStem ? [Style.systemBlue01Color] : [])
    readonly property string primaryActionBlockMessages: (leftActions.length && leftActions[0].display.blockMessage) ||
        ""

    enabled: leftActions.length > 0 && trackLoadPossible

    actionColor: Style.active02Color
    warningColor: Style.systemBlue01Color
    commitHintColor: Style.fontStaticBrightColor
    buttonColors: actionColors.map(color => Qt.darker(color, 1.2))
    buttonPressedColors: actionColors
    textFont: Style.fontH1
    textColor: Style.fontStaticBrightColor

    textSwipeValid: actionLabels
    textSwipeInvalid: scDeck > 0 ? "" : ((readyToCommit || isRevertingToInactiveAnimating) && primaryActionBlockMessages) || ""
    swipePermitted: !textSwipeInvalid.length

    // handle message from direct load (e.g. using the "Load Left" HW button)
    Connections {
        target: Planck.librarianController.trackLoadArbitrator
        enabled: row.isSelectedRow && trackList.visible
        function onLoadActionResult(accepted, message) {
            if (accepted) {
                textCommitValid = message
            } else {
                textCommitInvalid = message
            }
            directAction(accepted)
        }
    }

    Connections {
        target: Planck.librarianController.preparelistController
        enabled: row.isSelectedRow && trackList.visible
        function onTrackAddedToPrepareList() {
            textCommitValid = "Added to Prepare List"
            directAction(true)
        }
    }

    onCommit: (actionIndex, viaButton) => {
        textCommitValid = actionCommitMessages[actionIndex]
        if (actionIndex >= leftActions.length || /stem/i.test(String(leftActions[actionIndex].display && leftActions[actionIndex].display.label || ""))) {
            // streamed rows go through the gateway; local USB/SD tracks are rendered by Engine itself (also via the stock Stem entry)
            scStemBusy = false
            const scStemmed = root.scStemStream(row.modelData.trackId)
            scStemBusy = scStemmed === "busy"
            textCommitValid = actionCommitMessages[actionIndex]
            if (!scStemmed && !(row.isStreamingTrack || row.streamingProviderName || /^streaming:\/\//i.test(String(row.modelData && row.modelData.uri || "")) || /uri=streaming:\/\//i.test(String(Planck.librarianController && Planck.librarianController.collectionController && Planck.librarianController.collectionController.getTrackUrisFromUniversalIds ? Planck.librarianController.collectionController.getTrackUrisFromUniversalIds([row.modelData.trackId]) : "")))) Planck.librarianController.stemsQueueManager.startRenderTracks(String(row.modelData.trackId))
        } else if (scDeck > 0 && /\d/.test(leftActions[actionIndex].display.label)) {
            trackList.pCurrentIndex.translator.unnormalized = row.index
            Planck.getProperty("/Client/Librarian/LoadToDeck%1".arg(scDeck)).translator.state = true
        } else leftActions[actionIndex].trigger(row.index)
        swipedLeft(row.index, actionIndex, viaButton)
    }
}
