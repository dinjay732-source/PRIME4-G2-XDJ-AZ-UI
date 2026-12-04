import QtQuick 2.0
import StateMap 1.0
import Planck 1.0

import Common
import Embedded
import "States"

EmbeddedControlFocusNode {
    id: node

    readonly property bool hasDeviceSelected: Planck.getProperty("/Client/Librarian/DevicesController/CurrentDevice")
            .translator.string.length > 0
    readonly property bool isPreparelist: Planck.getProperty("/Client/Librarian/Collections").translator.string ===
        CollectionNamePreparelist

    readonly property AbstractCollectionController currentCollectionController: Planck.librarianController
        .currentCollectionController
    readonly property string currentCollectionIndexPath: currentCollectionController
        ? "/Client/Librarian/%1/CurrentIndex".arg(currentCollectionController.who())
        : ""
    readonly property bool isStreamingCollectionCurrent: currentCollectionController ===
        Planck.librarianController.streamingCollectionController

    readonly property TrackInfoViewControllerInterface trackData: PlanckGUI.views.trackInfoViewController
    readonly property bool isTrackInfoShown: Planck.getProperty("/GUI/ShowTrackInfo").translator.state
    readonly property bool isTrackInfoFromDeckShown: trackData.infoFromDeck && isTrackInfoShown

    property alias onBoardingWizardVisible: onBoardingWizardState.active
    property alias trackListEmpty: focusAreaStatePropertyItem.trackListEmpty

    property var trackListObject
    property var browseViewObject
    property var trackListCollectionController
    property bool loadToDeckDirectly: (Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0)

    readonly property LibraryViewModelInterface libraryViewModel: PlanckGUI.views.libraryViewModel
    readonly property bool showLibraryView: libraryViewModel && libraryViewModel.usesNewLibraryUI

    property bool librarySearchVisible: false

    focusAreaStateProperty: FocusAreaStateProperty {
        id: focusAreaStatePropertyItem
        parent: node
        rememberPreviousFocusArea: currentFocusArea.length > 0 && numberOfFocusAreas > 1
        readonly property int numberOfFocusAreas: translator ? translator.numEntries : 0
    }

    states: [
        MessageBoxViewState {
            target: node.redirectedProperties
        },
        OnBoardingWizardState {
            id: onBoardingWizardState
            target: node.redirectedProperties
        },
        SourceScreenState {
            target: node.redirectedProperties
        },
        SelectCloudStorageState {
            target: node.redirectedProperties
        },
        WifiPasswordDialogState {
            target: node.redirectedProperties
        },
        WifiInformationDialogState {
            target: node.redirectedProperties
        },
        WifiSelectState {
            target: node.redirectedProperties
        },
        MatchSettingsState {
            target: node.redirectedProperties
        },
        BluetoothDeviceInfoState {
            target: node.redirectedProperties
        },
        BluetoothSelectState {
            target: node.redirectedProperties
        },
        MixerMenuState {
            target: node.redirectedProperties
        },
        TimeZoneSelectState {
            target: node.redirectedProperties
        },
        ControlCenterState {
            target: node.redirectedProperties
        },
        DeckPickerState {
            target: node.redirectedProperties
        },
        BeatGridEditViewState {
            target: node.redirectedProperties
        },
        OutputEQState {
            target: node.redirectedProperties
        },
        State {
            name: "ShowMainMenu"
            when: Planck.getProperty("/GUI/ShowControlCenter").translator.state

            PropertyChanges {
                target: node.redirectedProperties
                back: "/Qml/CloseCurrentDialog"
                forward: "/Qml/CloseCurrentDialog"
            }
        },
        PadViewDeckModeSelectState {
            target: node.redirectedProperties
        },
        MainFx1SelectState {
            target: node.redirectedProperties
        },
        MainFx1SelectStateDedicatedEncoder {
            target: node.redirectedProperties
        },
        MainFx2SelectState {
            target: node.redirectedProperties
        },
        MainFx2SelectStateDedicatedEncoder {
            target: node.redirectedProperties
        },
        PerformanceViewState {
            target: node.redirectedProperties
        },
        PerformanceViewLibraryViewState {
            target: node.redirectedProperties
        },
        PerformanceViewStreamingState {
            target: node.redirectedProperties
        },
        PerformanceViewNoLibraryState {
            target: node.redirectedProperties
        },
        PerformanceViewRemoteHostScreenState {
            target: node.redirectedProperties
        },
        LibrarySearchState {
            target: node.redirectedProperties
        },
        LibraryViewSidebarState {
            target: node.redirectedProperties
        },
        LibraryViewCollectionsState {
            target: node.redirectedProperties
        },
        LibraryViewTracklistState {
            target: node.redirectedProperties
        },
        CollectionNavigationState {
            target: node.redirectedProperties
        },
        CraylistState {
            target: node.redirectedProperties
        },
        HistoryState {
            target: node.redirectedProperties
        },
        StreamingPlaylistsState {
            target: node.redirectedProperties
        },
        StreamingFilesState {
            target: node.redirectedProperties
        },
        State {
            name: "Preparelist"
            when: (!root.dialogOpen && browseViewVisible && currentFocusArea === FocusAreaPrepare) ||
                (isTrackInfoShown && isPreparelist)

            PropertyChanges {
                target: node.redirectedProperties
                action: isTrackInfoFromDeckShown
                    ? ""
                    : node.loadToDeckDirectly
                      ? "/Client/Librarian/LoadToDeck%1".arg(root.activeDeck)
                      : "/GUI/ShowLoadToDeckMenu"
                index: isTrackInfoFromDeckShown ? "" : "/Client/Librarian/Preparelist/CurrentIndex"
                back: isTrackInfoShown ? "/GUI/CloseDialogs" : "/Qml/ControlFocus/PreviousFocusArea"
                forward: "/Qml/ControlFocus/NextFocusArea"
                up: isTrackInfoShown ? "/GUI/CloseDialogs" : "/GUI/Scripted/ShowTrackInfo"
                down: isTrackInfoShown ? "" : "/GUI/Scripted/ToggleTrackPreview"
                right: isTrackInfoShown ? "" : "/Qml/ControlFocus/NextFocusArea"
                left: isTrackInfoShown ? "" : "/Qml/ControlFocus/PreviousFocusArea"
            }
        },
        FilesState {
            target: node.redirectedProperties
        },
        FiltersState {
            target: node.redirectedProperties
        },
        StreamingFiltersState {
            target: node.redirectedProperties
        },
        SearchState {
            target: node.redirectedProperties
        },
        State {
            name: "StreamingFilesTrackList"
            when: (!root.dialogOpen &&
                    browseViewVisible &&
                    currentFocusArea === FocusAreaTracklist &&
                    currentCollectionCategory === CollectionCategoryPlanck &&
                    currentCollection === CollectionNameStreamingFiles) ||
                (isTrackInfoShown &&
                    currentCollectionCategory === CollectionCategoryPlanck &&
                    currentCollection === CollectionNameStreamingFiles)

            PropertyChanges {
                target: node.redirectedProperties
                index: isTrackInfoFromDeckShown ? "" : "/Client/Librarian/StreamingCollection/CurrentIndex"
                action: isTrackInfoFromDeckShown
                    ? ""
                    : node.loadToDeckDirectly
                      ? "/Client/Librarian/LoadToDeck%1".arg(root.activeDeck)
                      : "/GUI/ShowLoadToDeckMenu"
                back: isTrackInfoShown ? "/GUI/CloseDialogs" : "/Qml/ControlFocus/PreviousFocusArea"
                forward: "/Qml/ControlFocus/NextFocusArea"
                up: isTrackInfoShown ? "/GUI/CloseDialogs" : "/GUI/Scripted/ShowTrackInfo"
                down: isTrackInfoShown ? "" : "/GUI/Scripted/ToggleTrackPreview"
                right: isTrackInfoShown ? "" : "/Qml/ControlFocus/NextFocusArea"
                left: isTrackInfoShown ? "" : "/Qml/ControlFocus/PreviousFocusArea"
            }
        },
        State {
            name: "TrackList"
            when: (!root.dialogOpen &&
                    browseViewVisible &&
                    currentFocusArea === FocusAreaTracklist &&
                    (currentCollectionCategory === CollectionCategoryPlanck ||
                        currentCollectionCategory === CollectionCategoryOfflineLibrary ||
                        (currentCollectionCategory == CollectionCategoryStreaming &&
                            currentCollection == CollectionNameHistory))) ||
                (isTrackInfoShown &&
                    (currentCollectionCategory === CollectionCategoryPlanck ||
                        currentCollectionCategory === CollectionCategoryOfflineLibrary ||
                        (currentCollectionCategory === CollectionCategoryStreaming &&
                            currentCollection === CollectionNameHistory)))

            PropertyChanges {
                target: node.redirectedProperties
                index: isTrackInfoFromDeckShown ? "" : "/Client/Librarian/Collection/CurrentIndex"
                action: isTrackInfoFromDeckShown
                    ? ""
                    : node.loadToDeckDirectly
                      ? "/Client/Librarian/LoadToDeck%1".arg(root.activeDeck)
                      : "/GUI/ShowLoadToDeckMenu"
                shiftAction: "/Client/Librarian/AddToPrepareArea"
                back: isTrackInfoShown ? "/GUI/CloseDialogs" : "/Qml/ControlFocus/PreviousFocusArea"
                forward: "/Qml/ControlFocus/NextFocusArea"
                up: isTrackInfoShown ? "/GUI/CloseDialogs" : "/GUI/Scripted/ShowTrackInfo"
                down: isTrackInfoShown ? "" : "/GUI/Scripted/ToggleTrackPreview"
                right: isTrackInfoShown ? "" : "/Qml/ControlFocus/NextFocusArea"
                left: isTrackInfoShown ? "" : "/Qml/ControlFocus/PreviousFocusArea"
            }
        },
        State {
            name: "StreamingTrackList"
            when: (!root.dialogOpen &&
                    browseViewVisible &&
                    currentFocusArea === FocusAreaTracklist &&
                    currentCollectionCategory === CollectionCategoryStreaming) ||
                (isTrackInfoShown && currentCollectionCategory === CollectionCategoryStreaming)

            PropertyChanges {
                target: node.redirectedProperties
                index: isTrackInfoFromDeckShown ? "" : "/Client/Librarian/StreamingCollection/CurrentIndex"
                action: isTrackInfoFromDeckShown
                    ? ""
                    : node.loadToDeckDirectly
                      ? "/Client/Librarian/LoadToDeck%1".arg(root.activeDeck)
                      : "/Client/Librarian/Streaming/PreLoadCheck"
                shiftAction: "/Client/Librarian/AddToPrepareArea"
                back: isTrackInfoShown ? "/GUI/CloseDialogs" : "/Qml/ControlFocus/PreviousFocusArea"
                forward: "/Qml/ControlFocus/NextFocusArea"
                up: isTrackInfoShown ? "/GUI/CloseDialogs" : "/GUI/Scripted/ShowTrackInfo"
                down: isTrackInfoShown ? "" : "/GUI/Scripted/ToggleTrackPreview"
                right: isTrackInfoShown ? "" : "/Qml/ControlFocus/NextFocusArea"
                left: isTrackInfoShown ? "" : "/Qml/ControlFocus/PreviousFocusArea"
            }
        },
        RemoteHostScreenPlaylistState {
            target: node.redirectedProperties
        },
        RemoteHostScreenPlaylistSingleLibraryViewState {
            target: node.redirectedProperties
        },
        RemoteHostScreenTracklistState {
            target: node.redirectedProperties
        },
        RemoteHostScreenTracklistSingleLibraryViewState {
            target: node.redirectedProperties
        },
        LoadToDeckMenuState {
            target: node.redirectedProperties
        },
        SelectPlaylistDeckMenuState {
            target: node.redirectedProperties
        },
        TouchFxViewState {
            target: node.redirectedProperties
        },
        TransitionFxViewState {
            target: node.redirectedProperties
        },
        UnsupportedPlaylistBankState {
            target: node.redirectedProperties
        },
        UnavailablePlaylistBankState {
            target: node.redirectedProperties
        },
        UnassignedPlaylistBankState {
            target: node.redirectedProperties
        }
    ]
}
