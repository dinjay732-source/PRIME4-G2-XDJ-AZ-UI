import QtQuick 2.0
import QtQml 2.7
import airQuick 1.0
import StateMap 1.0
import QtQml.Models 2.3
import Planck 1.0
import QtQuick.Layouts 1.0
import EngineOS.UI.Style 1.0

import Common
import "../../../Items"
import "../../../Items/MessageBoxes"
import "Components"
import "LayoutStates"
import "SortMenu"

FocusScope {
    id: trackList

    property bool compactStyle: true
    property alias dragHandleObjectName: dragHandle.objectName

    readonly property bool showMatchFooter: collectionController.isMatchAvailableForCurrentCollection &&
        matchController.matchActiveVisually &&
        !trackList.updating
    readonly property bool isEmpty: trackListView.rowCount === 0

    property string previousView: ""

    property bool isPrepareList: false
    readonly property QObjProperty pLibCollections: Planck.getProperty("/Client/Librarian/Collections")
    readonly property string activeLibCollection: pLibCollections && pLibCollections.translator ? String(pLibCollections.translator.string || "") : ""
    readonly property bool isPrepareBrowserView: isPrepareList || currentCollection === CollectionNamePreparelist || activeLibCollection === CollectionNamePreparelist || activeLibCollection.toLowerCase().indexOf("prepare") >= 0

    signal swipedLeft(int rowIndex, int actionIndex, bool viaButton)
    signal swipedRight(int rowIndex, int actionIndex, bool viaButton)
    signal rowDoubleClicked(int rowIndex)

    property string currentCollection: ""
    property string currentCollectionCategory: ""

	readonly property string selectedProviderDisplayName: root.scBrand(Planck.librarianController.streamingInterfaceController.selectedProviderDisplayName)
    readonly property bool isStreamingCollection: currentCollectionCategory === CollectionCategoryStreaming ||
        currentCollection === CollectionNameStreamingFiles
    readonly property bool streamingTrackListUpdating: Planck.librarianController.streamingInterfaceController
        .isTrackListUpdating
    readonly property bool streamingTrackListRetrying: Planck.librarianController.streamingInterfaceController
        .isTrackListRetrying

    readonly property bool streamingUpdating: isStreamingCollection &&
        (streamingTrackListUpdating || streamingTrackListRetrying)
    readonly property bool updating: collectionController.isUpdating || streamingUpdating
    readonly property bool retrying: isStreamingCollection && streamingTrackListRetrying

    readonly property bool updatingHintVisible: updatingHint.visible

    property MatchController matchController: Planck.librarianController.matchController

    property alias missingContentHint: missingContentText.text
    property real verticalMissingContentHintOffset: 2

    property bool hasSearch: false
    property bool hasSearchRefineMenu: true
    property bool hasFilter: false

    property bool showFileNamesOnly: false
    property bool isFileSystemList: false
    property bool isHybridModeSource: false

    readonly property QObjProperty pBrowseEncoderPressed: Planck.getProperty(
        "/Engine/RemoteHostScreen/BrowseEncoderPressed"
    )

    property AbstractCollectionController collectionController
    property alias model: trackListView.model
    property QObjProperty pCurrentIndex
    property bool showTrackNumber: false
    property string focusArea: FocusAreaTracklist

    readonly property var streamingListController: currentCollection === CollectionNameStreamingFiles
        ? Planck.librarianController.streamingFilesController
        : Planck.librarianController.streamingPlaylistsController
    property bool isStreamingPlaylist: (currentCollection === CollectionNameStreamingPlaylists ||
            currentCollection === CollectionNameStreamingFiles) &&
        streamingListController.canRefreshTracklist

    property alias contentY: trackListView.contentY
    property alias contentHeight: trackListView.contentHeight
    property alias currentRowIndex: trackListView.currentRowIndex

    property alias rowCount: trackListView.rowCount

    property alias scrolling: scrollBar.dragging
    property alias horizontalHandleDragMargin: scrollBar.horizontalHandleDragMargin
    property alias verticalHandleDragMargin: scrollBar.verticalHandleDragMargin

    property PreviewController previewController: Planck.librarianController.previewController

    readonly property QObjProperty pFocusArea: Planck.getProperty("/Qml/ControlFocus/FocusArea")
    readonly property string currentFocusArea: pFocusArea && pFocusArea.translator ? pFocusArea.translator.string : ""

    readonly property TrackInfoViewControllerInterface trackInfoController: PlanckGUI.views.trackInfoViewController
    property bool showTrackInfoFromList: trackInfoController.infoFromTrackList

    readonly property QObjProperty pShowBrowseView: Planck.getProperty("/GUI/ShowBrowseView")
    readonly property bool showBrowseView: pShowBrowseView && pShowBrowseView.translator
        ? pShowBrowseView.translator.state
        : false
    readonly property bool showOverView: showBrowseView && PlanckGUI.views.browseViewController.showTrackOverview && (typeof root === "undefined" || root.scTracklistWaveform === undefined || root.scTracklistWaveform)

    readonly property QObjProperty pSongEditMode: Planck.getProperty("/Client/Librarian/SongEditMode")
    property bool songEditMode: pSongEditMode && pSongEditMode.translator && pSongEditMode.translator.state

    readonly property QObjProperty pSongEditCollection: Planck.getProperty("/Client/Librarian/SongEditCollection")
    readonly property string songEditCollection: pSongEditCollection && pSongEditCollection.translator
        ? pSongEditCollection.translator.string
        : ""

    readonly property bool extendedTrackListEnabled: PlanckGUI.views.browseViewController.extendedTrackListEnabled

    readonly property bool recording: Planck.recordingViewController &&
        (Planck.recordingViewController.state === RecordingViewStateController.Recording ||
            Planck.recordingViewController.state === RecordingViewStateController.Paused)

    readonly property QObjProperty pShowSamplerLoadSuccess: Planck.getProperty("/Engine/Sampler/ShowFileLoadSuccess")
    readonly property bool showSamplerLoadSuccess: pShowSamplerLoadSuccess &&
        pShowSamplerLoadSuccess.translator &&
        pShowSamplerLoadSuccess.translator.state

    property bool keepPreviewingOnFocusChanged: true
    property bool stopPreviewingOnOverlayChanged: true
    property string sortRole

    property int deck

    property bool searchHasActiveFocus: false
    property bool activeDuringTrackInfoOverlay: false

    property bool isStemsList: collectionController.isCurrentCollectionStemslist

    readonly property QObjProperty pBrowseBehavior: Planck.getProperty(
        "/Client/Preferences/Profile/Application/CollectionBrowseBehavior"
    )
    readonly property bool browseBehaviorIsOpen: pBrowseBehavior.translator
        ? pBrowseBehavior.translator.string === "Open"
        : true

    signal collectionChanged(AbstractCollectionController controller)

    Connections {
        target: trackList.collectionController
        function onPositionViewAtCurrentIndex() {
            Qt.callLater(trackList.positionViewAtCurrentIndex)
        }
        function onPositionViewAtRow(row) {
            Qt.callLater(trackList.positionViewAtIndex, row)
        }
    }

    Connections {
        target: PlanckGUI
        function onTrackListForceActiveFocus() {
            if (visible) {
                Qt.callLater(() => {
                    if (visible) {
                        trackList.forceActiveFocus()
                    }
                })
            }
        }
    }

    Connections {
        target: root
        function onCurrentOverlayChanged() {
            if (trackList.previewController) {
                trackList.previewController.stopPreview()
            }
        }
        enabled: stopPreviewingOnOverlayChanged
    }

    onCollectionControllerChanged: collectionChanged(collectionController)

    states: [CompactLayoutState {}, ComfortableCompactLayoutState {}, DefaultLayoutState {}, ComfortableLayoutState {}]

    property var selectedTracks: []
    property bool selectionCanBeStemmed: false

    Connections {
        target: Planck.librarianController.collectionController
        enabled: visible
        function onTracksRemoved() {
            trackListView.clearCheckboxes()
            dragHandle.payload = {}
            selectedTracks = []
        }
    }

    Connections {
        target: Planck.librarianController.playlistBankController
        function onForceFocusToTracklist() {
            if (visible) {
                trackList.forceActiveFocus()
            }
        }
    }

    function getOrderedTrackSelection() {
        var orderedTracks = []

        var displayIndex = 0
        Object.keys(dragHandle.payload).forEach(function (key) {
            dragHandle.payload[key]["displayIndex"] = displayIndex++
            orderedTracks.push(dragHandle.payload[key])
        })

        orderedTracks.sort(function (a, b) {
            return a.index - b.index
        })
        return orderedTracks
    }

    function updateSelected() {
        if (dragTrackList.visible) {
            return
        }

        selectedTracks = getOrderedTrackSelection()
        selectionCanBeStemmed = selectedTracks.some(track => track.stemState === 0)
    }

    signal sortingTriggered()

    function requestViewUpdate() {
        trackListView.updateVisibleRows()
    }

    function positionViewAtIndex(index) {
        trackListView.positionViewAtIndex(index)
    }

    function positionViewAtCurrentIndex() {
        positionViewAtIndex(currentRowIndex)
    }

    function updateRowIndexSilently(newIndex) {
        trackListView.updateTranslator = false
        trackListView.currentRowIndex = newIndex
        trackListView.updateTranslator = true
    }

    onActiveFocusChanged: {
        if (activeFocus && !hasSearch) {
            trackListView.forceActiveFocus()
        }
    }

    onExtendedTrackListEnabledChanged: {
        if (!trackListView.activeFocus && currentFocusArea === trackList.focusArea) {
            trackListView.forceActiveFocus()
        }
    }

    onSongEditModeChanged: {
        trackListView.clearCheckboxes()
        if (pSongEditMode.translator.state) {
            pSongEditCollection.translator.string = pCollections.translator.string

            if (!dragHandle.payload) {
                dragHandle.payload = {}
            } else {
                dragHandle.payload = {}
            }
            selectedTracks = []

            if (currentCollection === CollectionNameSearch ||
                currentCollection === CollectionNameFiles ||
                currentCollection === CollectionNamePreparelist) {
                trackList.previousView = pCollections.translator.string
                pCollections.translator.string = CollectionNameCraylist
            }
        } else {
            if (dragHandle.payload) {
                dragHandle.payload = {}
                selectedTracks = []
            }

            if (trackList.previousView !== "") {
                pCollections.translator.string = trackList.previousView
                trackList.previousView = ""
            }
        }
    }

    onRowDoubleClicked: {
        if (!pSongEditMode.translator.state && !trackList.isHybridModeSource) {
            Planck.getProperty("/GUI/ShowLoadToDeckMenu").translator.state = true
        }
    }

    readonly property QObjProperty pFailedToLoad: Planck.getProperty("/Client/Librarian/Preview/FailedToLoad")
    property bool failedToLoad: pFailedToLoad && pFailedToLoad.translator ? pFailedToLoad.translator.state : false

    onFailedToLoadChanged: {
        if (activeFocus && failedToLoad) {
            showFileMissingDialog()
        }
    }

    function showFileMissingDialog() {
        let messageObject = {
            id: "FileMissing",
            type: Prompt.Warning,
            title: (Math.scI18n ? Math.scI18n.t("Failed to load track") : "Failed to load track"),
            message: (Math.scI18n ? Math.scI18n.t("File unavailable.") : "File unavailable."),
            options: Prompt.Ok,
        }
        PlanckGUI.views.prompts.post(messageObject)
    }

    Item {
        anchors.fill: parent

        AIRTouchList {
            id: trackListView
            objectName: "Browser_TrackList_View"
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right

            focus: true
            asynchronous: true
            dropTargetKey: "tracks"
            currentRowIndexSetPolicy: ItemSelectionModel.Clear | ItemSelectionModel.SelectCurrent
            pullToRefreshEnabled: trackList.isStreamingPlaylist

            property real lastContentY: 0

            function checkFetchMore() {
                if (!trackList.isStreamingCollection) {
                    return
                }

                let pos = ((contentY + height) / contentHeight) * 100
                if (trackList.collectionController.setScrollPercentage) {
                    trackList.collectionController.setScrollPercentage(pos)
                }
            }

            function checkScrollForFooter() {
                if (!trackListView.activeFocus) {
                    return false
                }

                if (!trackList.showMatchFooter) {
                    return false
                }

                if (currentRowIndex != rowCount - 1) {
                    return false
                }

                scrollPage(false, false)
                return true
            }

            function setViewPortIndex() {
                if (!trackList.collectionController.setViewPortIndex) {
                    return
                }

                const delegates = trackListView.contentItem.children
                const targetY = trackListView.contentY

                for (let i = 0; i < delegates.length; i++) {
                    const delegate = delegates[i]

                    if (delegate.index !== undefined &&
                        delegate.y <= targetY &&
                        delegate.y + delegate.height > targetY) {
                        trackList.collectionController.setViewPortIndex(delegate.index)
                        return
                    }
                }
            }

            onContentYChanged: {
                checkFetchMore()
                setViewPortIndex()

                if (scrollBar.forceHide && Math.abs(contentY - lastContentY) > 32) {
                    scrollBar.forceHide = false
                }
            }

            onMovementStarted: {
                lastContentY = contentY
            }

            onPullToRefreshTriggered: {
                if (!Planck.librarianController.streamingInterfaceController.refreshStreamingTracklist()) {
                    trackListView.setPullToRefreshRefreshing(false)
                }
            }

            Connections {
                target: Planck.librarianController.streamingInterfaceController
                enabled: trackListView.pullToRefreshEnabled
                function onIsRefreshingTracklistChanged(isRefreshing) {
                    if (!isRefreshing && trackListView.pullToRefreshState === AIRTouchList.Refreshing) {
                        trackListView.setPullToRefreshRefreshing(false)
                        trackListView.currentRowIndex = 0
                    }
                }
            }

            onContentHeightChanged: {
                if (visible && !activeFocus && isCurrentFocusArea) {
                    forceActiveFocus()
                }

                // If at bottom, and enabling match - scroll down some more
                if (!trackList.collectionController.isMatchAvailableForCurrentCollection ||
                    !matchController.matchActiveVisually) {
                    return
                }

                if (contentY + height >= contentHeight - (rowSpacing + rowHeight)) {
                    scrollPage(false, false)
                }
            }

            signal clearCheckboxes()

            selectionModel: trackList.collectionController
                ? trackList.collectionController.collectionSelectionModel
                : null
            readonly property bool showsFileList: trackList.isFileSystemList // this is used when dragged around. search for handle.origin.showFileList

            rowHeight: 48
            selectedRowHeight: rowHeight

            property bool updateTranslator: true

            readonly property int currentIndex: trackList.pCurrentIndex && trackList.pCurrentIndex.translator
                ? trackList.pCurrentIndex.translator.unnormalized
                : 0

            readonly property bool isCurrentFocusArea: currentFocusArea === trackList.focusArea

            readonly property bool colorizeKey: Planck.getProperty(
                "/Client/Preferences/Profile/Application/ColorizeKey"
            ).translator.state

            readonly property QObjProperty pScrollPage: Planck.getProperty("/Qml/ControlFocus/ShiftIndex")
            Connections {
                target: trackListView.pScrollPage.translator
                function onStateChanged() {
                    if (trackListView.activeFocus ||
                        (trackList.activeDuringTrackInfoOverlay && showTrackInfoFromList)) {
                        trackListView.scrollPage(trackListView.pScrollPage.translator.value < 0, true)
                    }
                }
            }

            property bool browseScrollHasReachedEnd: false
            readonly property QObjProperty pBrowseEncoderClick: Planck.getProperty("/Qml/ControlFocus/Index")
            Connections {
                target: trackListView.pBrowseEncoderClick.translator
                function onStateChanged() {
                    // Only call checkScrollForFooter after we have already selected
                    // the last item - as that implies we are trying to scroll past
                    // it
                    if (trackListView.currentRowIndex != trackListView.rowCount - 1) {
                        trackListView.browseScrollHasReachedEnd = false
                        return
                    }

                    if (!trackListView.browseScrollHasReachedEnd) {
                        trackListView.browseScrollHasReachedEnd = true
                        return
                    }

                    trackListView.checkScrollForFooter()
                }
            }

            UpdatingHint {
                id: updatingHint
                objectName: "TrackList_UpdatingHint"
                y: -5
                z: 1
                anchors.horizontalCenter: parent.horizontalCenter
                parent: trackListView
                show: (!trackListView.songEditMode && trackList.updating) ||
                    Planck.librarianController.streamingInterfaceController.isRefreshingTracklist
                showRefreshing: Planck.librarianController.streamingInterfaceController.isRefreshingTracklist
                pullToRefreshProgress: trackListView.pullToRefreshProgress
                forceHide: retryingHint.visible
            }

            RetryingHint {
                id: retryingHint
                y: -5
                z: 1
                anchors.horizontalCenter: parent.horizontalCenter
                parent: trackListView
                show: trackList.retrying
                providerName: trackList.selectedProviderDisplayName
            }

            property bool rePositionViewAfterReordering: false
            Connections {
                target: Planck.getProperty("/Client/Librarian/Collection/IsReordering").translator
                function onStateChanged() {
                    if (Planck.getProperty("/Client/Librarian/Collection/IsReordering").translator.state) {
                        trackListView.rePositionViewAfterReordering = true
                    } else if (trackListView.rePositionViewAfterReordering &&
                        !Planck.getProperty("/Client/Librarian/Collection/IsReordering").translator.state) {
                        trackListView.rePositionViewAfterReordering = false
                        trackListView.positionViewAtIndex(currentRowIndex)
                    }
                }
            }

            onRowClicked: mouse => {
                if (pSongEditMode.translator.state) return
                if (mouse.button === Qt.LeftButton) {
                    currentRowIndex = rowIndex
                    if (activeFocus) {
                        makeActiveFocusArea()
                    } else {
                        forceActiveFocus()
                    }
                }
            }

            onRowDoubleClicked: rowIndex => {
                Qt.callLater(trackList.rowDoubleClicked, rowIndex)
            }

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Up) {
                    if (currentRowIndex > 0) {
                        event.accepted = true
                        currentRowIndex--
                    }
                } else if (event.key === Qt.Key_Down) {
                    event.accepted = checkScrollForFooter()

                    if (currentRowIndex < rowCount - 1) {
                        event.accepted = true
                        currentRowIndex++
                    }
                } else if (event.key === Qt.Key_PageUp) {
                    scrollPage(true, true)
                } else if (event.key === Qt.Key_PageDown) {
                    scrollPage(false, true)
                } else if (event.key === Qt.Key_Home) {
                    currentRowIndex = 0
                } else if (event.key === Qt.Key_End) {
                    currentRowIndex = rowCount
                }

                if (event.accepted) {
                    forceActiveFocus()
                }
            }

			function scRestoreFocusNow() {
				if(!visible || !isCurrentFocusArea || activeFocus || root.dialogOpen || root.messageBoxOpen) return
				const item = planckQuickView.activeFocusItem
				if(item && item.inputMethodHints !== undefined) return
				forceActiveFocus()
			}

			onIsCurrentFocusAreaChanged: {
				if(visible && !activeFocus && isCurrentFocusArea) {
					Qt.callLater(scRestoreFocusNow)
				}

                if (!isCurrentFocusArea) {
                    if (!keepPreviewingOnFocusChanged && trackList.previewController) {
                        trackList.previewController.stopPreview()
                    }
                }
            }

            onActiveFocusChanged: {
                makeActiveFocusArea()
            }

            function makeActiveFocusArea() {
                if (visible && activeFocus && currentFocusArea !== trackList.focusArea) {
                    pFocusArea.translator.string = trackList.focusArea
                }
            }

            Connections {
                target: trackList.pCurrentIndex ? trackList.pCurrentIndex.translator : null
                enabled: visible

                function onStateChanged() {
                    if (!trackList.activeFocus && currentFocusArea === trackList.focusArea) {
                        forceActiveFocus()
                    }

                    if (trackListView.currentRowIndex !== trackList.pCurrentIndex.translator.unnormalized) {
                        trackListView.currentRowIndex = trackList.pCurrentIndex.translator.unnormalized
                        positionViewAtIndex(trackListView.currentRowIndex)
                        if (trackList.previewController) {
                            trackList.previewController.stopPreview()
                        }
                    }
                }
            }

            onCurrentRowIndexChanged: {
                if (visible) {
                    if (updateTranslator && currentIndex !== currentRowIndex && currentRowIndex >= 0) {
                        trackList.pCurrentIndex.translator.unnormalized = currentRowIndex
                        positionViewAtIndex(trackListView.currentRowIndex)
                        if (trackList.previewController) {
                            trackList.previewController.stopPreview()
                        }
                    }
                }
            }

            onVisibleChanged: {
                if (visible) {
                    if (currentRowIndex != currentIndex) {
                        currentRowIndex = currentIndex
                    }
                    positionViewAtIndex(currentRowIndex)
                    requestViewUpdate()

					if(visible && isCurrentFocusArea && !activeFocus) {
						Qt.callLater(scRestoreFocusNow)
					}
                }
            }

            rowSpacing: 0
            Rectangle {
                id: background
                color: "#000000"
                anchors.fill: parent
            }

            autoScrollZoneHeight: 200

            itemDragEnabled: pSongEditMode.translator.state
            itemDropEnabled: Planck.librarianController.collectionController.isCurrentCollectionCraylist &&
                pSongEditMode.translator.state
            dragHandle: dragHandle
            dropIndicator: Rectangle {
                objectName: "Browser_TrackList_DropIndicator"
                color: "transparent"
                border {
                    width: 2
                    color: Style.icon02Color
                }
            }
            rowDelegate: AIRTouchListDelegate {
                id: row
                objectName: "EmbeddedTracklistRowDelegate"
                height: 48

                readonly property bool isLabel: modelData.rowType === HybridModeRowType.Label
                readonly property bool isButton: modelData.rowType === HybridModeRowType.Button
                readonly property bool isPlaylist: modelData.rowType === HybridModeRowType.Playlist
                readonly property bool songChecked: songEditCheck.checked
                readonly property bool playedThisSession: modelData.playedThisSession || false
                readonly property string fileBytes: modelData.fileBytes || ""
                readonly property string absolutePath: modelData.absolutePath || ""
                readonly property string streamingProviderName: modelData.providerName || ""
                readonly property bool isProviderAvailable: modelData.isProviderAvailable || false
                readonly property int streamingFlags: modelData.streamingFlags || 0
				readonly property string scStem: typeof root !== "undefined" && root && root.scStemState ? root.scStemState(modelData.trackId) : ""
				readonly property int stemState: scStem === "render" ? 2 : scStem === "wait" ? 1 : (modelData.stems || 0)
				readonly property real stemsRenderProgress: scStem === "render" ? Math.max(root.scStemOwn, 0.001) : (modelData.stemsRenderProgress || 0.0)
                readonly property bool isRenderingStems: stemState === 2 && stemsRenderProgress > 0.0
                readonly property bool trackExists: !modelData.fileMissing
                readonly property bool isStreamingTrack: (streamingFlags & StreamingTrackFlags.IsStreamingTrack) !== 0
                readonly property bool isDownloading: isStreamingTrack && (modelData.isDownloading || false)
                readonly property bool isPreparingDownload: isStreamingTrack && (modelData.isPreparingDownload || false)
                readonly property real downloadProgress: modelData.downloadProgress || 0.0
                readonly property int offlineDownloadState: modelData.offlineDownloadState || 0
                readonly property real offlineDownloadProgress: modelData.offlineDownloadProgress || 0.0
                readonly property bool isOfflineDownloading: offlineDownloadState === 2
                readonly property bool isOfflineDownloaded: offlineDownloadState === 3
                readonly property bool removableWhileUnavailable: trackList.songEditMode &&
                    isStreamingTrack &&
                    isOfflineDownloaded
                readonly property bool trackLoadPermitted: !isStreamingTrack ||
                    !trackList.recording ||
                    true
                readonly property bool isDisabledBecauseOfExplicitLyrics: modelData.isDisabledBecauseOfExplicitLyrics ||
                    false
                readonly property bool offlineCopyMissing: modelData.offlineCopyMissing || false
                readonly property bool trackLoadPossible: {
                    if (isDisabledBecauseOfExplicitLyrics) {
                        return false
                    }
                    if (offlineCopyMissing) {
                        return false
                    }
                    if (isStreamingTrack) {
                        return isProviderAvailable && !(streamingFlags & StreamingTrackFlags.IsUnavailableFromProvider)
                    } else {
                        return trackExists
                    }
                }
                readonly property bool offlineLoadRecoverable: isStreamingTrack &&
                    isOfflineDownloaded &&
                    !isProviderAvailable &&
                    !offlineCopyMissing &&
                    !isDisabledBecauseOfExplicitLyrics
                readonly property bool swipeAllowed: {
                    return (
                        (row.trackLoadPossible || row.removableWhileUnavailable || row.offlineLoadRecoverable) &&
                        (trackList.isHybridModeSource ? modelData.rowType === HybridModeRowType.Track : true)
                    )
                }

                onModelDataChanged: {
                    syncSongEditSelectionFromPayload()
                    PlanckGUI.views.trackLoadOverlayView.setSelectedTrackStreamingFlags(streamingFlags)
                    Planck.librarianController.trackLoadArbitrator.selectedTrackChanged(
                        isStreamingTrack,
                        streamingProviderName
                    )
                }

                readonly property QObjProperty pCurrentTime: Planck.getProperty("/Client/Librarian/Preview/CurrentTime")
                readonly property string currentTime: pCurrentTime && pCurrentTime.translator
                    ? pCurrentTime.translator.shortStringOptionalHourNormalized
                    : ""
                readonly property bool isCurrent: isCurrentRow // used by AUTO tests...
                function syncSongEditSelectionFromPayload() {
                    const payloadKey = String(row.modelData.trackId)
                    const isSelected = dragHandle.payloadContains(row.modelData.trackId)
                    if (isSelected && index >= 0 && dragHandle.payload && dragHandle.payload[payloadKey]) {
                        dragHandle.payload[payloadKey].index = index
                    }
                    if (songEditCheck.checked !== isSelected) {
                        songEditCheck.visualUpdateOnly = true
                        songEditCheck.setChecked(isSelected)
                        songEditCheck.visualUpdateOnly = false
                    }
                }
                property bool clickedOnce: false
                onIsCurrentRowChanged: {
                    if (!isCurrentRow) {
                        clickedOnce = false
                        return
                    } else if (!pressed) {
                        clickedOnce = true
                    }

                    PlanckGUI.views.trackLoadOverlayView.setSelectedTrackStreamingFlags(streamingFlags)
                    Planck.librarianController.trackLoadArbitrator.selectedTrackChanged(
                        isStreamingTrack,
                        streamingProviderName
                    )
                    if (typeof root !== "undefined" && root.scPrioritizeTrack && row.absolutePath) {
                        root.scPrioritizeTrack(row.absolutePath, "focus")
                    }
                }

                readonly property string title: songTextItem.text

                property bool dragging: false
                property color rowColor: {
                    if (!trackLoadPossible) {
                        if (isStreamingTrack && !offlineCopyMissing) {
                            Style.disabled01Color
                        } else {
                            Style.systemRed01Color
                        }
                    } else if (streamingFlags & StreamingTrackFlags.LoginRequired || !trackLoadPermitted) {
                        Style.disabled01Color
                    } else if (playedThisSession) {
                        "#00E676"
                    } else {
                        "#FFFFFF"
                    }
                }
                color: {
                    if (!trackList.activeFocus &&
                        trackList.isHybridModeSource &&
                        PlanckGUI.views.browseViewController.showSingleLibraryView) {
                        "#000000"
                    } else if (isCurrentRow &&
                        !isLabel &&
                        !isButton &&
                        trackListView.isCurrentFocusArea &&
                        !searchHasActiveFocus &&
                        !isDownloading) {
                        if (previewItem.isListening) {
                            "#007ACC"
                        } else {
                            "#007ACC"
                        }
                    } else if (isCurrentRow && !isLabel && !isButton && !isDownloading) {
                        "#0C2E4E"
                    } else if (!trackLoadPossible ||
                        streamingFlags & StreamingTrackFlags.LoginRequired ||
                        !trackLoadPermitted) {
                        "#000000"
                    } else if (row.modelData.specialFlags & SpecialTrackFlags.Fetching) {
                        "#000000"
                    } else {
                        index % 2 === 0 ? "#000000" : "#16191F"
                    }
                }
                onIndexChanged: {
                    // Can't use a binding because payload is a plain JS object.
                    syncSongEditSelectionFromPayload()
                }
                onClicked: mouse => {
                    if (
                        isCurrentRow &&
                        isHybridModeSource &&
                        PlanckGUI.views.browseViewController.showSingleLibraryView
                    ) {
                        var descending = false
                        if (row.modelData.rowType === HybridModeRowType.Playlist) {
                            var hasChildrenIconClicked = false
                            if (row.modelData.hasChildren) {
                                var hasChildrenIconPos = hasChildrenIcon.mapFromItem(row, mouse.x, mouse.y)
                                var tolerance = 5
                                hasChildrenIconClicked =
                                    hasChildrenIconPos.x >= -tolerance &&
                                    hasChildrenIconPos.x <= hasChildrenIcon.width + tolerance &&
                                    hasChildrenIconPos.y >= -tolerance &&
                                    hasChildrenIconPos.y <= hasChildrenIcon.height + tolerance
                            }
                            if (hasChildrenIconClicked || trackList.browseBehaviorIsOpen || clickedOnce) {
                                descending = true
                                var view = PlanckGUI.views.remoteHostScreenLibraryView
                                if (view) {
                                    view.changePlaylistLevel(1) // PlaylistLevelDirection::Down
                                }
                            } else {
                                clickedOnce = true
                            }
                        }
                        if (!descending) {
                            var view = PlanckGUI.views.remoteHostScreenLibraryView
                            if (view) {
                                view.resyncCurrentRow()
                            }
                        }
                    }
                    if (pSongEditMode.translator.state) {
                        songEditCheck.toggle()
                    } else if (previewItem.visible) {
                        const point = mapToItem(albumArtImageItem, mouse.x, mouse.y)
                        const inAlbumArt = albumArtImageItem.contains(Qt.point(point.x, point.y))

                        if (point && inAlbumArt) {
                            previewItem.scPendingSeek = -1
                            previewItem.pressed()
                        }

                        if (!inAlbumArt) {
                            const barLength = mainInfo.width - albumArtImageItem.width
                            if (barLength > 0) {
                                if (previewItem.isListening) {
                                    const positionToSet = Math.max(0, Math.min(1, (mouse.x - albumArtImageItem.width) / barLength))
                                    previewItem.scPendingSeek = -1
                                    Planck.getProperty("/Client/Librarian/Preview/Position").translator.value = positionToSet
                                } else {
                                    const waveformPoint = overviewItem.mapFromItem(row, mouse.x, mouse.y)
                                    const inPreviewWaveform = overviewItem.visible &&
                                        overviewItem.contains(Qt.point(waveformPoint.x, waveformPoint.y))
                                    if (inPreviewWaveform && overviewItem.width > 0) {
                                        const positionToSet = Math.max(0, Math.min(1, waveformPoint.x / overviewItem.width))
                                        previewItem.scPendingSeek = positionToSet
                                        previewItem.pressed()
                                    }
                                }
                            }
                        }
                    }
                }

                ActionTranslatorStateChangeNotifier {
                    prop: Planck.getProperty("/GUI/Scripted/ToggleTrackPreview")
                    enabled: isCurrentRow && previewItem.visible && trackList.visible
                    onChanged: previewItem.pressed()
                }

                ActionTranslatorStateChangeNotifier {
                    prop: Planck.getProperty("/GUI/Scripted/ShowTrackInfo")
                    enabled: isCurrentRow && trackList.visible
                    onChanged: onEntryPressAndHold()
                }

                function onEntryPressAndHold() {
                    if (trackList.isHybridModeSource) {
                        return
                    }

                    if (pSongEditMode.translator.state) {
                        songEditCheck.toggle(true)
                        dragHandle.hotSpot.x = 0
                        dragHandle.hotSpot.y = Math.max(
                            trackListView.selectedRowHeight + 2 * trackListView.rowSpacing,
                            dragHandle.height
                        )
                    } else if (!trackListView.isFileSystemList && !fetchMore.visible) {
                        trackList.trackInfoController.openTrackInfoFromTrackList()
                    }
                }

                onPressAndHold: onEntryPressAndHold()
                dragKeys: {
                    var keys = [TouchDragTracksToList]
                    if (Planck.librarianController.collectionController.isCurrentCollectionCraylist) {
                        keys.push(TouchDragReorderTracks)
                    }
                    if (trackList.selectionCanBeStemmed) {
                        keys.push(TouchDragTracksToStemsList)
                    }
                    return keys
                }
                dropKeys: Planck.librarianController.collectionController.isCurrentCollectionReorderable
                    ? [TouchDragReorderTracks]
                    : []
                acceptedDropType: AIRTouchEnums.Above | AIRTouchEnums.Below
                onDrop: (info, handle) => {
                    var pass = false

                    if (info.matchingKeys.indexOf(TouchDragReorderTracks) === -1) {
                        return
                    }

                    var targetDropIndex = index
                    var tracks = []

                    selectedTracks.forEach(function (track) {
                        tracks.push(String(track.index))
                    })

                    trackListView.clearCheckboxes()
                    dragHandle.payload = {}
                    selectedTracks = []

                    if (Planck.librarianController.collectionController.isCurrentCollectionCraylist) {
                        if (info.dropType === AIRTouchEnums.Below) {
                            targetDropIndex++
                        }

                        Planck.librarianController.collectionController.moveTracksByIndex(targetDropIndex, tracks)
                    } else {
                        if (info.dropType === AIRTouchEnums.Above) {
                            targetDropIndex--
                        }

                        tracks.sort(function (a, b) {
                            return b - a
                        })

                        var beforeOffset = 0
                        var afterOffset = 0

                        for (var x = targetDropIndex; x > -1; x--) {
                            var found = false
                            for (var y = 0; y < tracks.length; y++) {
                                if (parseInt(tracks[y]) === x) {
                                    targetDropIndex = x - 1
                                    found = true
                                    break
                                }
                            }
                            if (!found) {
                                break
                            }
                        }

                        if (tracks.length > 0) {
                            for (var i = 0; i < tracks.length; i++) {
                                if (tracks[i] >= targetDropIndex) {
                                    var newIndex = String(parseInt(tracks[i]) + afterOffset)
                                    Planck.librarianController.collectionController.moveTracksByIndex(
                                        targetDropIndex + 1,
                                        [newIndex]
                                    )
                                    afterOffset++
                                } else if (tracks[i] < targetDropIndex) {
                                    var target = targetDropIndex - beforeOffset
                                    Planck.librarianController.collectionController.moveTracksByIndex(target + 1, [
                                        tracks[i],
                                    ])
                                    beforeOffset++
                                }
                            }
                        }
                    }
                }
                swipeLeftAction: SwipeLeftItem {
                    trackLoadPossible: row.swipeAllowed
                    rowIndex: index
                    onVisibleChanged: {
                        if (isCurrentRow) {
                            scrollBar.forceHide = visible
                        }
                    }
                }
                swipeRightAction: SwipeRightItem {
                    trackLoadPossible: row.swipeAllowed
                    rowIndex: index
                }
                FetchMore {
                    id: fetchMore
                }

                Item {
                    id: mainInfo
                    visible: !fetchMore.visible
                    anchors.fill: parent
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: "#262C36"
                        z: 5
                    }
                    layer.enabled: true
                    layer.smooth: true

                    AlbumArt {
                        id: albumArtImageItem
                        objectName: "albumArt_tracklist"
                    }
                    PreviewProgress {
                        id: previewProgress
                        objectName: "previewProgress"
                    }
                    Preview {
                        id: previewItem
                        property real scPendingSeek: -1
                        onIsListeningChanged: {
                            if (isListening && typeof root !== "undefined" && root.scPrioritizeTrack && row.absolutePath) {
                                root.scPrioritizeTrack(row.absolutePath, "preview")
                            }
                            if (isListening && scPendingSeek >= 0) {
                                const pos = scPendingSeek
                                scPendingSeek = -1
                                Planck.getProperty("/Client/Librarian/Preview/Position").translator.value = pos
                            }
                        }
                        onVisibleChanged: if (!visible) scPendingSeek = -1
                    }
                    PlayOrder {
                        id: playOrderItem
                        objectName: "playOrder_tracklist"
                    }
                    Select {
                        id: songEditCheck
                        objectName: "songEditCheck"
                    }
                    ProviderIcon {
                        id: providerIcon
                        transform: Translate { x: row.state.indexOf("Compact") >= 0 ? 54 : 0 }
                    }
                    OfflineDownloadIcon {
                        id: offlineDownloadIcon
                        transform: Translate { x: row.state.indexOf("Compact") >= 0 ? 54 : 0 }
                    }
                    Explicit {
                        id: explicitImage
                        transform: Translate { x: row.state.indexOf("Compact") >= 0 ? 54 : 0 }
                    }
                    StemsIcon {
                        id: stemsIcon
                        transform: Translate { x: row.state.indexOf("Compact") >= 0 ? 54 : 0 }
                    }
                    Song {
                        id: songTextItem
                        transform: Translate { x: row.state.indexOf("Compact") >= 0 ? 54 : 0 }
                        objectName: "song_tracklist"
                        scroll: isCurrentRow &&
                            !row.isSwiping &&
                            !root.dialogOpen &&
                            trackListView.isCurrentFocusArea &&
                            !trackList.searchHasActiveFocus &&
                            !dragHandle.isDragged
                        visible: !row.isButton
                    }
                    Artist {
                        id: artistTextItem
                        transform: Translate { x: row.state.indexOf("Compact") >= 0 ? 54 : 0 }
                        objectName: "artist_tracklist"
                    }
                    Key {
                        id: keyTextItem
                        objectName: "key_tracklist"
                    }
                    BrowseViewBpm {
                        id: bpmTextItem
                        objectName: "bpm_tracklist"
                    }
                    SortRole {
                        id: sortRoleItem
                    }
                    BrowseViewRating {
                        id: ratingItem
                        objectName: "rating_tracklist"
                    }
                    Length {
                        id: lengthTextItem
                        objectName: "lengthTextItem"
                    }
                    PreviewWarning {
                        id: previewWarningItem
                    }
                    Overview {
                        id: overviewItem
                        objectName: "overview_tracklist"
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        y: 8
                        width: 146
                        height: parent.height - 16
                        z: 5
                        visible: hasValidData && trackList.showOverView && row.state.indexOf("Compact") >= 0
                    }

                    SamplerLoadHint {
                        objectName: "SamplerLoadHint"
                        anchors.fill: parent
                        shown: trackList.showSamplerLoadSuccess && row.isSelectedRow && trackList.visible
                    }
                    HasChildrenIcon {
                        id: hasChildrenIcon
                        objectName: "haschildrenicon_tracklist"
                    }
                    // Blocks touch events on button/label rows from reaching AIRTouchList,
                    // preventing unintended row selection. ButtonItem handles its own
                    // selection via onClicked. Declared before ButtonItem so ButtonItem
                    // remains on top in z-order and still receives its own events.
                    MouseArea {
                        anchors.fill: parent
                        visible: row.isButton || row.isLabel
                    }
                    ButtonItem {
                        id: buttonitem
                        objectName: "buttonitem_tracklist"
                        visible: row.isButton
                        labelText: row.modelData.song || ""
                        checkedExternally: row.isCurrentRow
                        encoderPressEnabled: isCurrentRow && row.isButton && trackList.visible
                        pPressed: trackList.pBrowseEncoderPressed
                        onClicked: {
                            trackListView.currentRowIndex = index
                            if (trackListView.activeFocus) {
                                trackListView.makeActiveFocusArea()
                            } else {
                                trackListView.forceActiveFocus()
                            }
                            var view = PlanckGUI.views.remoteHostScreenLibraryView
                            if (view) {
                                view.libraryButtonAction()
                            }
                        }
                    }

                    Connections {
                        target: trackList.pBrowseEncoderPressed && trackList.pBrowseEncoderPressed.translator
                            ? trackList.pBrowseEncoderPressed.translator
                            : null
                        enabled: isCurrentRow &&
                            row.isPlaylist &&
                            trackList.isHybridModeSource &&
                            PlanckGUI.views.browseViewController.showSingleLibraryView &&
                            trackList.visible
                        property bool encoderWasPressed: false
                        function onStateChanged() {
                            if (target.state) {
                                encoderWasPressed = true
                            } else if (encoderWasPressed) {
                                encoderWasPressed = false
                                var view = PlanckGUI.views.remoteHostScreenLibraryView
                                if (view) {
                                    view.changePlaylistLevel(1)
                                }
                            }
                        }
                    }
                }
                states: [
                    CompactLayoutDelegateState {},
                    ComfortableCompactLayoutDelegateState {},
                    DefaultLayoutDelegateState {},
                    ComfortableLayoutDelegateState {}
                ]
            }

            Column {
                width: parent.width
                spacing: trackListView.rowSpacing
                visible: trackListView.contentHeight < trackListView.height

                Repeater {
                    model: Math.ceil((trackListView.height - trackListView.rowSpacing) / trackListView.rowHeight)

                    Rectangle {
                        width: trackListView.width
                        height: Math.ceil(
                            !trackList.isEmpty && index === trackListView.currentIndex
                                ? trackListView.selectedRowHeight
                                : trackListView.rowHeight
                        )
                        color: Style.surface01Color
                    }
                }
            }

            footer: Rectangle {
                objectName: "Match_TrackList_Footer"
                width: trackListView.width
                height: trackListView.rowHeight
                color: Style.surface01Color
                visible: showMatchFooter
                z: 1

                anchors {
                    bottom: parent.bottom
                }

                Text {
                    objectName: "Match_TrackList_Footer_Text"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 40
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: (Math.scI18n ? Math.scI18n.t("Tracks may be hidden by Match") : "Tracks may be hidden by Match")
                    color: Style.font02Color
                    font {
                        pixelSize: 23
                        family: root.robotoRegularFontLoader.name
                    }
                }
            }
        }

        Rectangle {
            id: disableRecordOfStreaming
            visible: false

            color: Style.opaqueBase01Color

            anchors.fill: parent
            Text {
                id: disableText
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: missingContentText.visible ? 50 : 0
                width: parent.width - 40
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: trackList.selectedProviderDisplayName +
                    " tracks cannot be played when record is active. Please stop recording to continue."
                color: Style.font02Color
                font {
                    pixelSize: 27
                    family: root.robotoRegularFontLoader.name
                }
            }
        }

        ScrollBar {
            id: scrollBar
            objectName: "TracklistScrollBar"
            delegate: trackListView
            handleEnabled: true
            handleColor: dragging ? Style.disabled01Color : Style.icon01Color
            minimumWidth: 14
            maximumWidth: 14
            // The default value is set to -60, however that will mask the mouse area of hasChildrenIcon.
            // Set it to -7 on Hybrid Mode library view to solve this issue.
            horizontalHandleDragMargin: trackList.isHybridModeSource ? -7 : -60
            Rectangle {
                anchors.fill: parent
                z: -1
                color: Style.icon01Color
                opacity: parent.dragging ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {}
                }
            }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 8
            gradient: Gradient {
                GradientStop {
                    position: 1
                    color: Style.surfaceCast01Color
                }
                GradientStop {
                    position: 0
                    color: "transparent"
                }
            }
        }

        Text {
            id: missingContentText
            objectName: "Browser_TrackList_Missing_Content_Text"
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: trackList.verticalMissingContentHintOffset
            anchors.left: parent.left
            anchors.right: parent.right

            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            color: Style.font02Color
            font: missingContentFont.font
            opacity: trackListView.rowCount === 0 && !trackList.isHybridModeSource
            AIRFont {
                id: missingContentFont
                // When adjusting this font make sure that BreadcrumbView missingContentFont
                // is adjusted as well and that both text align vertically
                pointSizeF: 24
                family: root.robotoRegularFontLoader.name
            }
        }

        StreamingUpsell {
            anchors.fill: parent
        }
    }

    AIRTouchDragHandle {
        id: dragHandle
        objectName: "TracklistDragHandle"
        parent: root.transformed
        width: trackListView.dragHandle && trackListView.dragHandle.source
            ? trackListView.dragHandle.source.width + 2 * borderWidth
            : 0
        height: trackListView.dragHandle && trackListView.dragHandle.source
            ? trackListView.dragHandle.source.height + 2 * borderWidth
            : 0
        z: 10 // Hopefully above everything else in main window.

        payload: {
        }

        visible: isDragged
        opacity: isTouchInSourceItem && !Planck.librarianController.collectionController.isCurrentCollectionCraylist
            ? 0.8
            : 0.95

        property string dropTargetKey: ""
        property string dropTargetIcon: ""
        readonly property int borderWidth: trackListView.rowSpacing
        onDropMade: {
            trackListView.clearCheckboxes()
            dragHandle.payload = {}
            selectedTracks = []
        }

        onDropPossible: (possible, targetKey) => {
            var key = ""
            if (possible) {
                key = targetKey
            }
            if (key !== dropTargetKey) {
                dropTargetKey = key
                if (dropTargetKey === "collections") {
                    dropTargetIcon = Qt.resolvedUrl("./img/icon_drag_add.png")
                } else {
                    dropTargetIcon = ""
                }
            }
        }

        function payloadContains(trackId) {
            if (!payload) {
                return false
            }
            return payload[String(trackId)] !== undefined
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 100
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Style.surface03Color
            border.width: parent.borderWidth
            border.color: Style.base01Color

            ShaderEffectSource {
                id: dragTrackList
                objectName: "TracklistDragPlaceholder"

                readonly property var trackItem: {
                    if (trackListView.dragHandle.source) {
                        selectedTracks.forEach(function (track) {
                            if (track.index === trackListView.dragHandle.source.index) {
                                return track
                            }
                        })
                    }
                    return selectedTracks.length > 0 ? selectedTracks[0] : null
                }

                anchors {
                    fill: parent
                    margins: dragHandle.borderWidth
                }
                visible: trackItem !== null
                onVisibleChanged: {
                    if (visible) {
                        scheduleUpdate()
                    }
                }
                live: false
                sourceItem: visible ? trackListView.dragHandle.source : null

                Image {
                    width: height
                    height: parent.height
                    source: dragTrackList.trackItem ? dragTrackList.trackItem.art.url : ""
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    sourceSize.width: height
                    sourceSize.height: height
                    asynchronous: true
                    visible: !trackList.isFileSystemList
                }
            }

            Rectangle {
                objectName: "TracklistDragCounter"
                width: 48
                height: 48
                radius: width / 2
                color: Style.systemOrange01Color
                border.color: Style.icon02Color
                border.width: 4
                visible: selectedTracks.length > 1
                property alias text: tracklistDragCounterText.text

                anchors {
                    left: parent.right
                    top: parent.bottom
                    topMargin: -radius
                    leftMargin: -radius
                }
                Text {
                    id: tracklistDragCounterText
                    anchors {
                        verticalCenter: parent.verticalCenter
                        horizontalCenter: parent.horizontalCenter
                    }
                    text: selectedTracks.length
                    color: Style.font02Color
                    font {
                        pixelSize: 28
                        family: root.robotoRegularFontLoader.name
                    }
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Rectangle {
                anchors {
                    left: parent.left
                    top: parent.top
                    leftMargin: -20
                    topMargin: -20
                }
                width: dropIcon.width - 16
                height: dropIcon.height - 16
                radius: width / 2

                color: Style.base01Color

                ColoredImage {
                    id: dropIcon
                    anchors.centerIn: parent
                    color: Style.active01Color
                    source: dragHandle.dropTargetIcon
                }
            }
        }
    }

    Component.onCompleted: {
        Planck.createProperty("ShowTrackInfo", true, 3)
        Planck.createProperty("ToggleTrackPreview", true, 3)
    }

    // Sfumatura morbida tra le righe della Prepare List e il pannello nero delle copertine
    Item {
        visible: vinylCoverFlowPanel.visible
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: vinylCoverFlowPanel.left
        width: 44
        z: 14
        clip: true
        Rectangle {
            anchors.centerIn: parent
            width: parent.height
            height: parent.width
            rotation: -90
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.6; color: "#CC000000" }
                GradientStop { position: 1.0; color: "#000000" }
            }
        }
    }

    Item {
        id: vinylCoverFlowPanel
        visible: trackList.isPrepareBrowserView && trackListView.rowCount > 0
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: Math.min(310, Math.max(230, Math.round(trackList.width * 0.30)))
        z: 15
        clip: true

        property bool isScrollingTracks: false
        property real lastContentY: 0
        property int lastRowIdx: -1
        property real scrollShiftPx: 0
        property int scrollDir: 1

        function triggerStackMotion(dir) {
            if (!visible) return
            scrollDir = dir >= 0 ? 1 : -1
            isScrollingTracks = true
            cdjSettleTimer.restart()
        }

        Timer {
            id: cdjSettleTimer
            interval: 260
            repeat: false
            onTriggered: {
                if (!trackListView.moving && !trackListView.dragging) {
                    vinylCoverFlowPanel.isScrollingTracks = false
                } else {
                    cdjSettleTimer.restart()
                }
            }
        }

        // 60 FPS continuous conveyor motion while scrolling
        Timer {
            id: cdjConveyorTimer
            interval: 16
            repeat: true
            running: vinylCoverFlowPanel.visible && vinylCoverFlowPanel.isScrollingTracks
            onTriggered: {
                vinylCoverFlowPanel.scrollShiftPx = (vinylCoverFlowPanel.scrollShiftPx + (vinylCoverFlowPanel.scrollDir * 3.2)) % 110
                if (vinylCoverFlowPanel.scrollShiftPx < 0) vinylCoverFlowPanel.scrollShiftPx += 110
            }
        }

        // Watch both touch contentY and encoder currentRowIndex reliably
        Timer {
            id: cdjScrollWatchTimer
            interval: 50
            repeat: true
            running: vinylCoverFlowPanel.visible
            onTriggered: {
                const cy = trackListView.contentY
                const ri = trackListView.currentRowIndex
                if (Math.abs(cy - vinylCoverFlowPanel.lastContentY) > 0.5) {
                    const d = cy - vinylCoverFlowPanel.lastContentY
                    vinylCoverFlowPanel.lastContentY = cy
                    vinylCoverFlowPanel.triggerStackMotion(-d)
                }
                if (ri !== vinylCoverFlowPanel.lastRowIdx) {
                    const d2 = ri - vinylCoverFlowPanel.lastRowIdx
                    vinylCoverFlowPanel.lastRowIdx = ri
                    vinylCoverFlowPanel.triggerStackMotion(-d2)
                }
            }
        }

        // Fondo nero puro ad alta risoluzione che copre le linee delle righe vuote a destra
        Rectangle {
            anchors.fill: parent
            color: "#000000"
        }

        // Contatore "Total Track N" in alto a destra stile CDJ-2000
        Text {
            id: cdjTotalTracksLabel
            anchors.top: parent.top
            anchors.topMargin: 12
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Total Track " + trackListView.rowCount
            color: "#F4F6FA"
            font.pixelSize: 20
            font.bold: true
        }

        // Cornice copertina stile Pioneer CDJ-2000 centrata esattamente al centro della finestra a destra
        Item {
            id: cdjFrameWrapper
            readonly property real boxSize: Math.min(parent.width - 48, Math.max(148, Math.round(parent.height * 0.52)))
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -6
            width: boxSize + 36
            height: boxSize + 32

            // Riquadro principale CDJ-2000
            Rectangle {
                id: cdjCoverFrame
                visible: !vinylCoverFlowPanel.isScrollingTracks
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                width: cdjFrameWrapper.boxSize
                height: cdjFrameWrapper.boxSize
                radius: 0
                border.color: "#D0D6E0"
                border.width: 2
                clip: true
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#363D4A" }
                    GradientStop { position: 0.45; color: "#141820" }
                    GradientStop { position: 1.0; color: "#050608" }
                }

                // Scorrimento fluido delle copertine dentro la cornice CDJ-2000
                PathView {
                    id: vinylPathView
                    anchors.fill: parent
                    anchors.margins: 2
                    opacity: vinylCoverFlowPanel.isScrollingTracks ? 0.0 : 1.0
                    Behavior on opacity { NumberAnimation { duration: 160 } }
                    model: trackListView.model
                    pathItemCount: 3
                    preferredHighlightBegin: 0.5
                    preferredHighlightEnd: 0.5
                    highlightRangeMode: PathView.StrictlyEnforceRange
                    highlightMoveDuration: 220
                    dragMargin: width
                    interactive: true
                    clip: true

                    currentIndex: Math.max(0, Math.min(count - 1, trackListView.currentRowIndex))
                    onCurrentIndexChanged: {
                        if (vinylCoverFlowPanel.visible && currentIndex >= 0) {
                            vinylCoverFlowPanel.isScrollingTracks = true
                            vinylCoverFlowPanel.scrollPhase = (vinylCoverFlowPanel.scrollPhase + 1) % 12
                            cdjSettleTimer.restart()
                            if (currentIndex !== trackListView.currentRowIndex) {
                                trackListView.currentRowIndex = currentIndex
                                trackListView.positionViewAtIndex(currentIndex)
                            }
                        }
                    }

                    path: Path {
                        startX: vinylPathView.width * 0.5
                        startY: -vinylPathView.height * 1.15
                        PathAttribute { name: "itemOpacity"; value: 1.0 }

                        PathLine {
                            x: vinylPathView.width * 0.5
                            y: vinylPathView.height * 0.5
                        }
                        PathAttribute { name: "itemOpacity"; value: 1.0 }

                        PathLine {
                            x: vinylPathView.width * 0.5
                            y: vinylPathView.height * 2.15
                        }
                        PathAttribute { name: "itemOpacity"; value: 1.0 }
                    }

                    delegate: Item {
                        id: vinylCard
                        width: vinylPathView.width
                        height: vinylPathView.height
                        opacity: PathView.itemOpacity !== undefined ? PathView.itemOpacity : 1.0

                        readonly property string songTitle: (typeof song !== "undefined" && song) ? String(song) : ""
                        readonly property string songArtist: (typeof artist !== "undefined" && artist) ? String(artist) : ""
                        readonly property string rawArt: (typeof albumArt !== "undefined" && albumArt) ? String(albumArt) : ""
                        readonly property string resolvedArt: {
                            var u = rawArt
                            if ((!u || u === "image://streaming/") && typeof root !== "undefined" && root.scRowArt && root.scScope !== "tidal" && songTitle !== "") {
                                u = String(root.scRowArt(root.scPlainTitle(songTitle), songArtist, root.scArtMissGen) || "")
                            }
                            if (u.indexOf("100x100") >= 0) u = u.replace("100x100", "600x600")
                            else if (u.indexOf("200x200") >= 0) u = u.replace("200x200", "600x600")
                            else if (u.indexOf("300x300") >= 0) u = u.replace("300x300", "600x600")
                            return u
                        }

                        Image {
                            id: hiResCover
                            anchors.fill: parent
                            source: vinylCard.resolvedArt
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                            asynchronous: true
                            cache: true
                            visible: status === Image.Ready && String(source) !== ""
                        }

                        // Simbolo nota musicale stile CDJ-2000 quando il brano non ha copertina
                        Text {
                            anchors.centerIn: parent
                            visible: !hiResCover.visible
                            text: "♪"
                            color: "#DCE2EC"
                            font.pixelSize: Math.round(parent.height * 0.46)
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (vinylPathView.currentIndex !== index) {
                                    vinylPathView.currentIndex = index
                                } else {
                                    trackList.rowDoubleClicked(index)
                                }
                            }
                        }
                    }
                }
            }

            // Pila dinamica stile Pioneer CDJ-2000 Tag List: cresce con Total Track e illumina in blu la posizione corrente
            Item {
                id: cdjDynamicStack
                anchors.fill: parent
                clip: true
                readonly property bool fullScrollMode: vinylCoverFlowPanel.isScrollingTracks
                readonly property int baseOffsetY: fullScrollMode ? 6 : (cdjCoverFrame.height + 3)
                readonly property int stepSpacing: fullScrollMode ? 11 : 5
                readonly property int maxLines: fullScrollMode ? 22 : Math.max(1, Math.min(7, trackListView.rowCount))

                Repeater {
                    model: 24
                    Rectangle {
                        readonly property int shift: cdjDynamicStack.fullScrollMode ? Math.round((vinylCoverFlowPanel.scrollShiftPx * 1.8) % cdjDynamicStack.stepSpacing) : 0
                        readonly property int lineY: cdjDynamicStack.baseOffsetY + (index * cdjDynamicStack.stepSpacing) + shift - (cdjDynamicStack.fullScrollMode ? cdjDynamicStack.stepSpacing : 0)
                        visible: index <= cdjDynamicStack.maxLines && lineY >= (cdjDynamicStack.fullScrollMode ? 0 : cdjDynamicStack.baseOffsetY) && lineY <= cdjDynamicStack.height
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: lineY
                        width: Math.round(cdjDynamicStack.fullScrollMode ? (cdjCoverFrame.width * 0.65 + (lineY * 0.38)) : (cdjCoverFrame.width + 8 + ((lineY - cdjDynamicStack.baseOffsetY) * 1.2)))
                        height: 2
                        antialiasing: false
                        color: index < 2 ? "#F5F8FC" : (index < 6 ? "#D4DCE8" : (index < 12 ? "#A8B4C6" : "#6C798C"))
                    }
                }
            }
        }

        // Titolo e Artista del brano selezionato sotto il piedistallo CDJ-2000
        Column {
            anchors.top: cdjFrameWrapper.bottom
            anchors.topMargin: 6
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 14
            spacing: 2
            readonly property var curItem: vinylPathView.currentItem
            Text {
                width: parent.width
                text: parent.curItem ? parent.curItem.songTitle : ""
                color: "#FFFFFF"
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                width: parent.width
                text: parent.curItem ? parent.curItem.songArtist : ""
                color: "#9AA4B5"
                font.pixelSize: 13
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
