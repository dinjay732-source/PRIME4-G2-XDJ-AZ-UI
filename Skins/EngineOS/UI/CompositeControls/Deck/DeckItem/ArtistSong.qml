import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import UIKit.Icons as Icons
import UIKit.Elements

import EngineOS.UI.Style
import Planck
import StateMap 1.0
import Embedded

RowLayout {
    id: artistSong

    required property ArtistSongViewInterface view
    required property int deckIndex

    property bool artistVisible: true
    property bool scroll: true

    property int horizontalAlignment: Qt.AlignLeft

    property alias textSpacing: textColumn.spacing

    property int titleTopPadding: 0

    property color songTextColor: Style.font02Color
    property color artistTextColor: Style.font01Color

    property font songTextFont: Style.fontH0
    property font artistTextFont: Style.fontH3

    property int iconWidth: 24

    readonly property var scHead: typeof root !== "undefined" && root && root.scShadowHeadOf ? root.scShadowHeadOf(deckIndex) : null
    readonly property QObjProperty pScHideTitleArtist: Planck.getProperty("/Client/Preferences/HideTitleArtist")
    readonly property bool scHideTitleArtist: !!(pScHideTitleArtist && pScHideTitleArtist.translator && pScHideTitleArtist.translator.state)
    readonly property string songName: scHideTitleArtist ? "" : ((scHead && scHead.title) || view.songName)
    readonly property string artistName: scHideTitleArtist ? "" : (scHead && scHead.title ? scHead.artist : view.artistName)
    readonly property bool onlyFileName: view.onlyFileName && !(scHead && scHead.title)
    readonly property string trackSource: view.trackSource
    readonly property bool isStreamingTrack: trackSource.length > 0
    readonly property bool isStemmed: scHead && scHead.title ? scHead.stems : view.stemmed
    readonly property bool isDownloaded: view.downloaded
    readonly property bool isDemoContent: view.isDemoContent
    readonly property bool explicitLyrics: view.explicitLyrics
    readonly property string iconImage: view.iconImage
    readonly property bool useOriginalIcon: view.useOriginalIcon
    readonly property bool isComputerDeck: view.isComputerDeck
    readonly property TrackInfoViewControllerInterface trackInfoController: PlanckGUI.views.trackInfoViewController
    property alias enableTrackInfo: tapHandler.enabled
    readonly property QObjProperty pShowTrackInfo: Planck.getProperty("/GUI/ShowTrackInfo")
    property alias titleArtistSpacing: textColumn.spacing
    spacing: 8

    TextMetrics {
        id: songTextMetrics
        font: artistSong.songTextFont
        text: artistSong.songName
    }
    TextMetrics {
        id: artistTextMetrics
        font: artistSong.artistTextFont
        text: artistSong.artistName
    }

    ColumnLayout {
        id: textColumn
        Layout.fillHeight: true
        Layout.fillWidth: true
        spacing: 0

        ScrollableWrapper {
            Layout.fillHeight: true
            Layout.fillWidth: true
            Layout.topMargin: artistSong.titleTopPadding
            Layout.bottomMargin: -artistSong.titleTopPadding
            implicitHeight: songTextMetrics.height

            horizontalAlignment: artistSong.horizontalAlignment
            scroll: artistSong.scroll

            itemComponent: Row {
                spacing: 4
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    visible: !artistSong.onlyFileName
                    Loader {
                        objectName: "Deck_StemsIcon"
                        anchors.verticalCenter: parent.verticalCenter
                        active: Planck.hasStemsPreRenderedPlayback() ||
                            (artistSong.isDemoContent && Config.device.hasDemoContentPreRenderedStems)
                        visible: active && artistSong.isStemmed
                        sourceComponent: Icons.Stems30x30 {
                            width: artistSong.iconWidth
                            height: src.width > 0 ? (src.height / src.width) * width : 0
                        }
                    }
                    Icons.ColoredImage {
                        objectName: "Deck_ComputerAppIcon"
                        anchors.verticalCenter: parent.verticalCenter
                        color: Style.icon01Color
                        height: src.width > 0 ? (src.height / src.width) * width : 0
                        source: visible ? artistSong.iconImage : ""
                        visible: artistSong.isComputerDeck && artistSong.iconImage !== ""
                        width: artistSong.iconWidth
                        useOriginal: artistSong.useOriginalIcon
                    }
                    Icons.ColoredImage {
                        objectName: "Deck_StreamingProviderIcon"
                        anchors.verticalCenter: parent.verticalCenter
                        color: Style.icon01Color
                        readonly property string scMark: typeof root !== "undefined" && root && root.scSlotIcon ? root.scSlotIcon(artistSong.trackSource, artistSong.deckIndex) : ""
                        useOriginal: scMark !== ""
                        source: visible ? (scMark !== "" ? scMark : `qrc:/streaming/${artistSong.trackSource}/Icon.png`) : ""
                        width: artistSong.iconWidth
                        height: src.width > 0 ? (src.height / src.width) * width : 0
                        visible: artistSong.isStreamingTrack || scMark !== ""
                    }
                    Icons.Download {
                        objectName: "Deck_DownloadedIcon"
                        anchors.verticalCenter: parent.verticalCenter
                        color: Style.active01Color
                        width: artistSong.iconWidth
                        height: src.width > 0 ? (src.height / src.width) * width : 0
                        visible: artistSong.isDownloaded
                    }
                    Icons.Explicit {
                        objectName: "Deck_ExplicitIcon"
                        anchors.verticalCenter: parent.verticalCenter
                        width: artistSong.iconWidth
                        height: sourceSize.width > 0 ? (sourceSize.height / sourceSize.width) * width : 0
                        visible: artistSong.explicitLyrics
                    }
                }
                Text {
                    objectName: "Deck_Title"
                    anchors.verticalCenter: parent.verticalCenter
                    font: artistSong.songTextFont
                    color: artistSong.songTextColor
                    text: artistSong.songName
                    textFormat: Text.PlainText
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        ScrollableWrapper {
            Layout.fillHeight: true
            Layout.fillWidth: true
            implicitHeight: artistTextMetrics.height

            horizontalAlignment: artistSong.horizontalAlignment
            scroll: artistSong.scroll
            visible: artistSong.artistVisible && !artistSong.onlyFileName && artistSong.artistName.length > 0

            itemComponent: Text {
                objectName: "Deck_Artist"
                anchors.verticalCenter: parent.verticalCenter
                font: artistSong.artistTextFont
                color: artistSong.artistTextColor
                text: artistSong.artistName
                textFormat: Text.PlainText
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
    readonly property bool scNoSkipKeys: ["JP11", "JP11S", "NH08", "NH08S", "NH10"].indexOf(Config.device.name) >= 0
    readonly property QObjProperty pScPlay: deckIndex > 0 ? Planck.getProperty(`/Engine/Deck${deckIndex}/PlayState`) : null
    readonly property bool scPlaying: !!(pScPlay && pScPlay.translator && pScPlay.translator.state)
    Row {
        id: scSkipKeys
        visible: artistSong.scNoSkipKeys && artistSong.deckIndex > 0 && !(artistSong.scHead && artistSong.scHead.title)
        Layout.fillHeight: true
        Layout.alignment: Qt.AlignVCenter
        opacity: artistSong.scPlaying ? 0.3 : 1
        Repeater {
            model: [{g: "\u2039", n: "PreviousTrack"}, {g: "\u203a", n: "NextTrack"}]
            Item {
                width: 40; height: Math.max(32, scSkipKeys.height)
                Text { anchors.centerIn: parent; text: modelData.g; color: artistSong.songTextColor; font.pixelSize: 36 }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (artistSong.scPlaying || artistSong.deckIndex <= 0) return
                        const t = Planck.getProperty(`/Engine/Deck${artistSong.deckIndex}/Track/${modelData.n}`)
                        if (t && t.translator) t.translator.state = true
                    }
                }
            }
        }
    }
    TapHandler {
        id: tapHandler
        enabled: false
        onTapped: eventPoint => {
            if (scSkipKeys.visible && eventPoint.position.x >= scSkipKeys.x) {
                return
            }
            if (pShowTrackInfo && pShowTrackInfo.translator && pShowTrackInfo.translator.state) {
                return
            }
            trackInfoController.openTrackInfoForDeckId(deckIndex)
        }
    }
}
