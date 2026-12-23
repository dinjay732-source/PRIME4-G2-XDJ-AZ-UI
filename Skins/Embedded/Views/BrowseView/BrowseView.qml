import QtQuick 2.15
import QtQml 2.7
import QtQuick.Layouts 1.15
import airQuick 1.0
import StateMap 1.0
import Planck 1.0
import EngineOS.UI.Style 1.0
import "../../Items"
import "../../Items/MessageBoxes"
import "../Common"
import "../RemoteHostScreen"
import "../StatusBar"
import "../StatusBar/Controls"
import "../Streaming"
import "Components"

FocusScope {
    id: browseView
    objectName: "Browser"

    readonly property QObjProperty pEjectDatabaseSource: Planck.getProperty("/GUI/EjectDatabaseSource")
    readonly property bool ejectDatabaseSource: pEjectDatabaseSource && pEjectDatabaseSource.translator
        ? pEjectDatabaseSource.translator.state
        : false

    readonly property QObjProperty pFocusArea: Planck.getProperty("/Qml/ControlFocus/FocusArea")
    readonly property string focusArea: pFocusArea && pFocusArea.translator ? pFocusArea.translator.string : ""

    readonly property QObjProperty pTouchFxViewEnabled: Planck.getProperty("/GUI/TouchFxViewEnabled")
    readonly property bool touchFxViewEnabled: pTouchFxViewEnabled.translator && pTouchFxViewEnabled.translator.state

    readonly property QObjProperty pCurrentDevice: Planck.getProperty(
        "/Client/Librarian/DevicesController/CurrentDevice"
    )
    readonly property string currentDevice: pCurrentDevice && pCurrentDevice.translator
        ? pCurrentDevice.translator.string
        : ""

    readonly property QObjProperty pSidebarCollections: Planck.getProperty("/Client/Librarian/SidebarCollections")
    readonly property var collections: pSidebarCollections && pSidebarCollections.translator
        ? pSidebarCollections.translator.entries
        : []

    readonly property QObjProperty pCollections: Planck.getProperty("/Client/Librarian/Collections")
    readonly property string currentCollection: pCollections && pCollections.translator
        ? pCollections.translator.string
        : ""

    readonly property QObjProperty pCollectionCategory: Planck.getProperty("/Client/Librarian/CollectionCategories")
    readonly property string currentCollectionCategory: pCollectionCategory && pCollectionCategory.translator
        ? pCollectionCategory.translator.string
        : ""

    readonly property QObjProperty pSongEditMode: Planck.getProperty("/Client/Librarian/SongEditMode")
    readonly property bool songEditMode: pSongEditMode && pSongEditMode.translator
        ? pSongEditMode.translator.state
        : false

    readonly property QObjProperty pSongEditCollection: Planck.getProperty("/Client/Librarian/SongEditCollection")
    readonly property string songEditCollection: pSongEditCollection && pSongEditCollection.translator
        ? pSongEditCollection.translator.string
        : ""

    readonly property string viewCollection: songEditMode ? songEditCollection : currentCollection

    readonly property QObjProperty pBack: Planck.getRedirectProperty("/Qml/ControlFocus/Back")

    readonly property QObjProperty pSongListLayoutStyle: Planck.getProperty("/GUI/SongListLayoutStyle")
    readonly property string songListLayoutStyle: pSongListLayoutStyle && pSongListLayoutStyle.translator
        ? pSongListLayoutStyle.translator.string
        : "Large"

    property alias trackListObject: trackList
    property bool showFiltersPanel: false

    readonly property bool trackListEmpty: trackList.rowCount === 0
    readonly property bool trackListUpdating: trackList.updating
    readonly property bool trackListUpdatingHintVisible: trackList.updatingHintVisible
    readonly property bool streamingFiltersVisible: streamingFilter.visible
    readonly property var trackListCollectionController: trackList.collectionController
    readonly property bool isPortraitView: PlanckGUI.views.isPortrait
    readonly property bool isLandscapeView: !isPortraitView
    readonly property StreamingInterfaceController streamingInterfaceController: Planck.librarianController
        .streamingInterfaceController
    property bool streamingAccountSelected: streamingInterfaceController.accountSelected
    property bool streamingSearch: currentCollection === CollectionNameStreamingSearch && streamingAccountSelected
    property StreamingProviderInterface provider: Planck.librarianController.streamingInterfaceController
        .selectedProvider
    property string providerType: provider ? provider.providerType : ""
    property bool playlistBankRecallInProgress: Planck.librarianController.playlistBankController
        .playlistBankRecallInProgress

    property bool azForceFullTrackList: false
    property bool azSsdReady: false
    readonly property QObjProperty pCollectionBrowseBehavior: Planck.getProperty("/Client/Preferences/Profile/Application/CollectionBrowseBehavior")
    readonly property bool isBrowseOpenMode: pCollectionBrowseBehavior && pCollectionBrowseBehavior.translator ? (pCollectionBrowseBehavior.translator.index === 1 || String(pCollectionBrowseBehavior.translator.string).toLowerCase() === "open") : false
    onIsBrowseOpenModeChanged: if (!isBrowseOpenMode) azForceFullTrackList = false
    property bool showPlaylistTree: !azForceFullTrackList && !PlanckGUI.views.browseViewController.showExtendedTrackList
    Timer { id: azSsdGuardTimer; interval: 700; running: true; onTriggered: browseView.azSsdReady = true }
    readonly property QObjProperty pPrevFocusArea: Planck.getProperty("/Qml/ControlFocus/PreviousFocusArea")
    Connections {
        target: browseView.pPrevFocusArea ? browseView.pPrevFocusArea.translator : null
        function onStateChanged() {
            if (browseView.azForceFullTrackList || (PlanckGUI.views.browseViewController && PlanckGUI.views.browseViewController.showExtendedTrackList)) { browseView.azForceFullTrackList = false; if (PlanckGUI.views.browseViewController) PlanckGUI.views.browseViewController.showExtendedTrackList = false }
        }
    }
    function azOpenFullScreenPlaylist() {
        if (!browseView.isBrowseOpenMode) return
        browseView.azForceFullTrackList = true
        if (browseView.pFocusArea && browseView.pFocusArea.translator) {
            browseView.pFocusArea.translator.string = FocusAreaTracklist
        }
    }
    property bool isCurrentRemoteHostScreenCollection: browseView.currentCollection ===
        CollectionNameRemoteHostScreenPlaylists
    onIsCurrentRemoteHostScreenCollectionChanged: {
        toggleExtendedTrackListView()
    }
    Connections {
        target: PlanckGUI.views.browseViewController
        function onShowExtendedTrackListChanged() {
            browseView.toggleExtendedTrackListView()
        }
    }
    function toggleExtendedTrackListView() {
        if (browseView.isPortraitView &&
            ((filters && filters.enabled) || (streamingFilter && streamingFilter.enabled)) &&
            !isCurrentRemoteHostScreenCollection) {
            return
        }

        const bottomDetectionThreshold = 50
        const tracksFromEndToShowOffset = 10

        let wasScrolledToBottom = false
        if (browseView.isPortraitView && trackList.contentHeight > 0) {
            const distanceFromBottom = trackList.contentHeight - (trackList.contentY + trackList.height)
            wasScrolledToBottom = distanceFromBottom <= bottomDetectionThreshold
        }


        if (browseView.isPortraitView && !browseView.showPlaylistTree) {
            Qt.callLater(function () {
                if (wasScrolledToBottom) {
                    const targetIndex = Math.max(0, trackList.rowCount - tracksFromEndToShowOffset)
                    trackList.positionViewAtIndex(targetIndex)
                } else {
                    trackList.positionViewAtCurrentIndex()
                }
            })
        }
    }

    Connections {
        target: Planck.getProperty("/Qml/CloseCurrentDialogAndShowBrowseView").translator
        enabled: browseView.touchFxViewEnabled
        function onStateChanged() {
            const pCloseDialogs = Planck.getProperty("/GUI/CloseDialogs")
            if (pCloseDialogs.translator && !pCloseDialogs.translator.state) {
                pCloseDialogs.translator.state = true
            }
            const pShowBrowseView = Planck.getProperty("/GUI/ShowBrowseView")
            if (pShowBrowseView.translator && !pShowBrowseView.translator.state) {
                pShowBrowseView.translator.state = true
            }
        }
    }

    signal updateStreamingPlaylistWhenEnabled()
    signal updateStreamingSearchWhenEnabled()
    signal resetFilter()
    signal selectFilter()
    signal retriggerSearch()
    signal resetSearch()

    onFocusAreaChanged: {
        if (focusArea === FocusAreaCollections) { browseView.azForceFullTrackList = false; if (PlanckGUI.views.browseViewController) PlanckGUI.views.browseViewController.showExtendedTrackList = false }
        if (!isPortraitView || browseView.currentCollection !== CollectionNameSearch || browseView.SongEditMode) {
            return
        }

        if (focusArea === FocusAreaCollections) {
            showFiltersPanel = true
        }
    }

    onShowFiltersPanelChanged: {
        if (browseView.isPortraitView && !showFiltersPanel) {
            pFocusArea.translator.string = FocusAreaTracklist
        }
    }

    onCurrentCollectionChanged: {
        switch (currentCollection) {
            case CollectionNameCraylist:
                craylist.updateContentWhenEnabled = !craylist.enabled
                break

            case CollectionNameHistory:
                history.updateContentWhenEnabled = !history.enabled
                break

            case CollectionNameFiles:
                files.updateContentWhenEnabled = !files.enabled
                break

            case CollectionNameSearch:
                Planck.librarianController.craylistController.rememberSearchListIndex()
                Planck.librarianController.craylistController.setSearchMode(
                    Planck.librarianController.craylistController.lastSearchMode,
                    true
                )
                browseView.resetFilter()
                break

            case CollectionNameStreamingFiles:
                statusBar.filtersApplied = false
                streamingFiles.updateContentWhenEnabled = !streamingFiles.enabled
                break

            case CollectionNameStreamingPlaylists:
                statusBar.filtersApplied = false
                updateStreamingPlaylistWhenEnabled()
                break

            case CollectionNameStreamingSearch:
                Planck.librarianController.streamingPlaylistsController.setSearchMode(
                    Planck.librarianController.streamingPlaylistsController.lastSearchMode,
                    true
                )
                statusBar.filtersApplied = false
                updateStreamingSearchWhenEnabled()
                break
        }
    }

    onCurrentDeviceChanged: {
        if (currentCollectionCategory === CollectionCategoryPlanck ||
            currentCollectionCategory === CollectionCategoryOfflineLibrary) {
            if (currentDevice.length > 0) {
                if (currentCollectionCategory === CollectionCategoryPlanck &&
                    Planck.librarianController.isCurrentlySelectedDatabaseEmpty() &&
                    !Planck.librarianController.isStreamingDevice(currentDevice)) {
                    pCollections.translator.string = CollectionNameFiles
                } else {
                    pCollections.translator.string = CollectionNameCraylist
                }
            }
            resetSearch()
        }
        azSsdReady = false
        azSsdGuardTimer.restart()
    }

    GridLayout {
        anchors.fill: parent
        flow: browseView.isPortraitView ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: 2
        columnSpacing: 2
        Item {
            z: 2
            id: playlistTree
            objectName: "Browser_Playlist_Tree"

            property alias playlistTreeAnimationRunning: playlistTreeAnimation.running
            readonly property int portraitPlaylistMaxHeight: parent.height * 0.5
            readonly property int landscapePlaylistMaxWidth: 403
            readonly property int playlistMaxSize: browseView.isPortraitView
                ? portraitPlaylistMaxHeight
                : landscapePlaylistMaxWidth
            property int playlistCurrentSize: browseView.showPlaylistTree ? playlistMaxSize : 0

            Behavior on playlistCurrentSize {
                enabled: !browseView.playlistBankRecallInProgress
                PropertyAnimation {
                    id: playlistTreeAnimation
                    duration: Style.animationDuration
                    easing.type: browseView.isPortraitView && playlistTree.visible ? Easing.InCubic : Easing.OutCubic
                }
            }

            Layout.fillHeight: browseView.isLandscapeView
            Layout.fillWidth: browseView.isPortraitView
            Layout.preferredWidth: browseView.isPortraitView ? 0 : playlistCurrentSize
            Layout.preferredHeight: browseView.isPortraitView
                ? !browseView.showFiltersPanel && trackList.hasSearch
                    ? 80
                    : playlistCurrentSize
                : 0
            focus: playlistCurrentSize !== 0 &&
                !playlistTreeAnimationRunning &&
                !browseView.playlistBankRecallInProgress
            visible: playlistCurrentSize !== 0

            function onContainerVisibleChanged(container) {
                if (container.visible) {
                    container.updateContent()
                }
            }

            Craylist {
                id: craylist
                objectName: "Browser_Craylists"
                anchors.fill: parent
                songEditMode: browseView.songEditMode
                enabled: browseView.currentCollection === CollectionNameCraylist
                visible: enabled && playlistTree.visible
                trackListCount: trackList.rowCount
                onContentUpdateOnEnabled: Qt.callLater(trackList.requestViewUpdate)
                rememberLocationViewId: "CraylistBreadcrumbViewRememberLocation"
                Connections {
                    target: craylist.pControllerAction ? craylist.pControllerAction.translator : null
                    function onStateChanged() {
                        if (craylist.pControllerAction && craylist.pControllerAction.translator && craylist.pControllerAction.translator.state) {
                            if (browseView.azSsdReady && (!craylist.currentItemChildModel || !craylist.currentItemChildModel.hasChildren)) {
                                Qt.callLater(browseView.azOpenFullScreenPlaylist)
                            }
                        }
                    }
                }
            }

            Rectangle {
                // Empty rectangle needed so the animation doesn't show the background color
                id: preparelist
                objectName: "Browser_Prepare"
                anchors.fill: parent
                enabled: browseView.currentCollection === CollectionNamePreparelist
                visible: enabled && playlistTree.visible
                color: Style.surface01Color
            }

            Historylist {
                id: history
                objectName: "Browser_History"
                anchors.fill: parent
                songEditMode: browseView.songEditMode
                enabled: browseView.currentCollection === CollectionNameHistory
                visible: enabled && playlistTree.visible
                trackListCount: trackList.rowCount
                onContentUpdateOnEnabled: Qt.callLater(trackList.requestViewUpdate)
                rememberLocationViewId: "HistoryBreadcrumbViewRememberLocation"
                Connections {
                    target: history.pControllerAction ? history.pControllerAction.translator : null
                    function onStateChanged() {
                        if (history.pControllerAction && history.pControllerAction.translator && history.pControllerAction.translator.state) {
                            if (browseView.azSsdReady && (!history.currentItemChildModel || !history.currentItemChildModel.hasChildren)) {
                                Qt.callLater(browseView.azOpenFullScreenPlaylist)
                            }
                        }
                    }
                }
            }

            Files {
                id: files
                objectName: "Browser_Files"
                anchors.fill: parent
                songEditMode: browseView.songEditMode
                enabled: browseView.currentCollection === CollectionNameFiles
                visible: enabled && playlistTree.visible
                trackListCount: trackList.rowCount
                onContentUpdateOnEnabled: Qt.callLater(trackList.requestViewUpdate)
                Connections {
                    target: (files) && (files).pControllerAction ? (files).pControllerAction.translator : null
                    function onStateChanged() {
                        var ctrl = (files) ? (files).pControllerAction : null
                        if (ctrl && ctrl.translator && ctrl.translator.state) {
                            if (browseView.azSsdReady && (!(files).currentItemChildModel || !(files).currentItemChildModel.hasChildren)) {
                                Qt.callLater(browseView.azOpenFullScreenPlaylist)
                            }
                        }
                    }
                }
            }

            Loader {
                id: streamingPlaylists
                anchors.fill: parent
                active: browseView.streamingAccountSelected
                sourceComponent: StreamingPlaylists {
                    objectName: "Browser_Streaming_Playlists"
                    anchors.fill: parent
                    songEditMode: browseView.songEditMode
                    enabled: browseView.currentCollection === CollectionNameStreamingPlaylists
                    visible: enabled && playlistTree.visible
                    trackListCount: trackList.rowCount
                    onContentUpdateOnEnabled: Qt.callLater(trackList.requestViewUpdate)
                    isActive: enabled

                    id: streamingPlaylistsItem
                    Connections {
                        target: browseView
                        function onUpdateStreamingPlaylistWhenEnabled() {
                            updateContentWhenEnabled = true
                        }
                    }
                Connections {
                    target: (streamingPlaylistsItem) && (streamingPlaylistsItem).pControllerAction ? (streamingPlaylistsItem).pControllerAction.translator : null
                    function onStateChanged() {
                        var ctrl = (streamingPlaylistsItem) ? (streamingPlaylistsItem).pControllerAction : null
                        if (ctrl && ctrl.translator && ctrl.translator.state) {
                            if ((!(streamingPlaylistsItem).currentItemChildModel || !(streamingPlaylistsItem).currentItemChildModel.hasChildren)) {
                                Qt.callLater(browseView.azOpenFullScreenPlaylist)
                            }
                        }
                    }
                }
                }
            }

            StreamingFiles {
                id: streamingFiles
                objectName: "Streaming_Browser_Files"
                anchors.fill: parent
                songEditMode: browseView.songEditMode
                enabled: browseView.currentCollection === CollectionNameStreamingFiles
                visible: enabled && playlistTree.visible
                trackListCount: trackList.rowCount
                onContentUpdateOnEnabled: Qt.callLater(trackList.requestViewUpdate)
                isActive: enabled
            }

            Loader {
                id: remoteHostScreenPlaylists
                anchors.fill: parent
                active: true
                sourceComponent: RemoteHostScreenPlaylists {
                    objectName: "Browser_Remote_Screen_Host_Playlists"
                    anchors.fill: parent
                    enabled: browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists
                    visible: browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists &&
                        playlistTree.visible
                    trackListCount: trackList.rowCount
                }
            }

            ColumnLayout {
                id: searchLayout
                objectName: "SearchLayout"
                anchors.fill: parent
                visible: trackList.hasSearch
                spacing: browseView.isPortraitView ? 0 : 4

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 80
                    visible: browseView.isPortraitView

                    LegacyStatusBar {
                        id: statusBar
                        anchors.fill: parent
                        expandedStatusBarEnabled: true
                        filtersApplied: false
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Filters {
                        id: filters
                        objectName: "Browser_TrackList_Filters"
                        enabled: trackList.hasFilter
                        visible: enabled
                        anchors.fill: parent

                        pControllerCurrentIndex: Planck.getProperty(
                            "/Client/Librarian/FilterBoxController/CurrentIndex"
                        )
                        pControllerAction: Planck.getProperty(
                            "/Client/Librarian/FilterBoxController/OpenOrCloseCurrentIndex"
                        )
                        verticalMissingContentHintOffset: -94
                        trackListCount: trackList.rowCount
                        onIsRootLevelChanged: {
                            if (enabled && isRootLevel) {
                                filters.filtersApplied = false
                                Planck.librarianController.craylistController.select(
                                    Planck.librarianController.craylistController.lastSelectedIndex
                                )
                                browseView.retriggerSearch()
                            }
                        }
                        onFiltersAppliedChanged: {
                            statusBar.filtersApplied = filters.filtersApplied
                        }
                        onEnabledChanged: {
                            if (browseView.isLandscapeView) {
                                return
                            }
                            browseView.showPlaylistTree = true
                        }
                        Connections {
                            target: browseView
                            function onResetFilter() {
                                statusBar.filtersApplied = false
                                filters.reset()
                            }
                        }
                        Connections {
                            target: browseView
                            function onSelectFilter() {
                                filters.select()
                            }
                        }
                    }

                    StreamingFilter {
                        id: streamingFilter
                        enabled: browseView.streamingSearch && !filters.enabled
                        visible: enabled
                        trackListCount: trackList.rowCount
                        isActive: enabled
                        anchors.fill: parent

                        Connections {
                            target: browseView
                            function onUpdateStreamingSearchWhenEnabled() {
                                streamingFilter.updateContentWhenEnabled = true
                            }
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        height: 8
                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: Style.surfaceCast01Color
                            }
                            GradientStop {
                                position: 1
                                color: "transparent"
                            }
                        }
                    }
                }
            }
        }

        Component {
            id: singleLibraryViewHeaderComponent

            SingleLibraryViewHeader {
                objectName: "SingleLibraryViewHeader"

                readonly property bool isRemoteHostScreenView: browseView.currentCollection ===
                        CollectionNameRemoteHostScreenPlaylists && PlanckGUI.views.remoteHostScreenLibraryView

                Layout.fillWidth: true
                Layout.preferredHeight: listNameCurrentHeight
                z: 2
                visible: browseView.isPortraitView &&
                    (!browseView.showPlaylistTree || playlistTree.playlistTreeAnimationRunning) &&
                    browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists &&
                    PlanckGUI.views.browseViewController.showSingleLibraryView
                opacity: playlistTree.visible ? 0 : 1

                pCurrentIndex: Planck.getProperty(
                    "/Client/Librarian/RemoteHostScreenSingleLibraryViewHeader/CurrentIndex"
                )
                pFocusArea: Planck.getProperty("/Qml/ControlFocus/FocusArea")
                touchEnabled: PlanckGUI.views.browseViewController.showSingleLibraryView &&
                    !PlanckGUI.views.remoteHostScreenLibraryView.collectionHeaderSelectable

                listNameHeight: 80
                listNameCurrentHeight: browseView.showPlaylistTree ? 0 : listNameHeight
                backEnabled: browseView.currentCollection !== CollectionNamePreparelist
                backButtonVisible: isRemoteHostScreenView
                    ? PlanckGUI.views.remoteHostScreenLibraryView.headerHasParent
                    : false
                forwardEnabled: isRemoteHostScreenView
                    ? PlanckGUI.views.remoteHostScreenLibraryView.headerHasChildren
                    : false
                forwardButtonVisible: isRemoteHostScreenView
                    ? PlanckGUI.views.remoteHostScreenLibraryView.headerHasChildren
                    : false
                playlistBankRecallInProgress: browseView.playlistBankRecallInProgress
                listNameAnimationEasingType: playlistTree.visible ? Easing.InCubic : Easing.OutCubic
                iconSource: isRemoteHostScreenView
                    ? PlanckGUI.views.remoteHostScreenLibraryView.playlistCurrentIcon
                    : ""
                iconAdjustsForDayMode: isRemoteHostScreenView
                    ? PlanckGUI.views.remoteHostScreenLibraryView.playlistCurrentIconAdjustsForDayMode
                    : false

                onForwardClicked: {
                    PlanckGUI.views.remoteHostScreenLibraryView &&
                        PlanckGUI.views.remoteHostScreenLibraryView.forwardButtonPressed()
                }

                onBackClicked: {
                    PlanckGUI.views.remoteHostScreenLibraryView &&
                        PlanckGUI.views.remoteHostScreenLibraryView.backButtonPressed()
                }
            }
        }

        Component {
            id: listNameContainerComponent

            Item {
                id: listNameContainer
                objectName: "ListNameContainer"
                readonly property int listNameHeight: 80
                property int listNameCurrentHeight: browseView.showPlaylistTree ? 0 : listNameHeight
                Layout.fillWidth: true
                Layout.preferredHeight: listNameCurrentHeight
                z: 2
                visible: browseView.isPortraitView &&
                    (!browseView.showPlaylistTree || playlistTree.playlistTreeAnimationRunning) &&
                    (browseView.currentCollection === CollectionNameCraylist ||
                        browseView.currentCollection === CollectionNameFiles ||
                        browseView.currentCollection === CollectionNameHistory ||
                        browseView.currentCollection === CollectionNameStreamingFiles ||
                        browseView.currentCollection === CollectionNameStreamingPlaylists ||
                        browseView.currentCollection === CollectionNamePreparelist ||
                        (browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists &&
                            !PlanckGUI.views.browseViewController.showSingleLibraryView))

                opacity: playlistTree.visible ? 0 : 1

                Rectangle {
                    objectName: "ListNameBackground"
                    anchors.fill: parent
                    color: mouseArea.pressed ? Style.focus02Color : Style.focus01Color
                }

                ListName {
                    id: listName
                    visible: listNameContainer.listNameCurrentHeight === listNameContainer.listNameHeight
                    anchors.fill: parent
                    showFolderNameInFolderView: true
                    customFont: headerFont.font
                    iconSource: browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists &&
                    PlanckGUI.views.remoteHostScreenLibraryView
                        ? PlanckGUI.views.remoteHostScreenLibraryView.playlistCurrentIcon
                        : ""
                    iconAdjustsForDayMode: browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists &&
                    PlanckGUI.views.remoteHostScreenLibraryView
                        ? PlanckGUI.views.remoteHostScreenLibraryView.playlistCurrentIconAdjustsForDayMode
                        : false
                    AIRFont {
                        id: headerFont
                        pointSizeF: 26
                        family: root.robotoRegularFontLoader.name
                    }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    enabled: browseView.currentCollection !== CollectionNamePreparelist
                    onClicked: {
                        PlanckGUI.views.browseViewController.showExtendedTrackList =
                            !PlanckGUI.views.browseViewController.showExtendedTrackList
                        if (pBack.translator) {
                            pBack.translator.state = true
                        }
                        if (browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists &&
                            browseView.pFocusArea &&
                            browseView.pFocusArea.translator) {
                            browseView.pFocusArea.translator.string = FocusAreaCollections
                        }
                    }
                }

                Behavior on listNameCurrentHeight {
                    enabled: !browseView.playlistBankRecallInProgress
                    PropertyAnimation {
                        id: listNameAnimation
                        duration: Style.animationDuration
                        easing.type: playlistTree.visible ? Easing.InCubic : Easing.OutCubic
                    }
                }
            }
        }

        Loader {
            id: headerLoader

            Layout.fillWidth: true
            Layout.preferredHeight: item ? item.listNameCurrentHeight : 0
            z: 2

            visible: browseView.isPortraitView &&
                (!browseView.showPlaylistTree || playlistTree.playlistTreeAnimationRunning)

            readonly property bool loadSingleLibraryViewHeader: browseView.currentCollection ===
                    CollectionNameRemoteHostScreenPlaylists &&
                PlanckGUI.views.browseViewController.showSingleLibraryView

            sourceComponent: loadSingleLibraryViewHeader ? singleLibraryViewHeaderComponent : listNameContainerComponent
        }

        Item {
            Layout.fillHeight: true
            Layout.fillWidth: true
            z: 1
            TrackList {
                id: trackList
                objectName: "Browser_TrackList"
                anchors.fill: parent

                visible: browseView.currentCollectionCategory === CollectionCategoryRemoteHostScreen ||
                    browseView.currentCollectionCategory === CollectionCategoryOfflineLibrary ||
                    browseView.currentCollectionCategory === CollectionCategoryPlanck ||
                    streamingAccountSelected
                hasSearchRefineMenu: Planck.getProperty("/Client/Librarian/CollectionCategories").translator.string ===
                        CollectionCategoryPlanck ||
                    Planck.getProperty("/Client/Librarian/CollectionCategories").translator.string ===
                        CollectionCategoryOfflineLibrary ||
                    Planck.librarianController.streamingInterfaceController.hasSearchRefineMenu
                hasSearch: browseView.currentCollection === CollectionNameSearch && !browseView.SongEditMode
                hasFilter: browseView.currentCollection === CollectionNameSearch && !browseView.SongEditMode

                showFileNamesOnly: (viewCollection === CollectionNameFiles || alwaysShowFileNamesOnly) &&
                    currentCollectionCategory === CollectionCategoryPlanck
                dragHandleObjectName: "Browser_TrackList_DragHandle"

                currentCollection: browseView.currentCollection
                currentCollectionCategory: browseView.currentCollectionCategory

                property bool alwaysShowFileNamesOnly: Planck.getProperty(
                    "/Client/Preferences/Profile/Application/DisplayFileName"
                ).translator.state

                onAlwaysShowFileNamesOnlyChanged: {
                    Planck.librarianController.collectionController.sortColumn("bpm", Qt.AscendingOrder, false)
                }

                isPrepareList: viewCollection === CollectionNamePreparelist
                isFileSystemList: viewCollection === CollectionNameFiles ||
                    viewCollection === CollectionNameStreamingFiles
                isHybridModeSource: viewCollection === CollectionNameRemoteHostScreenPlaylists
                collectionController: Planck.librarianController.currentCollectionController
                model: collectionController.collectionModel
                pCurrentIndex: Planck.getProperty("/Client/Librarian/%1/CurrentIndex".arg(collectionController.who()))
                showTrackNumber: collectionController && collectionController.showTrackNumber
                activeDuringTrackInfoOverlay: true

                readonly property QObjProperty pSearching: Planck.getProperty("/Client/Librarian/Collection/Searching")
                readonly property bool isSearching: pSearching && pSearching.translator
                    ? pSearching.translator.state
                    : false

                missingContentHint: {
                    if (isSearching || collectionController.isCollectionJobRunning) {
                        ;("")
                    } else if (collectionController && collectionController.isCurrentCollectionFileSystem) {
                        ;("No tracks on this folder level.\nTracks may be contained in subfolders.")
                    } else if (collectionController && collectionController.isCurrentCollectionHistorylist) {
                        ;("Select a year or month folder, or a history list to view history content.")
                    } else {
                        ;("No Tracks Found")
                    }
                }
            }
        }
    }

    onStateChanged: {
        Qt.callLater(trackList.requestViewUpdate)
        Qt.callLater(trackList.positionViewAtCurrentIndex)
    }

    states: [
        State {
            name: "RemoteHostScreen"
            when: browseView.currentCollection === CollectionNameRemoteHostScreenPlaylists
        },
        State {
            name: "Preparelist"
            when: browseView.currentCollection === CollectionNamePreparelist
            PropertyChanges {
                target: trackList
                collectionController: Planck.librarianController.preparelistController
                pCurrentIndex: Planck.getProperty("/Client/Librarian/Preparelist/CurrentIndex")
                model: Planck.librarianController.devicesController.selectedDevicePreparelistModel
                showTrackNumber: false
                focusArea: FocusAreaPrepare
                focus: true
                missingContentHint: {
                    if (!currentDevice) {
                        ;("Unable to add tracks to the Prepare list with no source drive selected.\nInsert and select a valid source first.")
                    } else if (Planck.librarianController.devicesController.isCurrentDeviceReadOnly) {
                        ;("Unable to add tracks to the Prepare list with a read-only source drive.")
                    } else {
                        ;`No tracks have been added.<br>Add a track to the Prepare list ${
                            Config.device.useShiftBackAsPrepare
                                ? "by shift<br>pressing the Back button"
                                : Config.device.hasBrowseEncoder
                                  ? "by shift pressing the Browse knob"
                                  : "by swiping a track to the left"
                        }.`
                    }
                }
                verticalMissingContentHintOffset: -2
            }
        },
        State {
            name: "StreamingInfo"
            when: !browseView.streamingAccountSelected &&
                browseView.currentCollectionCategory === CollectionCategoryStreaming
            PropertyChanges {
                target: playlistTree
                focus: false
            }
            PropertyChanges {
                target: trackList
                visible: false
            }
        },
        State {
            name: "StreamingTrackPlaylists"
            when: browseView.streamingAccountSelected &&
                browseView.currentCollection === CollectionNameStreamingPlaylists
            PropertyChanges {
                target: trackList
                collectionController: Planck.librarianController.streamingCollectionController
                pCurrentIndex: Planck.getProperty("/Client/Librarian/StreamingCollection/CurrentIndex")
                model: collectionController ? collectionController.collectionModel : undefined
                focus: true
                missingContentHint: (Math.scI18n ? Math.scI18n.t("No Tracks Found") : "No Tracks Found")
            }
        },
        State {
            name: "StreamingTrackFiles"
            when: browseView.streamingAccountSelected && browseView.currentCollection === CollectionNameStreamingFiles
            PropertyChanges {
                target: trackList
                collectionController: Planck.librarianController.streamingCollectionController
                pCurrentIndex: Planck.getProperty("/Client/Librarian/StreamingCollection/CurrentIndex")
                model: collectionController ? collectionController.collectionModel : undefined
                focus: true
                missingContentHint: (Math.scI18n ? Math.scI18n.t("No Files Found") : "No Files Found")
            }
        },
        State {
            name: "StreamingTrackSearch"
            when: browseView.streamingAccountSelected && browseView.currentCollection === CollectionNameStreamingSearch
            PropertyChanges {
                target: playlistTree
                focus: false
            }
            PropertyChanges {
                target: trackList
                collectionController: Planck.librarianController.streamingCollectionController
                pCurrentIndex: Planck.getProperty("/Client/Librarian/StreamingCollection/CurrentIndex")
                model: collectionController ? collectionController.collectionModel : undefined
                showTrackNumber: false
                focus: true
                missingContentHint: (Math.scI18n ? Math.scI18n.t("No Tracks Found") : "No Tracks Found")
                hasSearch: true
            }
        }
    ]

    readonly property bool scOfflineAvailable: typeof CollectionCategoryOfflineLibrary !== "undefined"
    property bool scOfflineStockTidal: false
    readonly property bool scOfflineInCategory: scOfflineAvailable &&
        browseView.currentCollectionCategory === CollectionCategoryOfflineLibrary
    readonly property bool scOfflineActive: scOfflineInCategory &&
        !scOfflineStockTidal &&
        !(typeof root !== "undefined" && root && root.scOff && root.scOff("gateway"))

    property var scOfflineServices: []
    property var scOfflineTracks: []
    property string scOfflineSelectedService: ""
    property string scOfflineSelectedPlaylist: ""
    property string scOfflineSelectedPlaylistName: ""
    property int scOfflineTotalTracks: 0
    property real scOfflineTotalBytes: 0
    property bool scOfflineLoading: false
    property string scOfflineError: ""
    property string scOfflineToast: ""
    property string scOfflineConfirmRemoveKey: ""
    property bool scOfflineConfirmClearAll: false
    property var scOfflineOverviewXhr: null
    property var scOfflineTracksXhr: null
    property var scOfflinePrepareXhr: null

    function scOfflineAbortAll() {
        const ox = scOfflineOverviewXhr
        scOfflineOverviewXhr = null
        if (ox && ox.readyState > 0 && ox.readyState < 4) {
            try { ox.abort() } catch (e) {}
        }
        const tx = scOfflineTracksXhr
        scOfflineTracksXhr = null
        if (tx && tx.readyState > 0 && tx.readyState < 4) {
            try { tx.abort() } catch (e) {}
        }
        const px = scOfflinePrepareXhr
        scOfflinePrepareXhr = null
        if (px && px.readyState > 0 && px.readyState < 4) {
            try { px.abort() } catch (e) {}
        }
        scOfflineLoading = false
    }

    function scOfflineFormatBytes(bytes) {
        const b = Number(bytes || 0)
        if (b >= 1073741824) return (b / 1073741824).toFixed(1) + " GB"
        if (b >= 1048576) return Math.round(b / 1048576) + " MB"
        if (b >= 1024) return Math.round(b / 1024) + " KB"
        return b + " B"
    }

    function scOfflineFormatDuration(sec) {
        const s = Math.max(0, Math.floor(Number(sec || 0)))
        if (s <= 0) return ""
        const m = Math.floor(s / 60)
        const r = s % 60
        return m + ":" + (r < 10 ? "0" + r : "" + r)
    }

    function scOfflineDeckLabel(deck, compact) {
        if (compact) return "D" + deck
        if (typeof root === "undefined" || !root || !root.scT) return "Deck " + deck
        if (deck === 1) return root.scT("Deck 1")
        if (deck === 2) return root.scT("Deck 2")
        if (deck === 3) return root.scT("Deck 3")
        if (deck === 4) return root.scT("Deck 4")
        return "Deck " + deck
    }

    function scOfflineServiceDisplayName(svc) {
        if (!svc) return ""
        if (svc.id === "netease" && typeof root !== "undefined" && root && root.scT) {
            return root.scT("NetEase Cloud Music")
        }
        return svc.name || svc.id || ""
    }

    function scOfflineCurrentServiceObj() {
        for (let i = 0; i < scOfflineServices.length; i++) {
            if (scOfflineServices[i].id === scOfflineSelectedService) return scOfflineServices[i]
        }
        return null
    }

    function scOfflineShowToast(msg) {
        scOfflineToast = msg
        scOfflineToastTimer.restart()
    }

    function scOfflineDispatchDeckLoad(deck, trackPath) {
        if (!trackPath || !deck) return
        const prop = Planck.getProperty("/Client/Librarian/AddToDatabaseAndLoadToDeck%1".arg(deck))
        if (!prop || !prop.translator) return
        prop.translator.url = "file://" + String(trackPath).split("/").map(encodeURIComponent).join("/")
        const msg = (typeof root !== "undefined" && root && root.scT)
            ? root.scT("Loaded to Deck %1").arg(deck)
            : ("Loaded to Deck " + deck)
        scOfflineShowToast(msg)
    }

    function scOfflinePlaying(deck) {
        const p = Planck.getProperty("/Engine/Deck%1/PlayState".arg(deck))
        return !!(p && p.translator && p.translator.state)
    }

    function scOfflineFreeDeck(decks) {
        for (let i = 0; i < decks.length; i++) if (!scOfflinePlaying(decks[i])) return decks[i]
        return 0
    }

    function scOfflineMayLoad(deck, wasPlaying) {
        const p = Planck.getProperty("/Client/Preferences/Profile/Application/LockPlayingDeck")
        const locked = !!(p && p.translator) && p.translator.string === "On"
        if (deck && (!scOfflinePlaying(deck) || (wasPlaying && !locked))) return true
        const hint = "Pause playback to enable"
        scOfflineShowToast(typeof root !== "undefined" && root && root.scT ? root.scT(hint) : hint)
        return false
    }

    function scOfflineLoadToDeck(deck, track) {
        const trackPath = (track && typeof track === "object") ? (track.path || "") : String(track || "")
        if (!trackPath || !scOfflineActive || !scOfflineMayLoad(deck, true)) return
        const wasPlaying = scOfflinePlaying(deck)
        const serviceId = (track && typeof track === "object")
            ? (track.service || scOfflineSelectedService || "")
            : (scOfflineSelectedService || "")
        const trackId = (track && typeof track === "object") ? (track.id || "") : ""
        const prev = scOfflinePrepareXhr
        scOfflinePrepareXhr = null
        if (prev && prev.readyState > 0 && prev.readyState < 4) {
            try { prev.abort() } catch (e) {}
        }
        const x = new XMLHttpRequest()
        scOfflinePrepareXhr = x
        x.open("POST", "http://127.0.0.1:8080/v1/enginex/offline/prepare")
        x.setRequestHeader("Content-Type", "application/json")
        x.onreadystatechange = function() {
            if (x.readyState !== 4 || !scOfflineActive || scOfflinePrepareXhr !== x) return
            scOfflinePrepareXhr = null
            let loadPath = trackPath
            if (x.status === 200) {
                try {
                    const data = JSON.parse(x.responseText)
                    if (data && data.path) loadPath = String(data.path)
                } catch (e) {}
            }
            if (scOfflineMayLoad(deck, wasPlaying)) scOfflineDispatchDeckLoad(deck, loadPath)
        }
        try {
            x.send(JSON.stringify({ service: serviceId, id: trackId, path: trackPath }))
        } catch (e) {
            if (scOfflinePrepareXhr === x) scOfflinePrepareXhr = null
            scOfflineDispatchDeckLoad(deck, trackPath)
        }
    }

    function scOfflineFetchTracks(serviceId, playlistId) {
        if (!scOfflineActive) return
        if (!serviceId) {
            scOfflineTracks = []
            scOfflineLoading = false
            return
        }
        const prev = scOfflineTracksXhr
        scOfflineTracksXhr = null
        if (prev && prev.readyState > 0 && prev.readyState < 4) {
            try { prev.abort() } catch (e) {}
        }
        scOfflineLoading = true
        scOfflineError = ""
        let url = "http://127.0.0.1:8080/v1/enginex/offline/tracks?service=" + encodeURIComponent(serviceId)
        if (playlistId) url += "&playlist=" + encodeURIComponent(playlistId)
        const x = new XMLHttpRequest()
        scOfflineTracksXhr = x
        x.open("GET", url)
        x.onreadystatechange = function() {
            if (x.readyState !== 4 || !scOfflineActive || scOfflineTracksXhr !== x) return
            scOfflineTracksXhr = null
            scOfflineLoading = false
            if (x.status !== 200) {
                scOfflineTracks = []
                scOfflineError = (typeof root !== "undefined" && root && root.scT)
                    ? root.scT("Offline cache unavailable")
                    : "Offline cache unavailable"
                return
            }
            try {
                const data = JSON.parse(x.responseText)
                scOfflineTracks = data.tracks || []
            } catch (e) {
                scOfflineTracks = []
            }
        }
        x.send()
    }

    function scOfflineRefresh() {
        if (!scOfflineActive) return
        scOfflineAbortAll()
        scOfflineLoading = true
        scOfflineError = ""
        scOfflineConfirmRemoveKey = ""
        scOfflineConfirmClearAll = false
        const x = new XMLHttpRequest()
        scOfflineOverviewXhr = x
        x.open("GET", "http://127.0.0.1:8080/v1/enginex/offline")
        x.onreadystatechange = function() {
            if (x.readyState !== 4 || !scOfflineActive || scOfflineOverviewXhr !== x) return
            scOfflineOverviewXhr = null
            if (x.status !== 200) {
                scOfflineLoading = false
                scOfflineServices = []
                scOfflineTracks = []
                scOfflineError = (typeof root !== "undefined" && root && root.scT)
                    ? root.scT("Offline cache unavailable")
                    : "Offline cache unavailable"
                return
            }
            try {
                const data = JSON.parse(x.responseText)
                const svcs = data.services || []
                scOfflineServices = svcs
                scOfflineTotalTracks = Number(data.totalTracks || 0)
                scOfflineTotalBytes = Number(data.totalBytes || 0)
                let chosen = scOfflineSelectedService
                let exists = false
                for (let i = 0; i < svcs.length; i++) {
                    if (svcs[i].id === chosen) { exists = true; break }
                }
                if (!exists) {
                    chosen = ""
                    for (let i = 0; i < svcs.length; i++) {
                        if ((svcs[i].trackCount || 0) > 0) { chosen = svcs[i].id; break }
                    }
                    if (!chosen && svcs.length > 0) chosen = svcs[0].id
                    scOfflineSelectedService = chosen
                    scOfflineSelectedPlaylist = ""
                    scOfflineSelectedPlaylistName = ""
                }
                scOfflineFetchTracks(scOfflineSelectedService, scOfflineSelectedPlaylist)
            } catch (e) {
                scOfflineLoading = false
                scOfflineError = (typeof root !== "undefined" && root && root.scT)
                    ? root.scT("Offline cache unavailable")
                    : "Offline cache unavailable"
            }
        }
        x.send()
    }

    function scOfflineRemoveTrack(serviceId, trackId, trackPath) {
        const key = serviceId + ":" + trackId
        if (scOfflineConfirmRemoveKey !== key) {
            scOfflineConfirmRemoveKey = key
            scOfflineConfirmClearAll = false
            scOfflineConfirmTimer.restart()
            return
        }
        scOfflineConfirmRemoveKey = ""
        const x = new XMLHttpRequest()
        x.open("POST", "http://127.0.0.1:8080/v1/enginex/offline/remove")
        x.setRequestHeader("Content-Type", "application/json")
        x.onreadystatechange = function() {
            if (x.readyState === 4 && scOfflineActive) scOfflineRefresh()
        }
        x.send(JSON.stringify({ service: serviceId, id: trackId, path: trackPath }))
    }

    function scOfflineClearService(serviceId) {
        if (!serviceId) return
        if (!scOfflineConfirmClearAll) {
            scOfflineConfirmClearAll = true
            scOfflineConfirmRemoveKey = ""
            scOfflineConfirmTimer.restart()
            return
        }
        scOfflineConfirmClearAll = false
        const x = new XMLHttpRequest()
        x.open("POST", "http://127.0.0.1:8080/v1/enginex/offline/remove")
        x.setRequestHeader("Content-Type", "application/json")
        x.onreadystatechange = function() {
            if (x.readyState === 4 && scOfflineActive) {
                scOfflineSelectedPlaylist = ""
                scOfflineSelectedPlaylistName = ""
                scOfflineRefresh()
            }
        }
        x.send(JSON.stringify({ service: serviceId, all: true }))
    }

    onScOfflineInCategoryChanged: {
        if (!scOfflineInCategory) {
            scOfflineStockTidal = false
            scOfflineAbortAll()
            scOfflineConfirmRemoveKey = ""
            scOfflineConfirmClearAll = false
        }
    }

    onScOfflineActiveChanged: {
        if (scOfflineActive) {
            scOfflineRefresh()
        } else {
            scOfflineAbortAll()
        }
    }

    Component.onCompleted: {
        if (scOfflineActive) scOfflineRefresh()
    }

    Timer {
        id: scOfflineToastTimer
        interval: 2200
        repeat: false
        onTriggered: browseView.scOfflineToast = ""
    }

    Timer {
        id: scOfflineConfirmTimer
        interval: 4000
        repeat: false
        onTriggered: {
            browseView.scOfflineConfirmRemoveKey = ""
            browseView.scOfflineConfirmClearAll = false
        }
    }

    // Floating return button when browsing stock Engine TIDAL Offline Library.
    Rectangle {
        id: scOfflineReturnButton
        objectName: "EngineX_OfflineReturnButton"
        visible: browseView.scOfflineInCategory && browseView.scOfflineStockTidal &&
            !(typeof root !== "undefined" && root && root.scOff && root.scOff("gateway"))
        enabled: visible
        z: 25
        anchors {
            top: parent.top
            right: parent.right
            topMargin: 10
            rightMargin: 14
        }
        height: 40
        width: scOfflineReturnLabel.implicitWidth + 28
        radius: 10
        color: scOfflineReturnArea.pressed ? Style.focus02Color : Style.surface02Color
        border.color: Style.focus02Color
        border.width: 1

        Text {
            id: scOfflineReturnLabel
            anchors.centerIn: parent
            text: (typeof root !== "undefined" && root && root.scT)
                ? root.scT("Back to EngineX Offline")
                : "Back to EngineX Offline"
            color: Style.font02Color
            font: Style.fontH3
        }

        MouseArea {
            id: scOfflineReturnArea
            anchors.fill: parent
            onClicked: browseView.scOfflineStockTidal = false
        }
    }

    // EngineX Multi-Service Offline Library Browser overlay.
    Rectangle {
        id: scOfflineOverlay
        objectName: "EngineX_OfflineLibraryOverlay"
        anchors.fill: parent
        z: 20
        color: Style.surface01Color
        visible: browseView.scOfflineActive
        enabled: visible

        MouseArea {
            anchors.fill: parent
        }

        Row {
            anchors.fill: parent
            spacing: 2

            // Left column: EngineX Streaming Services & Offline Playlists.
            Rectangle {
                id: scOfflineLeftPane
                objectName: "EngineX_OfflineServicesPane"
                width: Math.max(240, Math.min(340, Math.round(parent.width * 0.30)))
                height: parent.height
                color: Style.surface02Color

                Column {
                    anchors.fill: parent

                    // Left header bar
                    Rectangle {
                        width: parent.width
                        height: 56
                        color: Style.surface01Color

                        Row {
                            anchors {
                                fill: parent
                                leftMargin: 14
                                rightMargin: 10
                            }
                            spacing: 8

                            Column {
                                width: parent.width - scOfflineRefreshBtn.width - 8
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    width: parent.width
                                    text: (typeof root !== "undefined" && root && root.scT)
                                        ? root.scT("Offline Library")
                                        : "Offline Library"
                                    color: Style.font02Color
                                    font: Style.fontH2
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    text: browseView.scOfflineTotalTracks + " · " + browseView.scOfflineFormatBytes(browseView.scOfflineTotalBytes)
                                    color: Style.font01Color
                                    font: Style.fontH4
                                    elide: Text.ElideRight
                                }
                            }

                            Rectangle {
                                id: scOfflineRefreshBtn
                                objectName: "EngineX_OfflineRefreshButton"
                                anchors.verticalCenter: parent.verticalCenter
                                width: scOfflineRefreshTxt.implicitWidth + 20
                                height: 34
                                radius: 8
                                color: scOfflineRefreshArea.pressed ? Style.focus02Color : Style.surface03Color

                                Text {
                                    id: scOfflineRefreshTxt
                                    anchors.centerIn: parent
                                    text: (typeof root !== "undefined" && root && root.scT)
                                        ? root.scT("Refresh")
                                        : "Refresh"
                                    color: Style.font02Color
                                    font: Style.fontH4
                                }

                                MouseArea {
                                    id: scOfflineRefreshArea
                                    anchors.fill: parent
                                    onClicked: browseView.scOfflineRefresh()
                                }
                            }
                        }
                    }

                    // Service & playlist list
                    ListView {
                        id: scOfflineServiceList
                        objectName: "EngineX_OfflineServiceList"
                        width: parent.width
                        height: parent.height - 56 - (scOfflineStockTidalRow.visible ? scOfflineStockTidalRow.height + 2 : 0)
                        clip: true
                        spacing: 2
                        model: browseView.scOfflineServices

                        delegate: Column {
                            id: scSvcCol
                            width: scOfflineServiceList.width
                            spacing: 2
                            readonly property var svcItem: modelData
                            readonly property bool isSel: browseView.scOfflineSelectedService === svcItem.id
                            readonly property var svcPlaylists: svcItem.playlists || []

                            Rectangle {
                                width: parent.width
                                height: 56
                                color: isSel && browseView.scOfflineSelectedPlaylist === ""
                                    ? Style.focus02Color
                                    : (svcArea.pressed ? Style.focus01Color : Style.surface01Color)

                                Row {
                                    anchors {
                                        fill: parent
                                        leftMargin: 12
                                        rightMargin: 12
                                    }
                                    spacing: 10

                                    Image {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 30
                                        height: 30
                                        smooth: true
                                        fillMode: Image.PreserveAspectFit
                                        source: (typeof root !== "undefined" && root && root.scIcon) ? root.scIcon(modelData.id) : ""
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 30 - scCountBadge.width - 20
                                        text: browseView.scOfflineServiceDisplayName(modelData)
                                        color: Style.font02Color
                                        font: Style.fontH2
                                        elide: Text.ElideRight
                                    }

                                    Rectangle {
                                        id: scCountBadge
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: Math.max(30, scCountTxt.implicitWidth + 14)
                                        height: 24
                                        radius: 12
                                        color: isSel ? Style.surface01Color : Style.surface03Color

                                        Text {
                                            id: scCountTxt
                                            anchors.centerIn: parent
                                            text: String(modelData.trackCount || 0)
                                            color: (modelData.trackCount || 0) > 0 ? Style.font02Color : Style.font01Color
                                            font: Style.fontH4
                                        }
                                    }
                                }

                                MouseArea {
                                    id: svcArea
                                    anchors.fill: parent
                                    onClicked: {
                                        browseView.scOfflineSelectedService = modelData.id
                                        browseView.scOfflineSelectedPlaylist = ""
                                        browseView.scOfflineSelectedPlaylistName = ""
                                        browseView.scOfflineConfirmRemoveKey = ""
                                        browseView.scOfflineConfirmClearAll = false
                                        browseView.scOfflineFetchTracks(modelData.id, "")
                                    }
                                }
                            }

                            // Offline playlist sub-items when selected service has offline playlists.
                            Column {
                                width: parent.width
                                visible: isSel && svcPlaylists.length > 0
                                spacing: 1

                                Rectangle {
                                    width: parent.width
                                    height: 40
                                    color: browseView.scOfflineSelectedPlaylist === "" ? Style.focus01Color : Style.surface02Color

                                    Text {
                                        anchors {
                                            verticalCenter: parent.verticalCenter
                                            left: parent.left
                                            right: parent.right
                                            leftMargin: 36
                                            rightMargin: 12
                                        }
                                        text: (typeof root !== "undefined" && root && root.scT)
                                            ? root.scT("All Cached Tracks")
                                            : "All Cached Tracks"
                                        color: Style.font02Color
                                        font: Style.fontH4
                                        elide: Text.ElideRight
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            browseView.scOfflineSelectedPlaylist = ""
                                            browseView.scOfflineSelectedPlaylistName = ""
                                            browseView.scOfflineFetchTracks(modelData.id, "")
                                        }
                                    }
                                }

                                Repeater {
                                    model: svcPlaylists

                                    Rectangle {
                                        width: scOfflineServiceList.width
                                        height: 40
                                        color: browseView.scOfflineSelectedPlaylist === modelData.id ? Style.focus01Color : Style.surface02Color

                                        Row {
                                            anchors {
                                                fill: parent
                                                leftMargin: 36
                                                rightMargin: 12
                                            }
                                            spacing: 6

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: parent.width - scPlCountTxt.implicitWidth - 8
                                                text: modelData.name || modelData.id
                                                color: Style.font02Color
                                                font: Style.fontH4
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                id: scPlCountTxt
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: modelData.downloading
                                                    ? ((typeof root !== "undefined" && root && root.scT) ? root.scT("Downloading…") : "Downloading…")
                                                    : ((modelData.cachedCount || 0) + "/" + (modelData.trackCount || 0))
                                                color: Style.font01Color
                                                font: Style.fontH5
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                browseView.scOfflineSelectedService = scSvcCol.svcItem.id
                                                browseView.scOfflineSelectedPlaylist = modelData.id
                                                browseView.scOfflineSelectedPlaylistName = modelData.name || modelData.id
                                                browseView.scOfflineFetchTracks(scSvcCol.svcItem.id, modelData.id)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Stock Engine TIDAL Offline Library switcher when real TIDAL is signed in.
                    Rectangle {
                        id: scOfflineStockTidalRow
                        objectName: "EngineX_OfflineStockTidalButton"
                        width: parent.width
                        height: 54
                        visible: typeof root !== "undefined" && root && !!root.scTidalLoggedIn
                        color: scOfflineTidalArea.pressed ? Style.focus02Color : Style.surface01Color

                        Row {
                            anchors {
                                fill: parent
                                leftMargin: 12
                                rightMargin: 12
                            }
                            spacing: 10

                            Image {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 28
                                height: 28
                                smooth: true
                                fillMode: Image.PreserveAspectFit
                                source: (typeof root !== "undefined" && root && root.scIcon) ? root.scIcon("tidal") : ""
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 42
                                text: (typeof root !== "undefined" && root && root.scT)
                                    ? root.scT("TIDAL (Engine)")
                                    : "TIDAL (Engine)"
                                color: Style.font02Color
                                font: Style.fontH3
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: scOfflineTidalArea
                            anchors.fill: parent
                            onClicked: browseView.scOfflineStockTidal = true
                        }
                    }
                }
            }

            // Right column: Cached Offline Tracks for selected service / playlist.
            Rectangle {
                id: scOfflineRightPane
                objectName: "EngineX_OfflineTracksPane"
                width: parent.width - scOfflineLeftPane.width - 2
                height: parent.height
                color: Style.surface01Color

                Column {
                    anchors.fill: parent

                    // Right header bar
                    Rectangle {
                        width: parent.width
                        height: 56
                        color: Style.surface02Color

                        Row {
                            anchors {
                                fill: parent
                                leftMargin: 14
                                rightMargin: 12
                            }
                            spacing: 10

                            Image {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 28
                                height: 28
                                smooth: true
                                fillMode: Image.PreserveAspectFit
                                visible: browseView.scOfflineSelectedService !== ""
                                source: browseView.scOfflineSelectedService !== "" && typeof root !== "undefined" && root && root.scIcon
                                    ? root.scIcon(browseView.scOfflineSelectedService)
                                    : ""
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 38 - (scOfflineClearBtn.visible ? scOfflineClearBtn.width + 10 : 0) - (scOfflineToastPill.visible ? scOfflineToastPill.width + 10 : 0)

                                Text {
                                    width: parent.width
                                    text: {
                                        const svc = browseView.scOfflineCurrentServiceObj()
                                        const name = browseView.scOfflineServiceDisplayName(svc)
                                        return browseView.scOfflineSelectedPlaylistName
                                            ? (name + " — " + browseView.scOfflineSelectedPlaylistName)
                                            : name
                                    }
                                    color: Style.font02Color
                                    font: Style.fontH2
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: parent.width
                                    text: {
                                        const svc = browseView.scOfflineCurrentServiceObj()
                                        return browseView.scOfflineTracks.length + (svc ? (" · " + browseView.scOfflineFormatBytes(svc.totalBytes)) : "")
                                    }
                                    color: Style.font01Color
                                    font: Style.fontH4
                                    elide: Text.ElideRight
                                }
                            }

                            Rectangle {
                                id: scOfflineToastPill
                                anchors.verticalCenter: parent.verticalCenter
                                visible: browseView.scOfflineToast !== ""
                                height: 32
                                width: scOfflineToastTxt.implicitWidth + 20
                                radius: 8
                                color: Style.focus02Color

                                Text {
                                    id: scOfflineToastTxt
                                    anchors.centerIn: parent
                                    text: browseView.scOfflineToast
                                    color: Style.font02Color
                                    font: Style.fontH4
                                }
                            }

                            Rectangle {
                                id: scOfflineClearBtn
                                objectName: "EngineX_OfflineClearButton"
                                anchors.verticalCenter: parent.verticalCenter
                                visible: browseView.scOfflineTracks.length > 0 && browseView.scOfflineSelectedPlaylist === ""
                                height: 34
                                width: scOfflineClearTxt.implicitWidth + 20
                                radius: 8
                                color: browseView.scOfflineConfirmClearAll
                                    ? "#b91c1c"
                                    : (scOfflineClearArea.pressed ? Style.focus02Color : Style.surface03Color)

                                Text {
                                    id: scOfflineClearTxt
                                    anchors.centerIn: parent
                                    text: browseView.scOfflineConfirmClearAll
                                        ? ((typeof root !== "undefined" && root && root.scT) ? root.scT("Tap again to remove") : "Tap again to remove")
                                        : ((typeof root !== "undefined" && root && root.scT) ? root.scT("Clear Cache") : "Clear Cache")
                                    color: Style.font02Color
                                    font: Style.fontH4
                                }

                                MouseArea {
                                    id: scOfflineClearArea
                                    anchors.fill: parent
                                    onClicked: browseView.scOfflineClearService(browseView.scOfflineSelectedService)
                                }
                            }
                        }
                    }

                    // Track list & empty/loading states
                    Item {
                        width: parent.width
                        height: parent.height - 56

                        ListView {
                            id: scOfflineTrackList
                            objectName: "EngineX_OfflineTrackList"
                            anchors.fill: parent
                            anchors.margins: 8
                            clip: true
                            spacing: 4
                            visible: !browseView.scOfflineLoading && browseView.scOfflineTracks.length > 0
                            model: browseView.scOfflineTracks

                            delegate: Rectangle {
                                id: scTrackRow
                                width: scOfflineTrackList.width
                                height: 64
                                radius: 8
                                color: scTrackRowArea.pressed ? Style.focus01Color : Style.surface02Color

                                readonly property var trackItem: modelData
                                readonly property var deckIds: (typeof root !== "undefined" && root && root.scDeckList) ? root.scDeckList() : [1, 2]
                                readonly property bool compactDecks: deckIds.length > 2 || width < 560
                                readonly property bool removeArmed: browseView.scOfflineConfirmRemoveKey === (trackItem.service + ":" + trackItem.id)

                                // Row tap loads to first available deck.
                                MouseArea {
                                    id: scTrackRowArea
                                    anchors.fill: parent
                                    onClicked: {
                                        const firstDeck = browseView.scOfflineFreeDeck(scTrackRow.deckIds)
                                        browseView.scOfflineLoadToDeck(firstDeck, scTrackRow.trackItem)
                                    }
                                }

                                Row {
                                    anchors {
                                        fill: parent
                                        leftMargin: 10
                                        rightMargin: 8
                                    }
                                    spacing: 10

                                    // Format badge
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 48
                                        height: 26
                                        radius: 6
                                        color: Style.surface03Color

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.format || "AUDIO"
                                            color: Style.font02Color
                                            font: Style.fontH5
                                        }
                                    }

                                    // Title + metadata line
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: Math.max(120, parent.width - 48 - scActionRow.width - 20)
                                        spacing: 2

                                        Text {
                                            width: parent.width
                                            text: modelData.title || modelData.id
                                            color: Style.font02Color
                                            font: Style.fontH2
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            width: parent.width
                                            text: {
                                                const parts = []
                                                if (modelData.artist) parts.push(modelData.artist)
                                                if (modelData.bpm > 0) parts.push(Math.round(modelData.bpm * 10) / 10 + " BPM")
                                                if (modelData.key) parts.push(modelData.key)
                                                const dur = browseView.scOfflineFormatDuration(modelData.duration)
                                                if (dur) parts.push(dur)
                                                return parts.join(" · ")
                                            }
                                            color: Style.font01Color
                                            font: Style.fontH4
                                            elide: Text.ElideRight
                                        }
                                    }

                                    // Dynamic deck load buttons + remove button
                                    Row {
                                        id: scActionRow
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 6

                                        Repeater {
                                            model: deckIds

                                            Rectangle {
                                                height: 38
                                                width: compactDecks ? 42 : 74
                                                radius: 8
                                                color: scDeckBtnArea.pressed ? Style.focus02Color : Style.focus01Color

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: browseView.scOfflineDeckLabel(modelData, compactDecks)
                                                    color: Style.font02Color
                                                    font: Style.fontH4
                                                }

                                                MouseArea {
                                                    id: scDeckBtnArea
                                                    anchors.fill: parent
                                                    onClicked: browseView.scOfflineLoadToDeck(modelData, scTrackRow.trackItem)
                                                }
                                            }
                                        }

                                        Rectangle {
                                            height: 38
                                            width: removeArmed ? Math.max(72, scRemoveTxt.implicitWidth + 16) : 38
                                            radius: 8
                                            color: removeArmed
                                                ? "#b91c1c"
                                                : (scRemoveBtnArea.pressed ? Style.focus02Color : Style.surface03Color)

                                            Text {
                                                id: scRemoveTxt
                                                anchors.centerIn: parent
                                                text: removeArmed
                                                    ? ((typeof root !== "undefined" && root && root.scT) ? root.scT("Confirm") : "Confirm")
                                                    : "×"
                                                color: Style.font02Color
                                                font: removeArmed ? Style.fontH4 : Style.fontH2
                                            }

                                            MouseArea {
                                                id: scRemoveBtnArea
                                                anchors.fill: parent
                                                onClicked: browseView.scOfflineRemoveTrack(scTrackRow.trackItem.service, scTrackRow.trackItem.id, scTrackRow.trackItem.path)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Loading / Error / Empty state message
                        Text {
                            objectName: "EngineX_OfflineEmptyHint"
                            anchors {
                                centerIn: parent
                                leftMargin: 32
                                rightMargin: 32
                            }
                            width: Math.min(parent.width - 64, 520)
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            visible: browseView.scOfflineLoading || browseView.scOfflineTracks.length === 0
                            color: Style.font01Color
                            font: Style.fontH2
                            text: {
                                if (browseView.scOfflineLoading) {
                                    return (typeof root !== "undefined" && root && root.scT) ? root.scT("Loading…") : "Loading…"
                                }
                                if (browseView.scOfflineError !== "") {
                                    return browseView.scOfflineError
                                }
                                return (typeof root !== "undefined" && root && root.scT)
                                    ? root.scT("No cached tracks yet — play or download tracks from this service to listen offline")
                                    : "No cached tracks yet — play or download tracks from this service to listen offline"
                            }
                        }
                    }
                }
            }
        }
    }
}
