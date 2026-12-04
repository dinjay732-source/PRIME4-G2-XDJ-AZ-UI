import QtQuick 2.15
import QtQuick.Layouts 1.15

import EngineOS.UI.Style 1.0

import Planck 1.0
import Embedded

ColumnLayout {
    implicitHeight: 64
    implicitWidth: 300

    spacing: 8

    readonly property AbstractCollectionController collectionController: Planck.librarianController
        .currentCollectionController
    readonly property QAbstractItemModel collectionModel: collectionController
        ? collectionController.collectionModel
        : null
    readonly property var currentModelIndex: collectionController
        ? collectionController.collectionSelectionModel.currentIndex
        : null

    // The new library view owns the browser for its own sources, and the load it
    // starts reads its own selection (TracklistViewModel::selectedTrackPath), not
    // the librarian collection's - LibrarianController skips the collection
    // entirely for those sources. The collection's current row is then whatever
    // the legacy browser was last left on, so summarising it named a different
    // track than the one about to load.
    readonly property LibraryViewModelInterface libraryViewModel: PlanckGUI.views.libraryViewModel
    readonly property bool fromNewLibrary: libraryViewModel && libraryViewModel.usesNewLibraryUI
    readonly property var newLibraryTrack: fromNewLibrary && libraryViewModel.tracklistViewModel
        ? libraryViewModel.tracklistViewModel.selectedTrack
        : {}

    // The new library names these fields as the collection roles are named, so
    // one accessor serves both sources.
    function getRoleData(role, name) {
        if (fromNewLibrary) {
            const value = newLibraryTrack[name]
            return value !== undefined ? value : ""
        }
        if (collectionModel) {
            const roleData = collectionModel.data(currentModelIndex, role)
            if (roleData) {
                return roleData
            }
        }
        return ""
    }

    RowLayout {
        Layout.fillHeight: true
        Layout.fillWidth: true

        Image {
            objectName: "LoadOverlayTrackInfo_AlbumArt"
            sourceSize: Qt.size(160, 160)
            asynchronous: true
            Layout.fillHeight: true
            Layout.minimumWidth: height
            Layout.maximumWidth: height
            source: getRoleData(AbstractCollectionModel.AlbumArt, "albumArt")
        }

        ColumnLayout {
            Layout.fillHeight: true
            Layout.fillWidth: true

            ScrollableText {
                objectName: "LoadOverlayTrackInfo_Title"
                Layout.fillHeight: true
                Layout.fillWidth: true
                scroll: true
                color: Style.font02Color
                font: Style.fontH1
                text: getRoleData(AbstractCollectionModel.Song, "song")
            }

            ScrollableText {
                objectName: "LoadOverlayTrackInfo_Artist"
                Layout.fillHeight: true
                Layout.fillWidth: true
                scroll: true
                color: Style.font01Color
                font: Style.fontH4
                text: getRoleData(AbstractCollectionModel.Artist, "artist")
            }
        }

        RowLayout {
            Layout.fillHeight: true
            spacing: 32

            Rating {
                rating: {
                    const ratingData = getRoleData(AbstractCollectionModel.Rating, "rating")
                    ratingData === "" ? 0 : ratingData
                }
            }

            Text {
                objectName: "LoadOverlayTrackInfo_BPM"
                color: Style.font02Color
                font: Style.fontH1
                text: getRoleData(AbstractCollectionModel.Bpm, "bpm")
            }

            Text {
                objectName: "LoadOverlayTrackInfo_Key"
                color: root.getColorForKey(text, Style.font02Color)
                font: Style.fontH1
                text: getRoleData(AbstractCollectionModel.Key, "key")
            }

            Text {
                objectName: "LoadOverlayTrackInfo_Length"
                color: Style.font02Color
                font: Style.fontH1
                text: getRoleData(AbstractCollectionModel.Length, "length")
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.minimumHeight: 2
        Layout.maximumHeight: Layout.minimumHeight

        color: Style.font01Color
    }
}
