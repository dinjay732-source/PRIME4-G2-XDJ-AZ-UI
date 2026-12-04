import QtQuick 2.0
import StateMap 1.0
import airQuick 1.0
import EngineOS.UI.Style 1.0
import "../../Items"
import "../../Items/Utils"

Item {
    id: artistSong

    property int deckIndex: 1

    readonly property QObjProperty pSongName: Planck.getProperty(`/Engine/Deck${deckIndex}/Track/SongName`)
    readonly property string songName: pSongName.translator ? pSongName.translator.string : ""

    readonly property QObjProperty pTrackName: Planck.getProperty(`/Engine/Deck${deckIndex}/Track/TrackName`)
    readonly property string trackName: pTrackName.translator ? pTrackName.translator.string : ""

    readonly property QObjProperty pArtistName: Planck.getProperty(`/Engine/Deck${deckIndex}/Track/ArtistName`)
    readonly property string artistName: pArtistName.translator ? pArtistName.translator.string : ""

    readonly property QObjProperty pOnlyFileName: Planck.getProperty(
        "/Client/Preferences/Profile/Application/DisplayFileName"
    )
    readonly property bool onlyFileName: pOnlyFileName.translator && pOnlyFileName.translator.state

    readonly property QObjProperty pFileName: Planck.getProperty(`/Engine/Deck${deckIndex}/Track/FileName`)
    readonly property string fileName: pFileName && pFileName.translator ? pFileName.translator.string : ""

    readonly property QObjProperty pTrackSource: Planck.getProperty(`/Engine/Deck${deckIndex}/Track/Source`)
    readonly property string trackSource: pTrackSource.translator ? pTrackSource.translator.string : ""
    readonly property bool isStreamingTrack: trackSource.length > 0

    property alias songColor: songText.color

    property alias spacing: layout.spacing
    property int margins: 27

    property alias songFontColor: songText.color
    property alias songFontSize: songAirFont.pointSizeF
    property alias songFont: songText.font

    property bool scroll: true

    property alias streamingProviderIconWidth: streamingProviderIcon.width
    property real streamingProviderIconLeftMargin: 22
    property real streamingProviderTitleLeftMargin: 22

    AIRFont {
        id: songAirFont
        pointSizeF: 28
        family: root.robotoRegularFontLoader.name
    }

    property alias artistFontColor: artistText.color
    property alias artistFontSize: artistAirFont.pointSizeF
    property alias artistFont: artistText.font
    property alias artistVisible: artistText.visible

    AIRFont {
        id: artistAirFont
        pointSizeF: 24
        family: root.robotoRegularFontLoader.name
    }

    ColoredImage {
        id: streamingProviderIcon

        anchors {
            left: parent.left
            leftMargin: parent.streamingProviderIconLeftMargin
            verticalCenter: parent.verticalCenter
        }
        color: Style.icon01Color
		readonly property string scMark: typeof root !== "undefined" && root && root.scSlotIcon ? root.scSlotIcon(artistSong.trackSource, artistSong.deckIndex) : ""
		useOriginal: scMark !== ""
		source: visible ? (scMark !== "" ? scMark : `qrc:/Skins/UIKit/Icons/Source${artistSong.trackSource}.png`) : ""
		visible: artistSong.isStreamingTrack || scMark !== ""
		width: scMark !== "" ? 48 : src.width
        height: src.width > 0 ? (src.height / src.width) * width : 0
    }

	readonly property bool scNoSkipKeys: ["JP11", "JP11S", "NH08", "NH08S", "NH10"].indexOf(Config.device.name) >= 0
	readonly property QObjProperty pScPlay: Planck.getProperty(`/Engine/Deck${deckIndex}/PlayState`)
	readonly property bool scPlaying: !!(pScPlay && pScPlay.translator && pScPlay.translator.state)
	Row {
		id: scSkipKeys
		visible: artistSong.scNoSkipKeys
		anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
		opacity: artistSong.scPlaying ? 0.3 : 1
		Repeater {
			model: [{g: "\u2039", n: "PreviousTrack"}, {g: "\u203a", n: "NextTrack"}]
			Item {
				width: 48; height: scSkipKeys.height
				Text { anchors.centerIn: parent; text: modelData.g; color: Style.font02Color; font.pixelSize: 40 }
				MouseArea {
					anchors.fill: parent
					onClicked: {
						if (artistSong.scPlaying) return
						const t = Planck.getProperty(`/Engine/Deck${artistSong.deckIndex}/Track/${modelData.n}`)
						if (t && t.translator) t.translator.state = true
					}
				}
			}
		}
	}
	Column {
		id: layout

        anchors {
            verticalCenter: parent.verticalCenter
            verticalCenterOffset: -1
            left: streamingProviderIcon.visible ? streamingProviderIcon.right : parent.left
            leftMargin: streamingProviderIcon.visible ? streamingProviderTitleLeftMargin : parent.margins
			right: scSkipKeys.visible ? scSkipKeys.left : parent.right
			margins: parent.margins
		}

		spacing: -15

        ScrollableText {
            id: songText
            objectName: "Deck_Title"
            anchors {
                left: parent.left
                right: parent.right
            }
            height: artistText.visible ? artistSong.height / 2 : artistSong.height
            font: songAirFont.font
            color: Style.font02Color
            text: displayText.display
            textFormat: Text.PlainText
            scroll: artistSong.scroll
            pauseDuration: 10000
            speedMultiplier: 10.6

            TrackDisplayText {
                id: displayText

                filename: artistSong.fileName
                title: artistSong.songName
				providerName: artistSong.trackSource
				respectHideTitleArtist: true
            }
        }

        ScrollableText {
            id: artistText
            objectName: "Deck_Artist"
            anchors {
                left: parent.left
                right: parent.right
            }
            height: artistSong.height / 2
            font: artistAirFont.font
            color: Style.font01Color
            text: artistName
            textFormat: Text.PlainText
			visible: !artistSong.onlyFileName && !displayText.hideTitleArtist && text.length > 0
            scroll: artistSong.scroll
            pauseDuration: 10000
            speedMultiplier: 10.6
        }
    }
}
