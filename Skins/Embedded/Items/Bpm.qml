import QtQuick 2.0
import StateMap 1.0
import airQuick 1.0

import EngineOS.UI.Style 1.0

Text {
    id: bpm
    objectName: "Deck_Bpm"

    property int deckIndex
    property bool deckLoaded: false
    property string bpmPropertyName: "CurrentBPM"

    property string emptyIntegral: "-"
    property string emptyFraction: ""
    property string fractionSeparator: ""
    property int decimalPlaces: 1

    property alias fractionColor: fractionText.color
    readonly property real displayWidth: implicitWidth + fractionText.implicitWidth
    property bool externalBpm: false
    readonly property var scDeckView: deckIndex > 0 && typeof PlanckGUI !== "undefined" && PlanckGUI.views && PlanckGUI.views.performanceViewController && PlanckGUI.views.performanceViewController.deckController ? PlanckGUI.views.performanceViewController.deckController.deckViews[deckIndex - 1] : null
    readonly property var scDeckData: scDeckView ? scDeckView.deckData : null
    readonly property var scOrigBpm: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/OriginalBPM".arg(deckIndex)) : null
    readonly property var scSpeed: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/SpeedState".arg(deckIndex)) : null
    readonly property real scPitch: {
        if (bpmPropertyName !== "CurrentBPM") return 0
        if (scDeckData && typeof scDeckData.speedState === "number") return scDeckData.speedState
        if (scSpeed && scSpeed.translator) {
            if (typeof scSpeed.translator.unnormalized === "number") return scSpeed.translator.unnormalized
            return parseFloat(scSpeed.translator.string) || 0
        }
        return 0
    }
    property bool animateWhenUnanalysed: true

    font: currentBPMFont.font
    color: deckLoaded && songAnalyzed ? Style.font02Color : Style.font01Color

    SequentialAnimation {
        running: deckLoaded && !songAnalyzed && animateWhenUnanalysed
        loops: Animation.Infinite

        ColorAnimation {
            target: bpm
            property: "color"
            to: Style.font02Color
            duration: 1000
        }

        ColorAnimation {
            target: bpm
            property: "color"
            to: Style.font01Color
            duration: 1000
        }
    }

    text: deckLoaded && currentBPMSplitValid ? currentBPMSplit[0] + fractionSeparator : emptyIntegral
    textFormat: Text.StyledText
    horizontalAlignment: deckLoaded ? Text.AlignRight : Text.AlignHCenter
    verticalAlignment: Text.AlignBottom

    readonly property QObjProperty pMetaDataBPM: Planck.getProperty("/Engine/Deck%1/Track/MetaDataBPM".arg(deckIndex))
    readonly property string metaDataBpm: pMetaDataBPM && pMetaDataBPM.translator ? pMetaDataBPM.translator.string : ""
    readonly property bool hasMetaDataBpm: metaDataBpm

    readonly property QObjProperty pCurrentBPM: Planck.getProperty(`/Engine/Deck${deckIndex}/${bpmPropertyName}`)

    property real bpmValue: pCurrentBPM && pCurrentBPM.translator ? pCurrentBPM.translator.unnormalized : 0

    readonly property bool currentBPMSplitValid: currentBPMSplit.length === 2 // songAnalyzed || hasMetaDataBpm
    readonly property var currentBPMSplit: {
        if (songAnalyzed) {
            return bpmValue.toFixed(bpm.decimalPlaces).split(".")
        } else {
            if (externalBpm) return []
            const orig = scOrigBpm && scOrigBpm.translator ? scOrigBpm.translator.unnormalized : 0
            const metaRaw = hasMetaDataBpm ? metaDataBpm.trim() : ""
            const meta = metaRaw ? (parseFloat(metaRaw.replace(",", ".")) || 0) : 0
            if (orig > 0) {
                const live = bpmValue > 0 && Math.abs(bpmValue - orig) >= 0.001 ? bpmValue : orig * (1 + scPitch / 100)
                return Math.max(0, live).toFixed(bpm.decimalPlaces).split(".")
            }
            const metaTol = !/[.,]/.test(metaRaw) ? 0.5001 : (/^[+-]?\d+[.,]\d$/.test(metaRaw) ? 0.0501 : 0.001)
            if (bpmValue > 0 && meta > 0) {
                const live = Math.abs(bpmValue - meta) <= metaTol ? bpmValue * (1 + scPitch / 100) : bpmValue
                return Math.max(0, live).toFixed(bpm.decimalPlaces).split(".")
            }
            const base = (bpmValue > 0 ? bpmValue : 0) || (meta > 0 ? meta : 0)
            if (base > 0)
                return Math.max(0, base * (1 + scPitch / 100)).toFixed(bpm.decimalPlaces).split(".")
            return []
        }
    }

    property QObjProperty pSongAnalyzed: Planck.getProperty("/Engine/Deck%1/Track/SongAnalyzed".arg(deckIndex))
    property bool songAnalyzed: pSongAnalyzed && pSongAnalyzed.translator ? pSongAnalyzed.translator.state : false

    property AIRFont currentBPMFont: AIRFont {
        pointSizeF: 57
        family: bpm.deckLoaded ? root.robotoRegularFontLoader.name : root.robotoLightFontLoader.name
    }

    property real fractionalBottomMargin: 3
    property real fractionalLeftMargin: 0
    property alias fractionalBpmFontSize: fractionalBPMFont.pointSizeF
    property alias fractionFont: fractionText.font
    AIRFont {
        id: fractionalBPMFont
        pointSizeF: 50
        family: bpm.deckLoaded ? root.robotoRegularFontLoader.name : root.robotoLightFontLoader.name
    }

    Text {
        id: fractionText
        objectName: "Deck_Bpm_FractionalText"
        anchors {
            left: parent.right
            leftMargin: parent.fractionalLeftMargin
            bottom: parent.bottom
            bottomMargin: parent.fractionalBottomMargin
        }
        text: parent.deckLoaded && currentBPMSplitValid
            ? currentBPMSplit[1].padEnd(bpm.decimalPlaces, "0")
            : bpm.emptyFraction
        textFormat: parent.textFormat
        horizontalAlignment: parent.horizontalAlignment
        color: Style.font01Color
        font: fractionalBPMFont.font
        visible: parent.deckLoaded || bpm.emptyFraction
    }
}
