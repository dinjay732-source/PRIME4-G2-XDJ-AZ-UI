import QtQuick
import Qt5Compat.GraphicalEffects

import UIKit.Icons as Icons

import EngineOS.UI.Style
import Planck
import StateMap 1.0

Item {
    id: albumArt
    objectName: "Deck_AlbumArt"

    required property int deckIndex

    readonly property PerformanceViewDeckInterface deckView: PlanckGUI.views.performanceViewController.deckController
        .deckViews[deckIndex - 1]
    readonly property bool useOpacityMask: !deckView.isMediaDeck &&
        !(deckView.computer && !deckView.computerIsConnected)
    property int radius: 0
    property alias enableTrackInfo: tapHandler.enabled
    readonly property string albumArtPath: deckView && deckView.artistSongView && deckView.artistSongView.albumArtPath
    readonly property TrackInfoViewControllerInterface trackInfoController: PlanckGUI.views.trackInfoViewController
    readonly property QObjProperty pShowTrackInfo: Planck.getProperty("/GUI/ShowTrackInfo")

    Image {
        id: image
        anchors.fill: parent
        antialiasing: true
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(256, 256)
        asynchronous: true
        property int scArtTick: 0
        Timer {
            interval: 500; repeat: true
            running: albumArt.visible && albumArt.useOpacityMask && (typeof root !== "undefined" && root && root.scDeckArtUrl) && root.scDeckArtPending(albumArt.deckIndex, albumArt.albumArtPath, image.source)
            onTriggered: image.scArtTick = (image.scArtTick + 1) & 0xffff
        }
        source: (typeof root !== "undefined" && root && root.scDeckArtUrl) ? root.scDeckArtUrl(albumArt.deckIndex, albumArt.albumArtPath, image.scArtTick, albumArt.deckView && albumArt.deckView.artistSongView ? albumArt.deckView.artistSongView.songName : "") : albumArt.albumArtPath
        visible: false
    }

    OpacityMask {
        anchors.fill: image
        source: image
        visible: albumArt.useOpacityMask
        maskSource: Rectangle {
            width: image.width
            height: image.height
            radius: albumArt.radius
            visible: false
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: albumArt.radius
        color: Style.surface02Color
        visible: !albumArt.useOpacityMask

        Icons.ColoredImage {
            anchors.fill: parent
            source: albumArt.albumArtPath
            color: Style.icon02Color
        }
    }

    TapHandler {
        id: tapHandler
        enabled: false
        onTapped: {
            if (pShowTrackInfo && pShowTrackInfo.translator && pShowTrackInfo.translator.state) {
                return
            }
            trackInfoController.openTrackInfoForDeckId(deckIndex)
        }
    }
}
