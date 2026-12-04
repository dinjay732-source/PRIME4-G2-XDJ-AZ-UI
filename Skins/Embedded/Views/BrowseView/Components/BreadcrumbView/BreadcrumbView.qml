import QtQuick 2.0
import Planck 1.0
import QtQuick.Controls 2.12
import QtQml.Models 2.3
import QtQml 2.15
import airQuick 1.0
import StateMap 1.0
import EngineOS.UI.Style 1.0
import "../"
import "../../../../Items"
import "../../../../Items/MessageBoxes"
import "./Handlers"

FocusScope {
    id: breadcrumbView

    width: 403
    height: 200
    clip: true

    property QAbstractItemModel model
    property var rootModelIndex

    property string title
    property string path
    property alias headerIconUrl: breadcrumbViewHeader.iconUrl
    property alias headerIconAdjustsForDayMode: breadcrumbViewHeader.iconAdjustsForDayMode
    property alias headerBackButtonVisible: breadcrumbViewHeader.backButtonVisible

    readonly property RememberLocation rememberLocation: Planck.librarianController.rememberLocation
    property string rememberLocationViewId: ""

    property int defaultIndex: -1
    property int defaultSubIndex: -1

    property int lowestVisibleRowIndex: -1

    property var itemDragKeys: []

    property bool editMode: false
    property bool isEditingSource: false

    property bool isStreamingContent: false

    property var itemDropKeys: [] // Can also be a function itemDropKeys(model) { return [keys] }

    property alias missingContentHint: contentContainer.missingContentText
    property real verticalMissingContentHintOffset: -46

    property int trackListCount: 0

    signal swipedLeft(var index)
    signal swipedRight(var index)
    signal itemClicked(var item)
    signal headerPressed()
    signal itemPressed()
    signal keyPressedForSelection()
    signal navigateToLowerLevel()
    signal navigateToUpperLevel()
    signal stackviewContentDestroyed()
    signal rowIndexUpdated(var rowIndex)

    signal showAddedHint(var index, bool toStems)

    property bool currentFocusOnHeaderSection: false

    readonly property QObjProperty pBrowseBehavior: Planck.getProperty(
        "/Client/Preferences/Profile/Application/CollectionBrowseBehavior"
    )
    readonly property string browseBehavior: pBrowseBehavior.translator ? pBrowseBehavior.translator.string : ""

    readonly property QObjProperty pIsLoadProfileOpen: Planck.getProperty("/Client/Preferences/Profile/ShowLoadDialog")
    readonly property bool isLoadProfileOpen: pIsLoadProfileOpen.translator
        ? pIsLoadProfileOpen.translator.state
        : false

    property bool fetchingContent: false

    property var currentModel: contentContainer.stackView.currentItem && contentContainer.stackView.currentItem.model
        ? contentContainer.stackView.currentItem.model
        : null
    property var currentSourceModel: currentModel && currentModel.sourceModel ? currentModel.sourceModel : null

    property bool streamingBreadcrumbViewUpdating: false
    property bool streamingBreadcrumbViewRetrying: false
    property var currentFetchStatus: UIState.Ready

    property alias updatingHintText: contentContainer.updatingHint

    property bool showScrollBar: true

    property alias controllerCurrentIndex: controllerIndexHandler.controllerCurrentIndex

    property alias forceUpdateControllerIndex: controllerIndexHandler.forceUpdateControllerIndex

    property bool allowMoveFocusToTrackListIfEmpty: false

    function updateCurrentIndex(index) {
        if (contentContainer.stackView.currentItem) {
            contentContainer.stackView.currentItem.currentRowIndex = index
        }
    }

    property bool playlistBankRecallInProgress: Planck.librarianController.playlistBankController
        .playlistBankRecallInProgress

    function checkFetchingStatus() {
        streamingBreadcrumbViewUpdating = false
        streamingBreadcrumbViewRetrying = false
        if (currentSourceModel && currentSourceModel.getRoles) {
            let data = currentSourceModel.getRoles(currentModel.sourceParentIndex)
            currentFetchStatus = data.fetchStatus
            if (data.fetchStatus == UIState.Loading) {
                streamingBreadcrumbViewUpdating = true
            } else if (data.fetchStatus == UIState.Retry) {
                streamingBreadcrumbViewRetrying = true
            }
        }
    }

    function checkAndSetHeaderBankTag() {
        if (!currentSourceModel || !currentModel) {
            breadcrumbViewHeader.bankTag = 0
            return
        }

        const index = currentModel.sourceParentIndex

        if (!index) {
            breadcrumbViewHeader.bankTag = 0
            return
        }

        var tag = undefined
        if (currentSourceModel.getRole) {
            const role = currentSourceModel.getRole("bankTag")
            tag = currentSourceModel.data(index, role === -1 ? ListsModel.BankTagRole : role)
        } else {
            tag = currentSourceModel.data(index, ListsModel.BankTagRole)
        }

        if (!tag) {
            breadcrumbViewHeader.bankTag = 0
            return
        }

        breadcrumbViewHeader.bankTag = tag
    }

    Connections {
        target: currentSourceModel
        function onDataChanged() {
            checkFetchingStatus()
            checkAndSetHeaderBankTag()
        }
    }

    Connections {
        target: Planck.librarianController.playlistBankController
        function onBankChanged() {
            checkAndSetHeaderBankTag()
        }
    }

    onCurrentSourceModelChanged: {
        checkFetchingStatus()
        checkAndSetHeaderBankTag()
    }

    property bool queuedRecallPlaylistRequest: false
    onVisibleChanged: {
        if (visible && queuedRecallPlaylistRequest && !playlistBankRecallInProgress) {
            recallPlaylist(false)
        }
        queuedRecallPlaylistRequest = false
    }

    readonly property bool streamingSearching: Planck.librarianController.streamingInterfaceController.isSearching &&
        Planck.getProperty("/Client/Librarian/Collections").translator.string === CollectionNameStreamingSearch
    readonly property bool streamingUpdating: isStreamingContent &&
        (streamingBreadcrumbViewUpdating || streamingSearching)
    readonly property bool streamingRetrying: isStreamingContent && streamingBreadcrumbViewRetrying

    property bool showTrackCounts: false
    property bool showSublistCounts: false
    property bool extendRootLevelClickArea: false
    property alias currentModelIndex: currentModelIndexHandler.currentModelIndex
    property bool disableSwipeAtRootLevel: false
    property bool shouldEnterCurrentItem: false

    property bool poppable: true
    property bool popEmptyFolders: true

    property QObjProperty pFocusArea: Planck.getProperty("/Qml/ControlFocus/FocusArea")
    property string currentFocusArea: ""
    Connections {
        target: pFocusArea && pFocusArea.translator
        function onStringChanged() {
            currentFocusArea = target.string
        }
    }

    property string focusArea: FocusAreaCollections
    property bool isCurrentFocusArea: currentFocusArea === focusArea
    onIsCurrentFocusAreaChanged: {
        if (isCurrentFocusArea && visible && !activeFocus) {
            forceActiveFocus()
        }
    }

    readonly property bool containsDrag: breadcrumbViewHeader.containsDrag ||
        (contentContainer.stackView.currentItem && contentContainer.stackView.currentItem.containsDrag)
    readonly property bool isRootLevel: contentContainer.stackView.depth == 1
    readonly property var currentListModel: contentContainer.stackView.currentItem
        ? contentContainer.stackView.currentItem.model
        : null
    readonly property string currentListPath: contentContainer.stackView.currentItem
        ? contentContainer.stackView.currentItem.currentPath
        : ""

    property bool canPop: contentContainer.stackView.depth > 1 && poppable
    property bool canSelectHeader: true

    property string currentTracklistPath
    property bool updateCurrentTracklistPath: !editMode
    Binding {
        target: breadcrumbView
        property: "currentTracklistPath"
        value: currentListPath
        when: updateCurrentTracklistPath
        restoreMode: Binding.RestoreBinding
    }
    property var currentTracklistModelIndex
    Binding {
        target: breadcrumbView
        property: "currentTracklistModelIndex"
        value: currentModelIndex
        when: updateCurrentTracklistPath
        restoreMode: Binding.RestoreBinding
    }

    Connections {
        target: currentListModel
        function onOrphaned() {
            var validList = null
            for (var i = contentContainer.stackView.depth - 1; i >= 0; i--) {
                var upperList = contentContainer.stackView.get(i, StackView.DontLoad)
                if (!upperList.model.isOrphan) {
                    validList = upperList
                    break
                }
            }
            contentContainer.stackView.pop(validList)
        }
        ignoreUnknownSignals: true
    }

    property AIRFont swipeFont: AIRFont {
        pointSizeF: 19
        family: root.robotoRegularFontLoader.name
    }

    property AIRFont actionFont: AIRFont {
        pointSizeF: 23
        family: root.robotoRegularFontLoader.name
    }

    property real listItemHeight: Planck.getProperty("/GUI/SongListLayoutStyle").translator.string === "Standard"
        ? 54
        : 67

    Connections {
        target: model
        ignoreUnknownSignals: true
        function onSelectionRequested(modelIndex) {
            contentContainer.stackView.deepSelect(modelIndex)
        }
        function onSelectionAndPushRequested(modelIndex, selectedPathExists) {
            var push = selectedPathExists ? currentFocusOnHeaderSection : true
            const shouldAnimate = false
            contentContainer.stackView.deepSelectRememberedLocation(modelIndex, push, shouldAnimate)
        }
    }

    property bool isRememberLocationViewReloaded: false
    function recallPlaylist(force) {
        if (!rememberLocationViewId) return
        if (!visible && !force) return
        if (!isRememberLocationViewReloaded) return

        const currentDevicePath = Planck.librarianController.devicesController.getCurrentDevicePath()
        const databaseUuid = Planck.librarianController.devicesController.getDatabaseUuid(currentDevicePath)
        if (!rememberLocation.databaseUuidExpired(databaseUuid)) {
            const deepSelectModelIndex = rememberLocation.getModelIndexForStoredPlaylistPath(
                databaseUuid,
                rememberLocationViewId,
                breadcrumbView.model,
                breadcrumbView.rootModelIndex
            )

            if (!!deepSelectModelIndex) {
                const push = false
                const shouldAnimate = false
                contentContainer.stackView.deepSelectRememberedLocation(
                    deepSelectModelIndex,
                    push,
                    shouldAnimate,
                    force
                )
                isRememberLocationViewReloaded = false
                if (force && !isLoadProfileOpen) {
                    PlanckGUI.trackListForceActiveFocus()
                }
            }
        }
        rememberLocation.updateDatabaseUuidWithExpiryStamp(databaseUuid)
    }

    Connections {
        target: Planck.librarianController.collectionController
        function onTrackCollectionComplete() {
            if (breadcrumbView.playlistBankRecallInProgress) return
            if (breadcrumbView.enabled && !breadcrumbView.visible) {
                breadcrumbView.queuedRecallPlaylistRequest = true
            } else {
                recallPlaylist(false)
            }
        }
    }

    Connections {
        target: Planck.librarianController.playlistBankController
        function onPlaylistPathChanged(path, uuid, rememberLocationName) {
            if (rememberLocationViewId !== rememberLocationName) return
            rememberLocation.registerDatabaseUuidWithPlaylistPath(path, uuid, rememberLocationName)
        }
        function onForceRecallPlaylist(rememberLocationName) {
            if (rememberLocationViewId !== rememberLocationName) return
            if (contentContainer.stackView.depth > 1) {
                invalidate()
            }
            isRememberLocationViewReloaded = true
            recallPlaylist(true)
        }
        function onForcePlaylistTreeOpen() {
            pFocusArea.translator.string = focusArea
        }
    }

    property Component footer

    signal contentUpdateOnEnabled()
    signal dropped(var info)

    onDropped: dragPlaceholder.accepted = true
    property bool updateContentWhenEnabled: false
    property bool initializeWhenVisible: false
    property bool initialized: false
    StackViewHandler {
        id: stackViewHandler
        breadcrumbView: breadcrumbView
        stackView: contentContainer.stackView
    }
    property int childRowCountRole: -1
    property int forceHasRowsRole: -1
    property bool hasChildModel: true

    property Component modelComponent: Component {
        HierarchyFilterModel {
            readonly property bool hasChildren: hasRows
            readonly property bool isFetching: false

            childRowCountRole: breadcrumbView.childRowCountRole
            forceHasRowsRole: breadcrumbView.forceHasRowsRole
        }
    }

    function createModelComponent(p, m, ri) {
        return ri !== undefined
            ? modelComponent.createObject(p, { sourceModel: m, sourceParentIndex: ri })
            : modelComponent.createObject(p, { sourceModel: m })
    }

    function createChildModelComponent(p, m, i) {
        return modelComponent.createObject(p, { sourceModel: m.sourceModel, sourceParentIndex: m.sourceIndex(i, 0) })
    }

    function createChildModelComponentWithSubModel(p, m, i) {
        return modelComponent.createObject(p, { sourceModel: m, sourceParentIndexVariant: i })
    }

    function selectIndexInCurrentItem(index, push) {
        contentContainer.stackView.selectIndexInDelegate(index, push)
    }

    property var currentItemChildModel: {
        if (currentIndex >= 0) {
            contentContainer.stackView.currentItem && contentContainer.stackView.currentItem.scChildModelsRev !== -1
                ? contentContainer.stackView.currentItem.childModels[currentIndex] : null
        } else {
            null
        }
    }

    function findStackItem(func, onlySearchLoadedItems) {
        return contentContainer.stackView.find(func(item), onlySearchLoadedItems)
    }

    function unwindStack(stackItem) {
        if (!canPop) {
            return
        }

        contentContainer.stackView.isPopping = true
        contentContainer.stackView.pop(stackItem)
        contentContainer.stackView.isPopping = false
    }

    signal pop()
    onPop: {
        unwindStack(undefined)
        currentFocusOnHeaderSection = currentIndex == -1
    }

    property var queuedPushRequest: null
    Connections {
        target: contentContainer.stackView
        function onBusyChanged() {
            if (!contentContainer.stackView.busy && queuedPushRequest !== null) {
                // Don't execute if there's already a queued selection with push pending,
                // as that will trigger its own push via selectIndexInDelegate
                if (contentContainer.stackView.queuedSelectionInfo.push) {
                    queuedPushRequest = null
                    return
                }
                const shouldAnimate = !!queuedPushRequest
                queuedPushRequest = null
                push(shouldAnimate)
            }
        }
    }

    function push(shouldAnimate = true) {
        // Queue the push if a transition is already in progress
        if (contentContainer.stackView.busy) {
            // Don't queue if there's already a queued selection with push pending
            if (!contentContainer.stackView.queuedSelectionInfo.push) {
                queuedPushRequest = shouldAnimate
            }
            return
        }

        var list = contentContainer.stackView.currentItem
        if (list) {
            breadcrumbView.navigateToLowerLevel()
        }
        if (!list || !currentItemChildModel) {
            return
        }

        if (list.flicking) {
            list.cancelFlick()
        } else if (currentItemChildModel.hasChildren) {
            console.assert(
                !isStreamingContent || (isStreamingContent && defaultSubIndex == -1),
                "BreadcrumbView: defaultSubIndex other than -1 is not yet supported for Streaming content."
            )
            contentContainer.stackView.push(
                contentContainer.stackView.stackViewDelegate,
                {
                    model: currentItemChildModel,
                    name: contentContainer.stackView.currentItemTitle,
                    path:
                        contentContainer.stackView.currentItemPath + "\x01" + contentContainer.stackView.currentItemId,
                    currentRowIndex: defaultSubIndex,
                    defaultRowIndex: defaultSubIndex,
                },
                shouldAnimate ? StackView.Transition : StackView.Immediate
            )
        }
        currentFocusOnHeaderSection = currentIndex == -1
    }

    CurrentModelIndexHandler {
        id: currentModelIndexHandler
        stackView: contentContainer.stackView
        breadcrumbView: breadcrumbView
    }

    property alias pControllerCurrentIndex: controllerIndexHandler.pControllerCurrentIndex
    property QObjProperty pControllerAction

    readonly property int currentIndex: contentContainer.stackView.currentItem
        ? contentContainer.stackView.currentItem.currentRowIndex
        : -1
    readonly property var currentDepth: contentContainer.stackView.depth

    readonly property int rowCount: contentContainer.stackView.currentItem
        ? contentContainer.stackView.currentItem.rowCount
        : 0

    onActiveFocusChanged: {
        if (activeFocus && visible) {
            if (!isCurrentFocusArea) {
                pFocusArea.translator.string = focusArea
            }

            if (contentContainer.stackView.currentItem) {
                contentContainer.stackView.currentItem.forceActiveFocus()
            }
        }
    }

    readonly property bool controllerNavigationEnabled: !contentContainer.stackView.busy &&
        !contentContainer.stackView.isPopping &&
        breadcrumbView.visible &&
        contentContainer.stackView.currentItem &&
        breadcrumbView.isCurrentFocusArea &&
        !breadcrumbView.containsDrag

    ControllerIndexHandler {
        id: controllerIndexHandler
        enabled: controllerNavigationEnabled
        currentIndex: breadcrumbView.currentIndex
		numberOfEntries: contentContainer.stackView.currentItem && contentContainer.stackView.currentItem.scVisibleRows !== undefined ? contentContainer.stackView.currentItem.scVisibleRows : breadcrumbView.rowCount
        onChangeIndex: index => {
            if (index == -1 && !breadcrumbView.canSelectHeader) {
                updateControllerIndex()
                return
            }
            if (contentContainer.stackView.currentItem) {
                contentContainer.stackView.currentItem.currentRowIndex = index
                breadcrumbView.rowIndexUpdated(index)
            }
        }
        onEnabledChanged: {
            if (enabled) {
                updateIndex()
            }
        }
    }

    Loader {
        active: breadcrumbView.enabled
        sourceComponent: FocusAreaItemActionHandler {
            id: controllerActionHandler
            stackView: contentContainer.stackView
            pControllerAction: breadcrumbView.pControllerAction
            parentItem: breadcrumbView
            canGoUp: breadcrumbView.canPop
            enabled: controllerNavigationEnabled
            currentIndex: breadcrumbView.currentIndex
            trackListCount: breadcrumbView.trackListCount
            allowMoveFocusToTrackListIfEmpty: breadcrumbView.allowMoveFocusToTrackListIfEmpty
            onFolderUp: {
                breadcrumbView.navigateToUpperLevel()
                breadcrumbView.pop()
            }
            onFolderDown: {
                if ((currentItemChildModel && currentItemChildModel.hasChildren) ||
                    (contentContainer.stackView.currentItem && contentContainer.stackView.currentItem.hasChildren)) {
                    breadcrumbView.push()
                } else {
                    tryMoveFocusToTrackList()
                }
            }
        }
    }

    Loader {
        active: breadcrumbView.enabled
        sourceComponent: CollectionFolderUpHandler {
            id: collectionFolderUpHandler
            enabled: breadcrumbView.controllerNavigationEnabled
            currentIndex: breadcrumbView.currentIndex
            canGoUp: breadcrumbView.canPop
            canSelectHeader: breadcrumbView.canSelectHeader
            onFolderUp: {
                breadcrumbView.navigateToUpperLevel()
                breadcrumbView.pop()
            }
            onSelectHeader: breadcrumbView.pControllerCurrentIndex.translator.unnormalized = -1
        }
    }

    BreadcrumbViewHeader {
        id: breadcrumbViewHeader
        stackView: contentContainer.stackView
        breadcrumbView: breadcrumbView
        bankTag: 0
    }

    BreadcrumbViewContentContainer {
        id: contentContainer
        footerLoaderIsVisible: breadcrumbView.footerLoaderIsVisible
        footerLoaderTopAnchorLine: breadcrumbView.footerLoaderTopAnchorLine
        header: breadcrumbViewHeader
        breadcrumbView: breadcrumbView
    }

    AIRTouchDragHandle {
        id: dragPlaceholder
        objectName: "DragHandle"
        z: 10 // Above the list and the header, but under the footer.
        width: dragPlaceholderRect.width
        height: dragPlaceholderRect.height
        anchors.horizontalCenter: parent.horizontalCenter

        hotSpot: Qt.point(0, height / 2)
        dragAxis: Drag.YAxis

        // Bind (instead of setting when drag started) so that the origin list is always the current item.
        // This way we don't care if the origin gets destroyed during drag-pop navigation.
        origin: contentContainer.stackView.currentItem

        property bool accepted: false

        opacity: {
            if (isDragged) {
                if (isTouchInSourceItem || breadcrumbViewHeader.dropTargetContainsDrag) {
                    0.6
                } else {
                    0.3
                }
            } else {
                0
            }
        }
        visible: opacity > 0

        onIsDraggedChanged: {
            if (isDragged) {
                accepted = false
            } else {
                if (contentContainer.stackView.currentItem) {
                    contentContainer.stackView.currentItem.draggedRowIndex = -1
                }

                if (!accepted) {
                    contentContainer.stackView.deepSelect(payload)
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 100
            }
        }

        DropShadow {
            id: shadow
            anchors.fill: dragPlaceholderRect
            radius: 16
            samples: 32
            fast: true
            verticalOffset: 2
            horizontalOffset: 2
            spread: 0.8
            color: Style.opaqueBase01Color
            transparentBorder: true
            source: dragPlaceholderRect
        }

        Rectangle {
            id: dragPlaceholderRect
            objectName: "DragPlaceholderRect"
            width: breadcrumbView.width - 10
            height: listItemHeight
            anchors.verticalCenter: parent.verticalCenter
            radius: 5

            readonly property real scaledWidth: dragPlaceholderRect.width * scaleTransform.xScale
            readonly property real scaledHeight: dragPlaceholderRect.height * scaleTransform.yScale
            color: Style.focus02Color

            opacity: 0

            Text {
                id: dragPlaceholderText
                objectName: "DragPlaceHolderText"
                anchors {
                    left: parent.left
                    right: parent.right
                    margins: 19
                    verticalCenter: parent.verticalCenter
                }

                color: Style.font02Color
                font: contentContainer.stackView.displayFont
            }
        }

        transform: Scale {
            id: scaleTransform
            origin {
                x: dragPlaceholder.width
                y: dragPlaceholder.height / 2
            }
            property real ratio: breadcrumbViewHeader.dropTargetContainsDrag ? 0.5 : 1
            Behavior on ratio {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.InOutCubic
                }
            }
            xScale: ratio
            yScale: ratio
        }
    }

    Rectangle {
        id: footerShadow
        width: parent.width
        height: 8
        anchors.bottom: footerLoader.top
        z: 20 // Above the list and the drag placeholder, but below the actual footer item.

        gradient: Gradient {
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 1
                color: Style.surfaceCast01Color
            }
        }
    }

    property alias footerLoaderIsVisible: footerLoader.isVisible
    property alias footerLoaderTopAnchorLine: footerLoader.top

    Loader {
        id: footerLoader
        anchors {
            left: parent.left
            bottom: parent.bottom
            right: parent.right
            topMargin: 4
        }
        z: 30 // Above the shadow.

        readonly property bool isVisible: item && item.visible
        sourceComponent: footer
    }

    AIRDelayedAction {
        id: delayedUpNavigation
        enabled: contentContainer.stackView.depth > 1 && poppable
        animationItem: breadcrumbViewHeader
        animationProperty: "borderColor"
        lowValue: Style.icon02Color
        highValue: "transparent"
        actionDelay: 1250
        animationDelay: 800
        onAction: breadcrumbView.pop()

        readonly property bool shouldRun: breadcrumbViewHeader.enabled &&
            breadcrumbViewHeader.containsDrag &&
            !breadcrumbViewHeader.dropTargetContainsDrag &&
            !contentContainer.stackView.busy &&
            !contentContainer.stackView.isCurrentItemScrolling

        onShouldRunChanged: {
            if (shouldRun) {
                start()
            } else {
                stop()
            }
        }
    }

    function invalidate() {
        stackViewHandler.invalidate()
    }

    Component.onCompleted: {
        invalidate()
    }
}
