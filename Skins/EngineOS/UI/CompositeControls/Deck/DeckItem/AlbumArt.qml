import QtQuick
import Planck
import StateMap 1.0

Item {
    id: albumArt
    objectName: "Deck_AlbumArt"

    required property int deckIndex

    property PerformanceViewDeckInterface deckView: PlanckGUI.views.performanceViewController.deckController.deckViews[
        deckIndex - 1
    ]

    property alias enableTrackInfo: tapHandler.enabled
    readonly property string albumArtPath: deckView && deckView.artistSongView && deckView.artistSongView.albumArtPath
    readonly property TrackInfoViewControllerInterface trackInfoController: PlanckGUI.views.trackInfoViewController
    readonly property QObjProperty pShowTrackInfo: Planck.getProperty("/GUI/ShowTrackInfo")

    Image {
        anchors.fill: parent
        antialiasing: true
        fillMode: Image.PreserveAspectCrop
        id: scArtImage
        property int scArtTick: 0
        Timer {
            interval: 500; repeat: true
            running: scArtImage.visible && (typeof root !== "undefined" && root && root.scDeckArtUrl) && root.scDeckArtPending(albumArt.deckIndex, albumArt.albumArtPath, scArtImage.source)
            onTriggered: scArtImage.scArtTick = (scArtImage.scArtTick + 1) & 0xffff
        }
        source: (typeof root !== "undefined" && root && root.scDeckArtUrl) ? root.scDeckArtUrl(albumArt.deckIndex, albumArt.albumArtPath, scArtImage.scArtTick, albumArt.deckView && albumArt.deckView.artistSongView ? albumArt.deckView.artistSongView.songName : "") : albumArt.albumArtPath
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
