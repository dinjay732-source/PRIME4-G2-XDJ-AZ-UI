import QtQuick
import QtQuick.Layouts

import EngineOS.UI.Style
import Embedded
import EngineOS.UI.CompositeControls
import UIKit.Elements

import Planck

Item {
    id: deckSharedItems

    required property PerformanceViewDeckInterface deckView

    readonly property PerformanceViewDeckDataInterface deckData: deckView.deckData
    readonly property bool isRemoteDeck: PlanckGUI.views.performanceViewController.deckController.isRemoteDeck[
        deckData.deckIndex - 1
    ]
    readonly property bool canOpenTrackInfo: deckData.songLoaded && !isRemoteDeck

    readonly property var allLayouts: [
        PerformanceViewDeckInterface.Portrait,
        PerformanceViewDeckInterface.GroupedMain,
        PerformanceViewDeckInterface.GroupedMini,
        PerformanceViewDeckInterface.StackedMain,
        PerformanceViewDeckInterface.StackedMini,
        PerformanceViewDeckInterface.WaveMain,
        PerformanceViewDeckInterface.WaveMini,
        PerformanceViewDeckInterface.ArtMain,
        PerformanceViewDeckInterface.ArtMini,
    ]
    readonly property var landscapeLayouts: [
        PerformanceViewDeckInterface.GroupedMain,
        PerformanceViewDeckInterface.GroupedMini,
        PerformanceViewDeckInterface.StackedMain,
        PerformanceViewDeckInterface.StackedMini,
        PerformanceViewDeckInterface.WaveMain,
        PerformanceViewDeckInterface.WaveMini,
        PerformanceViewDeckInterface.ArtMain,
        PerformanceViewDeckInterface.ArtMini,
    ]
    readonly property var portraitLayouts: [PerformanceViewDeckInterface.Portrait]

    readonly property AlbumArt trackAlbumArt: trackAlbumArtLoader.item
    readonly property ArtistSong trackArtistSong: trackArtistSongLoader.item
    readonly property DeckInfoTimeInfo trackTimeInfo: trackTimeInfoLoader.item
    readonly property KeyInfo trackKeyInfo: trackKeyInfoLoader.item
    readonly property BpmInfo trackBpmInfo: trackBpmInfoLoader.item
    readonly property AutoLoop autoLoop: autoLoopLoader.item
    readonly property BeatJump beatJump: beatJumpLoader.item
    readonly property JP07SyncIndicator syncIndicator: syncIndicatorLoader.item
    readonly property LeadIndicator leadIndicator: leadIndicatorLoader.item
    readonly property SoftTakeoverIndicators softTakeoverIndicators: softTakeoverIndicatorsLoader.item
    readonly property SpeedInfo speedInfo: speedInfoLoader.item
    readonly property DeckWaveformOverviewGroup overviewWaveformGroup: overviewWaveformGroupLoader.item
    readonly property ScrollableTimeInfo scrollableTimeInfo: scrollableTimeInfoLoader.item
    readonly property Text pitchRangeText: pitchRangeTextLoader.item
    readonly property DeckLeadButton leadButton: leadButtonLoader.item
    readonly property Text pitchValueText: pitchValueTextLoader.item
    readonly property MediaProgress mediaProgress: mediaProgressLoader.item
    readonly property MediaTransport mediaTransport: mediaTransportLoader.item
    readonly property MediaCloseButton mediaCloseButton: mediaCloseButtonLoader.item

    readonly property bool needleLockMouseAreaPressed: overviewWaveformGroup
        ? overviewWaveformGroup.needleLockMouseAreaPressed
        : false

    visible: false

    DeckSharedItemLoader {
        id: trackAlbumArtLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: AlbumArt {
            deckIndex: deckSharedItems.deckData.deckIndex
            enableTrackInfo: deckSharedItems.canOpenTrackInfo
        }
    }

    DeckSharedItemLoader {
        id: trackArtistSongLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: ArtistSong {
            deckIndex: deckSharedItems.deckData.deckIndex
            view: deckSharedItems.deckView.artistSongView
            scroll: deckSharedItems.deckData.activeDeck
            enableTrackInfo: deckSharedItems.canOpenTrackInfo
        }
    }

    DeckSharedItemLoader {
        id: trackTimeInfoLoader
        usedByLayouts: deckSharedItems.landscapeLayouts

        sourceComponent: DeckInfoTimeInfo {
            deckIndex: deckSharedItems.deckData.deckIndex
            showMilliseconds: false
            extraTouchHeight: 24
            textAligned: Text.AlignRight
            timeFont: Style.fontH0
        }
    }

    DeckSharedItemLoader {
        id: trackKeyInfoLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: KeyInfo {
            deckIndex: deckSharedItems.deckData.deckIndex
            displayOffset: true
            keyEditorController: deckSharedItems.deckView && deckSharedItems.deckView.keyEditor
        }
    }

    DeckSharedItemLoader {
        id: trackBpmInfoLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: BpmInfo {
            objectName: "PerformanceView_Deck_BpmInfo"
            deckIndex: deckSharedItems.deckData.deckIndex
            font: Style.makeFont(Style.fontDisplay.family, 36, Font.Normal)
        }
    }

    DeckSharedItemLoader {
        id: autoLoopLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: AutoLoop {
            deckIndex: deckSharedItems.deckView.deckData.deckIndex
            view: deckSharedItems.deckView.autoLoopView
            spacing: 6
            iconWidth: 26
            iconHeight: 16
            textFont: Style.fontH1
        }
    }

    DeckSharedItemLoader {
        id: beatJumpLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: BeatJump {
            view: deckSharedItems.deckView.beatJumpView
            deckIndex: deckSharedItems.deckView.deckData.deckIndex
            spacing: 6
            iconWidth: 26
            iconHeight: 16
            textFont: Style.fontH1
        }
    }

    DeckSharedItemLoader {
        id: syncIndicatorLoader
        usedByLayouts: deckSharedItems.landscapeLayouts

        sourceComponent: JP07SyncIndicator {
            deckIndex: deckSharedItems.deckData.deckIndex
        }
    }

    DeckSharedItemLoader {
        id: leadIndicatorLoader
        usedByLayouts: deckSharedItems.landscapeLayouts

        sourceComponent: LeadIndicator {}
    }

    DeckSharedItemLoader {
        id: softTakeoverIndicatorsLoader
        usedByLayouts: deckSharedItems.landscapeLayouts

        sourceComponent: SoftTakeoverIndicators {
            readonly property real contentWidth: iconWidth * 2 + spacing
            Layout.preferredWidth: contentWidth
            Layout.minimumWidth: contentWidth
            Layout.preferredHeight: iconHeight
            speedOffsetIsUp: deckSharedItems.deckView.speedOffsetIsUp
            speedOffsetIsDown: deckSharedItems.deckView.speedOffsetIsDown
            spacing: -4
        }
    }

    DeckSharedItemLoader {
        id: speedInfoLoader
        usedByLayouts: deckSharedItems.landscapeLayouts

        sourceComponent: SpeedInfo {
            speedState: deckSharedItems.deckData.speedState
            speedRange: deckSharedItems.deckData.speedRange
            speedStateTextHorizontalAlignment: Text.AlignRight
            flat: true
            speedRangeTextFont: Style.fontH1
            speedStateTextFont: Style.fontH1
            columnSpacing: 0
        }
    }

    DeckSharedItemLoader {
        id: overviewWaveformGroupLoader
        usedByLayouts: deckSharedItems.landscapeLayouts

        sourceComponent: DeckWaveformOverviewGroup {
            deckIndex: deckSharedItems.deckData.deckIndex
            deckLoaded: deckSharedItems.deckData.songLoaded
        }
    }

    DeckSharedItemLoader {
        id: scrollableTimeInfoLoader
        usedByLayouts: deckSharedItems.portraitLayouts

        sourceComponent: ScrollableTimeInfo {
            deckIndex: deckSharedItems.deckData.deckIndex
            scroll: true
            pauseDuration: 2000
            infinitySignScale: 0.5
            horizontalAlignment: Qt.AlignHCenter
        }
    }

    DeckSharedItemLoader {
        id: pitchRangeTextLoader
        usedByLayouts: deckSharedItems.portraitLayouts

        sourceComponent: Text {
            objectName: "Deck_SpeedInfo_PitchRange"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "±%1".arg(deckSharedItems.deckData.speedRange)
            font: Style.fontH0
            color: Style.font01Color
        }
    }

    DeckSharedItemLoader {
        id: leadButtonLoader
        usedByLayouts: deckSharedItems.portraitLayouts

        sourceComponent: DeckLeadButton {
            deckIndex: deckSharedItems.deckData.deckIndex
            onClicked: deckSharedItems.deckView.onLeadClicked()
        }
    }

    DeckSharedItemLoader {
        id: pitchValueTextLoader
        usedByLayouts: deckSharedItems.portraitLayouts

        sourceComponent: Text {
            objectName: "Deck_SpeedInfo_PitchValue"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: `${deckSharedItems.deckData.speedState > 0 ? "+" : ""}${deckSharedItems.deckData.speedState.toFixed(Math.abs(deckSharedItems.deckData.speedState) === 100 ? 0 : 2)}%`
            font: Style.fontH0
            color: Style.font01Color
        }
    }

    DeckSharedItemLoader {
        id: mediaProgressLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: MediaProgress {
            view: deckSharedItems.deckView.progressView
            isPlaying: !!deckSharedItems.deckView?.transportActions?.isPlaying
        }
    }

    DeckSharedItemLoader {
        id: mediaTransportLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: MediaTransport {
            view: deckSharedItems.deckView.transportActions
        }
    }

    DeckSharedItemLoader {
        id: mediaCloseButtonLoader
        usedByLayouts: deckSharedItems.allLayouts

        sourceComponent: MediaCloseButton {
            view: deckSharedItems.deckView.transportActions
        }
    }
}
