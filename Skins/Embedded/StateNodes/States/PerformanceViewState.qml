import QtQuick 2.0
import Planck 1.0
import StateMap 1.0

State {
    name: "PerformanceViewState"

    property alias target: propertyChange.target

    readonly property PerformanceViewControllerInterface performanceViewControl: PlanckGUI.views
        .performanceViewController
    readonly property bool performanceLibraryVisible: performanceViewControl &&
        performanceViewControl.libraryView &&
        performanceViewControl.libraryView.visible
    readonly property bool isPlayer: (Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0)

    when: !root.dialogOpen &&
        !browseViewVisible &&
        performanceViewControl &&
        performanceViewControl.visible &&
        performanceLibraryVisible &&
        !node.showLibraryView &&
        currentCollectionCategory !== CollectionCategoryStreaming &&
        currentCollectionCategory !== CollectionCategoryRemoteHostScreen

    PropertyChanges {
        id: propertyChange

        index: hasDeviceSelected ? node.currentCollectionIndexPath : ""
        action: hasDeviceSelected
            ? isPlayer
                ? "/Client/Librarian/LoadToDeck%1".arg(root.activeDeck)
                : "/GUI/ShowLoadToDeckMenu"
            : ""
        shiftAction: hasDeviceSelected && !node.isPreparelist ? "/Client/Librarian/AddToPrepareArea" : ""
        back: "/GUI/ShowBrowseView"
        forward: "/GUI/ShowBrowseView"
        up: "/GUI/Scripted/ShowTrackInfo"
        down: "/GUI/Scripted/ToggleTrackPreview"
        right: "/Engine/Master/DecrementWaveformZoom"
        left: "/Engine/Master/IncrementWaveformZoom"
    }
}
