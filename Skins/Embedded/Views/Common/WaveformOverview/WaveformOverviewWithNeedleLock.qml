import QtQuick 2.9
import StateMap 1.0
import EngineOS.UI.Style 1.0

WaveformOverview {
    id: waveformOverview

    property bool isInGridEditor: false
    readonly property bool isRightDeck: deckIndex % 2 == 0
    property alias needleLockMouseAreaPressed: needleLockMouseArea.pressed
    property alias backgroundColor: background.color

    invisibleActiveAreaWidthAtBeginning: waveformOverview.songLoaded ? 148 : 0
    invisibleActiveAreaWidthAtEnd: waveformOverview.songLoaded ? 128 : 0
    isActiveDeck: true
    markerScale: 0.75

    Rectangle {
        id: background
        z: -1
        anchors.fill: parent
        color: "#05070A"
    }

    // Pannello sinistro REMAIN / TIME sotto il numero del Deck (identico a XDJ-AZ)
    Item {
        id: azLeftRemain
        x: 0; y: 0
        width: 144; height: parent.height
        z: 10
        visible: waveformOverview.songLoaded
        property bool showElapsed: false
        readonly property real totalSec: (waveformOverview.trackLength > 0) ? (waveformOverview.trackLength / 44100.0) : 0
        readonly property real ratio: Math.max(0, Math.min(1, waveformOverview.songPosition || 0))
        readonly property real dispSec: showElapsed ? (totalSec * ratio) : Math.max(0, totalSec * (1.0 - ratio))
        readonly property string timeStr: {
            const sTot = Math.floor(dispSec)
            const m = Math.floor(sTot / 60)
            const s = sTot % 60
            return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s
        }
        Row {
            x: 2; y: 0; spacing: 3
            Text { text: azLeftRemain.showElapsed ? "ELAPSED" : "REMAIN"; color: "#FFFFFF"; font.family: "sans-serif"; font.pixelSize: 10; font.bold: true }
            Text { text: "/ TIME"; color: "#7C828D"; font.family: "sans-serif"; font.pixelSize: 10; font.bold: true }
        }
        Text {
            x: 0; y: 12
            text: azLeftRemain.totalSec > 0 ? azLeftRemain.timeStr : "00:00"
            color: "#FFFFFF"
            font.family: "sans-serif"
            font.pixelSize: 36
            font.weight: Font.Light
            font.letterSpacing: 0.5
        }
        MouseArea {
            anchors.fill: parent
            onClicked: azLeftRemain.showElapsed = !azLeftRemain.showElapsed
        }
    }

    // Pannello destro Q / ±6 / WIDE sotto al box BPM (identico a XDJ-AZ)
    Rectangle {
        x: parent.width - 126; y: 0
        width: 126; height: parent.height
        z: 10
        color: "#090C12"
        border.color: "#262C36"
        border.width: 1
        visible: waveformOverview.songLoaded
        readonly property bool isAct: waveformOverview.deckData ? waveformOverview.deckData.activeDeck : false
        Column {
            anchors.centerIn: parent
            spacing: 2
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12
                Text { text: "Q"; color: "#FF2A2A"; font.family: "sans-serif"; font.pixelSize: 15; font.bold: true }
                Text {
                    text: parent.parent.parent.isAct ? "±6" : "WIDE"
                    color: parent.parent.parent.isAct ? "#38FF5C" : "#FF2A2A"
                    font.family: "sans-serif"; font.pixelSize: 15; font.bold: true
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                readonly property var pOrig: Planck.getProperty("/Engine/Deck" + waveformOverview.deckIndex + "/Track/Bpm")
                text: parent.parent.parent.isAct ? "+0.00%" : ((pOrig && pOrig.translator && pOrig.translator.unnormalized > 0) ? pOrig.translator.unnormalized.toFixed(1) : "125.0")
                color: parent.parent.parent.isAct ? "#E2E8F0" : "#7C828D"
                font.family: "sans-serif"; font.pixelSize: 14; font.bold: true
            }
        }
    }

    MouseArea {
        id: needleLockMouseArea

        readonly property QObjProperty pNeedleLock: Planck.getProperty(
            "/Client/Preferences/Profile/Application/NeedleLock"
        )
        readonly property bool needleLock: pNeedleLock && pNeedleLock.translator ? pNeedleLock.translator.state : false

        readonly property QObjProperty pPlayState: Planck.getProperty(
            "/Engine/Deck%1/PlayState".arg(waveformOverview.deckIndex)
        )
        readonly property bool playState: pPlayState && pPlayState.translator ? pPlayState.translator.state : false

        readonly property QObjProperty pExternalScratchWheelTouch: Planck.getProperty(
            "/Engine/Deck%1/ExternalScratchWheelTouch".arg(waveformOverview.deckIndex)
        )
        readonly property bool externalScratchWheelTouch: pExternalScratchWheelTouch &&
        pExternalScratchWheelTouch.translator
            ? pExternalScratchWheelTouch.translator.state
            : false

        readonly property QObjProperty pMotorizedPlatterScratch: Planck.getProperty(
            "/Engine/Deck%1/MotorizedPlatterScratch".arg(waveformOverview.deckIndex)
        )
        readonly property bool motorizedPlatterScratch: pMotorizedPlatterScratch && pMotorizedPlatterScratch.translator
            ? pMotorizedPlatterScratch.translator.state
            : false

        readonly property QObjProperty pShowBrowseView: Planck.getProperty("/GUI/ShowBrowseView")
        readonly property bool playerViewVisible: pShowBrowseView.translator
            ? pShowBrowseView.translator.state === false
            : true

        anchors.fill: waveformOverview.scrubMouseArea
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onPressed: mouse => {
            mouse.accepted = true
            forceActiveFocus()
        }
        onClicked: mouse => {
            mouse.accepted = true
        }
        onDoubleClicked: mouse => {
            mouse.accepted = true
        }
        onPressAndHold: mouse => {
            mouse.accepted = true
        }
        onReleased: mouse => {
            mouse.accepted = true
        }
        onWheel: wheel => {
            wheel.accepted = true
        }
        enabled: needleLock &&
            playState &&
            !externalScratchWheelTouch &&
            !motorizedPlatterScratch &&
            (Config.device.hasSideScreens || playerViewVisible)
    }
}
