import QtQuick 2.12
import airQuick 1.0
import StateMap 1.0
import Planck 1.0
import EngineOS.UI.Style 1.0
import UIKit.Elements 1.0
import UIKit.Icons 1.0
import "../../../../Items"
import "../../../StatusBar/Buttons"

Row {
    id: sortRow
    objectName: "Browser_TrackList_SortMenu"

    enabled: !responsiveBrowseView.trackListEmpty
    visible: Planck.getProperty("/Client/Librarian/CollectionCategories").translator.string ===
            CollectionCategoryPlanck ||
        Planck.getProperty("/Client/Librarian/CollectionCategories").translator.string ===
            CollectionCategoryOfflineLibrary ||
        isStreamingProviderWithSort ||
        Planck.librarianController.streamingInterfaceController.hasSortMenu
    property AbstractCollectionController collectionController: Planck.librarianController.currentCollectionController
    property string sortRole: collectionController ? collectionController.getLastSortingRole() : "song"
    property int sortOrder: collectionController ? collectionController.getLastSortOrder() : Qt.AscendingOrder
    property alias sortMenuButtonIsVisible: sortMenuButton.visible
    readonly property var titleRoleMap: ({
        song: "Title",
        bpm: "BPM",
        artist: "Artist",
        key: "Key",
        rating: "Rating",
        length: "Length",
        year: "Year",
        dateImported: "Date Added",
        genre: "Genre",
        comment: "Comment",
        playOrder: "Play Order",
        stems: "Stems",
    })

    readonly property bool isHistoryList: collectionController.isCurrentCollectionHistorylist
    readonly property bool isFolder: collectionController.isCurrentCollectionFileSystem
    readonly property bool isStemsList: collectionController.isCurrentCollectionStemslist

    onIsHistoryListChanged: {
        sortRole = collectionController.getLastSortingRole()
        sortOrder = collectionController.getLastSortOrder()
    }

    onIsFolderChanged: {
        sortRole = collectionController.getLastSortingRole()
        sortOrder = collectionController.getLastSortOrder()
    }

    onIsStemsListChanged: {
        sortRole = collectionController.getLastSortingRole()
        sortOrder = collectionController.getLastSortOrder()
    }

    onEnabledChanged: {
        if (isHistoryList || isFolder) {
            sortOrder = collectionController.getLastSortOrder()
        }
    }

    readonly property bool searchActive: (responsiveBrowseView.trackListObject
            ? responsiveBrowseView.trackListObject.hasSearch
            : false) && !base.playerViewVisible

    readonly property bool isStreamingProviderWithSort: Boolean(collectionController && collectionController.isCurrentCollectionStreaming)

    readonly property bool showButton: collectionController.isCurrentCollectionCraylist ||
        collectionController.isCurrentCollectionSmartlist ||
        collectionController.isShowingSearchResult ||
        collectionController.isCurrentCollectionPreparelist ||
        isStreamingProviderWithSort

    readonly property bool showPlayOrderRole: ((collectionController.isCurrentCollectionCraylist ||
            collectionController.isCurrentCollectionPreparelist) &&
            !collectionController.isCurrentCollectionWholeDevice &&
            !collectionController.isCurrentCollectionWholeDatabase) ||
        collectionController.isCurrentCollectionStreamingPlaylist

    readonly property bool showStemsRole: Config.device.hasStemsProEmbeddedRendering &&
        collectionController.isCurrentCollectionStemslist

    property alias dividerColor: divider.color
    property alias dividerHeight: divider.height
    property alias dividerWidth: divider.width
    property real secondaryDividerHeight: 0

    property var menuRoles: {
        if (showButton) {
            const scCtrl = Planck.librarianController && Planck.librarianController.streamingInterfaceController
            const scProv = String((scCtrl && scCtrl.selectedProviderDisplayName) || "")
            if (isStreamingProviderWithSort && (scProv === "Engine Remote Library" || scProv === "EngineRemoteLibrary")) return showPlayOrderRole ? ["song", "bpm", "artist", "key", "rating", "length", "dateImported", "playOrder"] : ["song", "bpm", "artist", "key", "rating", "length", "dateImported"]
            if (isStreamingProviderWithSort) return showPlayOrderRole ? ["song", "bpm", "artist", "key", "rating", "length", "playOrder"] : ["song", "bpm", "artist", "key", "rating", "length"]
            var result = [
                "song",
                "bpm",
                "artist",
                "key",
                "rating",
                "length",
                "year",
                "dateImported",
                "genre",
                "comment",
            ]

            if (showPlayOrderRole) {
                result.push("playOrder")
            }
            if (showStemsRole) {
                result.push("stems")
            }
            return result
        }

        return []
    }

    property real clickableRightPadding: 28
    property real menuRowHeight: 92
    property real menuRowWidth: 785
    property real menuSpacing: 4
    property real menuY: 72

    property Item dialog

    AIRFont {
        id: buttonFont
        pointSizeF: 16
        family: root.robotoMediumFontLoader.name
        capitalization: Font.AllUppercase
    }

    Connections {
        target: collectionController.collectionModel
        function onColumnSortingChangedFor(role, sortOrder, sortIndex) {
            if (menuRoles.indexOf(role) !== -1) {
                sortRow.sortRole = role
                sortRow.sortOrder = sortOrder
            }
        }
    }

    onCollectionControllerChanged: {
        if (!collectionController.isCurrentCollectionStreaming || sortRow.isStreamingProviderWithSort) {
            sortRow.sortRole = collectionController.getLastSortingRole()
            sortRow.sortOrder = collectionController.getLastSortOrder()
        }
    }

    PrimaryButton {
        id: sortMenuButton
        objectName: "Browser_TrackList_SortMenuButton"

        DividerBar {
            id: divider
        }

        iconItem: Sort {}
        iconSize: 48
        implicitHeight: statusBar.height
        implicitWidth: statusBar.height

        backgroundColor: "transparent"
        foregroundColor: pressed ? Style.active01Color : Style.icon02Color

        visible: sortRow.enabled && sortRow.showButton
        onClicked: showMenu(titleRoleMap[sortRole])
    }

    PrimaryButton {
        id: sortOrderButton
        objectName: "Browser_TrackList_SortMenuSortOrderButton"

        DividerBar {
            id: sortMenuDivider
            color: searchActive ? divider.color : Style.base01Color
            height: secondaryDividerHeight !== 0
                ? secondaryDividerHeight
                : sortRow.enabled && sortRow.showButton && !searchActive
                  ? divider.height / 2
                  : divider.height
            width: searchActive ? divider.width : 2
        }

        iconItem: ColoredImage {
            id: sortIcon
            objectName: "SortIcon"

            source: Qt.resolvedUrl("../img/sortArrow.png")
            width: 32
            height: 32

            rotation: sortOrder === Qt.AscendingOrder ? 180 : 0
            property alias sortAnimationRunning: rotationAnimation.running
            Behavior on rotation {
                RotationAnimation {
                    id: rotationAnimation
                    duration: Style.animationDuration
                    direction: RotationAnimation.Clockwise
                    easing.type: Easing.OutQuad
                }
            }
        }
        implicitHeight: statusBar.height
        implicitWidth: statusBar.height
        backgroundColor: "transparent"
        foregroundColor: enabled ? (pressed ? Style.active01Color : Style.icon02Color) : Style.disabled01Color

        onClicked: toggleDirection()
    }

    property bool scSortReady: false
    Component.onCompleted: scSortReady = true
    onSortRoleChanged: {
        if (dialog) {
            dialog.sortRole = sortRole
        }
        responsiveBrowseView.sortRole = sortRole
        scPostSortSettings()
    }
    onSortOrderChanged: {
        scPostSortSettings()
    }
    function scPostSortSettings() {
        if (!scSortReady || !isStreamingProviderWithSort) return
        try {
            var scReq = new XMLHttpRequest()
            scReq.open("POST", "http://127.0.0.1:8080/v1/enginex/ui", true)
            scReq.setRequestHeader("Content-Type", "application/json")
            scReq.send(JSON.stringify({
                "streamSortRole": sortRole === "playOrder" ? "default" : sortRole,
                "streamSortOrder": sortOrder === Qt.DescendingOrder ? "desc" : "asc"
            }))
        } catch (e) {}
    }

    function showMenu() {
        if (dialog) {
            return
        }

        dialog = root.openDialog(Qt.resolvedUrl("./SortMenuDialog.qml"))
        dialog.rowHeight = menuRowHeight
        dialog.rowWidth = menuRowWidth
        dialog.menuSpacing = menuSpacing
        dialog.bodyYOffset = menuY
        dialog.sortOrder = sortOrder
        dialog.titleRoleMap = titleRoleMap
        dialog.sortRole = sortRole
        dialog.roles = menuRoles
        dialog.onScreen = true
        dialog.collectionController = sortRow.collectionController
        dialog.sortRow = sortRow
    }

    function toggleDirection() {
        if (sortOrder === Qt.DescendingOrder) {
            sortOrder = Qt.AscendingOrder
        } else {
            sortOrder = Qt.DescendingOrder
        }

        collectionController.sortColumn(sortRow.sortRole, sortRow.sortOrder, false)
    }
}
