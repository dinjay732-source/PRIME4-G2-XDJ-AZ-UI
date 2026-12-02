import QtQuick 2.0
import airQuick 1.0
import Planck 1.0
import StateMap 1.0
import EngineOS.UI.Style 1.0

import Embedded
import "../Common"

Item {
    id: recMainView

    property int recState

    readonly property string kStart: "START"
    readonly property string kStop: "STOP"
    readonly property string kResume: "RESUME"
    readonly property string kPause: "PAUSE"
    readonly property string kSave: "SAVE AS..."
    readonly property string kClear: "CLEAR"
    readonly property string kStartIconUrl: Qt.resolvedUrl("img/icon_start.png")
    readonly property string kStopIconUrl: Qt.resolvedUrl("img/icon_stop.png")

    readonly property QObjProperty pBlockedByStreaming: Planck.getProperty("/Engine/Mixer/Recorder/BlockedByStreaming")
    readonly property QObjProperty pDecksBlockedByStreaming: Planck.getProperty(
        "/Engine/Mixer/Recorder/DecksBlockedByStreaming"
    )
    readonly property bool isBlockedByStreaming: false
    Connections {
        target: pBlockedByStreaming ? pBlockedByStreaming.translator : null
        function onStateChanged() {
            if (pBlockedByStreaming.translator.state) pBlockedByStreaming.translator.state = false
        }
    }
    readonly property string decksBlockedByStreaming: pDecksBlockedByStreaming && pDecksBlockedByStreaming.translator
        ? pDecksBlockedByStreaming.translator.string
        : ""

    readonly property QObjProperty pPlaylistDeckActive: Planck.getProperty("/Client/Librarian/PlaylistDeck/Active")
    readonly property bool playlistDeckActive: pPlaylistDeckActive.translator && pPlaylistDeckActive.translator.state
    readonly property QObjProperty pPlaylistDeckIndex: Planck.getProperty("/Client/Librarian/PlaylistDeck/DeckIndex")
    readonly property int playlistDeckIndex: pPlaylistDeckIndex.translator
        ? pPlaylistDeckIndex.translator.unnormalized
        : 0

    readonly property bool isBlocked: isBlockedByStreaming || playlistDeckActive
    readonly property string blockedReason: isBlockedByStreaming
        ? decksBlockedByStreaming
        : `Recording is not permitted because a playlist is loaded to Deck ${playlistDeckIndex}.`

    signal buttonClicked(int action)

    AIRFont {
        id: bigTimeFont
        family: root.robotoRegularFontLoader.name
        pointSizeF: 115
    }

    AIRFont {
        id: smallTimeFont
        family: root.robotoRegularFontLoader.name
        pointSizeF: 92
    }

    Row {
        anchors {
            horizontalCenter: parent.horizontalCenter
        }
        visible: !recMainView.isBlocked || recState !== RecordingViewStateController.Ready
        x: 290
        y: 110

        Text {
            id: timeText

            readonly property QObjProperty pTime: Planck.getProperty("/Engine/Mixer/Recorder/RecordTime")
            text: pTime.translator.string
            color: Style.font02Color
            font: bigTimeFont.font
        }

        Text {
            id: deciTimeText
            anchors.baseline: timeText.baseline

            readonly property QObjProperty pTime: Planck.getProperty("/Engine/Mixer/Recorder/RecordTimeDecimals")
            text: "." + pTime.translator.unnormalized
            color: Style.font02Color
            font: smallTimeFont.font
        }
    }

    Item {
        width: recMainView.width / 2
        anchors {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.verticalCenter
        }
        visible: recMainView.isBlocked && recState === RecordingViewStateController.Ready
        Text {
            wrapMode: Text.WordWrap
            width: recMainView.width / 2
            anchors {
                horizontalCenter: parent.horizontalCenter
            }
            y: -40
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: recMainView.blockedReason
            color: Style.font02Color
            font: deckLabelFont.font

            property AIRFont deckLabelFont: AIRFont {
                family: "Roboto"
                pointSizeF: 20
            }
        }
    }

    Row {
        anchors {
            bottom: parent.bottom
            bottomMargin: 64
            horizontalCenter: parent.horizontalCenter
        }
        visible: !recMainView.isBlocked || recState !== RecordingViewStateController.Ready
        spacing: 30

        NucleusButton {
            id: leftButton
            width: 350
            height: 260
            onClicked: buttonClicked(leftButton.action)
            visible: title !== ""

            property int action
        }

        NucleusButton {
            id: rightButton
            width: 360
            height: 260
            onClicked: buttonClicked(rightButton.action)
            visible: title !== ""

            property int action
        }
    }

    states: [
        State {
            name: RecordingViewStateController.Blocked.toString()
            when: recMainView.isBlocked && recState === RecordingViewStateController.Ready

            PropertyChanges {
                target: leftButton
                title: ""
                visible: false
            }
            PropertyChanges {
                target: rightButton
                title: ""
                visible: false
            }
        },
        State {
            name: RecordingViewStateController.Ready.toString()
            when: !recMainView.isBlocked && recState === RecordingViewStateController.Ready

            PropertyChanges {
                target: leftButton
                title: kStart
                iconUrl: kStartIconUrl
                action: RecordingViewStateController.Start
            }
            PropertyChanges {
                target: rightButton
                visible: false
            }
        },
        State {
            name: RecordingViewStateController.Recording.toString()
            when: recState === RecordingViewStateController.Recording

            PropertyChanges {
                target: leftButton
                title: kPause
                iconUrl: Qt.resolvedUrl("img/icon_pause.png")
                action: RecordingViewStateController.Pause
            }
            PropertyChanges {
                target: rightButton
                title: kStop
                iconUrl: kStopIconUrl
                action: RecordingViewStateController.Stop
                visible: true
            }
        },
        State {
            name: RecordingViewStateController.Paused.toString()
            when: recState === RecordingViewStateController.Paused

            PropertyChanges {
                target: leftButton
                title: kResume
                iconUrl: kStartIconUrl
                action: RecordingViewStateController.Resume
            }
            PropertyChanges {
                target: rightButton
                title: kStop
                iconUrl: kStopIconUrl
                action: RecordingViewStateController.Stop
                visible: true
            }
        },
        State {
            name: RecordingViewStateController.Stopped.toString()
            when: recState === RecordingViewStateController.Stopped

            PropertyChanges {
                target: leftButton
                title: kClear
                iconUrl: Qt.resolvedUrl("img/icon_clear.png")
                action: RecordingViewStateController.Clear
            }
            PropertyChanges {
                target: rightButton
                title: kSave
                iconUrl: Qt.resolvedUrl("img/icon_destination.png")
                action: RecordingViewStateController.Save
                visible: true
            }
        }
    ]
}
