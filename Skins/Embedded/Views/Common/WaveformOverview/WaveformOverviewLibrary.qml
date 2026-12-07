import QtQuick 2.0
import Planck 1.0
import StateMap 1.0
import airQuick 1.0

import EngineOS.UI.Style 1.0

Item {
    id: waveformOverview

    anchors.fill: parent

    property var trackData: null
    readonly property int availableHeight: parent.height
    readonly property var trackLength: trackData ? trackData.lengthInSamples : 1
    readonly property bool trackLengthValid: trackLength >= 1
    readonly property alias hasValidData: waveformOverviewView.hasValidData

    WaveformOverviewView {
        id: waveformOverviewView
        objectName: "Library_WaveformOverview_WaveformOverviewView"
        anchors.left: parent.left
        anchors.top: parent.top
        width: Math.min(parent.width, 148)

        height: parent.height

        property QObjProperty waveformStyleProperty: Planck.getProperty(
            "/Client/Preferences/Profile/Application/WaveformStyle"
        )
        rgbMode: waveformStyleProperty.translator && waveformStyleProperty.translator.index == 1

        displayType: Planck.getProperty("/Client/Preferences/Profile/Application/TrackOverviewStyle").translator
            .index === 1
            ? WaveformOverviewView.Butterfly
            : WaveformOverviewView.Praline

        trackData: waveformOverview.trackData

        songPosition: songPosition

        remainingLowColor: rgbMode ? "#ff1428" : ((root.scWave === "blue" || Boolean(Math.azBlueWaveLocked)) ? "#0068ff" : (root.scWave === "3band" ? "#0055e2" : Style.waveformLowColor))
        remainingMidColor: rgbMode ? "#00e632" : ((root.scWave === "blue" || Boolean(Math.azBlueWaveLocked)) ? "#0068ff" : (root.scWave === "3band" ? "#ffa500" : Style.waveformMidColor))
        remainingHighColor: rgbMode ? "#0078ff" : ((root.scWave === "blue" || Boolean(Math.azBlueWaveLocked)) ? "#42b8ff" : (root.scWave === "3band" ? "#ffffff" : Style.waveformHighColor))
        elapsedLowColor: rgbMode ? "#7f0a14" : ((root.scWave === "blue" || Boolean(Math.azBlueWaveLocked)) ? "#00327a" : (root.scWave === "3band" ? "#00307f" : Style.waveformLowPastColor))
        elapsedMidColor: rgbMode ? "#007319" : ((root.scWave === "blue" || Boolean(Math.azBlueWaveLocked)) ? "#00327a" : (root.scWave === "3band" ? "#996300" : Style.waveformMidPastColor))
        elapsedHighColor: rgbMode ? "#003c80" : ((root.scWave === "blue" || Boolean(Math.azBlueWaveLocked)) ? "#215c80" : (root.scWave === "3band" ? "#999999" : Style.waveformHighPastColor))
    }

    Repeater {
        objectName: "Library_WaveformOverview_QuickCues"
        model: 8

        WaveformOverviewQuickCueMarker {
            x: quickCuePosition * parent.width - width / 2.0
            height: availableHeight
            markerWidth: 2
            triangleScale: 0.5
            visible: waveformOverview.trackLengthValid && cueData && cueData.exists(index)
            markerColor: cueData ? cueData.quickCueColor(index) : Style.systemRed01Color

            property var cueData: trackData ? trackData.cueData : null
            property real quickCuePosition: cueData && waveformOverview.trackLengthValid
                ? cueData.quickCuePosition(index) / waveformOverview.trackLength
                : 0
        }
    }

    Repeater {
        objectName: "Library_WaveformOverview_Loops"
        model: 8

        WaveformOverviewLoop {
            x: loopInPosition * parent.width
            width: (loopOutPosition - loopInPosition) * parent.width
            height: availableHeight
            opacity: 0.5
            zebra: loopData ? loopData.isActiveOnLoad(index) : false
            loopColor: loopData ? loopData.color(index) : Style.systemRed01Color
            visible: waveformOverview.trackLengthValid

            property var loopData: trackData ? trackData.loopData : null
            property real loopInPosition: loopData && waveformOverview.trackLengthValid
                ? loopData.loopIn(index) / waveformOverview.trackLength
                : 0
            property real loopOutPosition: loopData && waveformOverview.trackLengthValid
                ? loopData.loopOut(index) / waveformOverview.trackLength
                : 0
        }
    }
}
