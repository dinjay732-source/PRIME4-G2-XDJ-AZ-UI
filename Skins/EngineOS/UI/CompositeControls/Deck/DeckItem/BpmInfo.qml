import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import EngineOS.UI.Style
import Planck

Control {
    id: bpmInfo
    objectName: "BpmInfo"

    required property int deckIndex

    readonly property BpmInfoViewInterface bpmInfoView: deckIndex > 0
        ? PlanckGUI.views.bpmInfoViewController.bpmInfoViews[deckIndex - 1]
        : null

    readonly property var deckController: PlanckGUI.deck[deckIndex - 1] || null
    readonly property bool syncEnabled: (typeof root !== "undefined" && root && root.scShadowHeadOf && typeof root.scShadowHeadOf(deckIndex).sync === "boolean" ? root.scShadowHeadOf(deckIndex).sync : (deckController && deckController.syncInfoViewController.syncEnabled))

    Layout.minimumWidth: implicitWidth
    property bool tappable: true
    readonly property var scDeckView: deckIndex > 0 && typeof PlanckGUI !== "undefined" && PlanckGUI.views && PlanckGUI.views.performanceViewController && PlanckGUI.views.performanceViewController.deckController ? PlanckGUI.views.performanceViewController.deckController.deckViews[deckIndex - 1] : null
    readonly property var scDeckData: scDeckView ? scDeckView.deckData : null
    readonly property var scLoaded: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/Track/SongLoaded".arg(deckIndex)) : null
    readonly property var scOrigBpm: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/OriginalBPM".arg(deckIndex)) : null
    readonly property var scBpm: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/CurrentBPM".arg(deckIndex)) : null
    readonly property var scAnalyzed: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/Track/SongAnalyzed".arg(deckIndex)) : null
    readonly property var scSpeed: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/SpeedState".arg(deckIndex)) : null
    readonly property var scMetaBpm: deckIndex > 0 ? Planck.getProperty("/Engine/Deck%1/Track/MetaDataBPM".arg(deckIndex)) : null
    readonly property var scBpm2: {
        const dec = typeof root !== "undefined" && root && root.scBpmDecimals === 1 ? 1 : 2
        const loaded = scDeckData && typeof scDeckData.songLoaded === "boolean"
            ? scDeckData.songLoaded
            : (scLoaded && scLoaded.translator && typeof scLoaded.translator.state === "boolean"
                ? scLoaded.translator.state
                : !!(bpmInfoView && bpmInfoView.bpmText && bpmInfoView.bpmText !== "-"))
        if (!bpmInfoView || !loaded) return null
        if (scAnalyzed && scAnalyzed.translator && scAnalyzed.translator.state
            && scBpm && scBpm.translator && scBpm.translator.unnormalized > 0)
            return dec === 1 ? null : scBpm.translator.unnormalized.toFixed(2).split(".")
        const orig = scOrigBpm && scOrigBpm.translator ? scOrigBpm.translator.unnormalized : 0
        const cur = scBpm && scBpm.translator ? scBpm.translator.unnormalized : 0
        const pitch = scDeckData && typeof scDeckData.speedState === "number"
            ? scDeckData.speedState
            : (scSpeed && scSpeed.translator
                ? (typeof scSpeed.translator.unnormalized === "number"
                    ? scSpeed.translator.unnormalized
                    : (parseFloat(scSpeed.translator.string) || 0))
                : 0)
        const metaRaw = scMetaBpm && scMetaBpm.translator && scMetaBpm.translator.string ? scMetaBpm.translator.string.trim() : ""
        const meta = metaRaw ? (parseFloat(metaRaw.replace(",", ".")) || 0) : 0
        const textRaw = bpmInfoView.bpmText && bpmInfoView.bpmText !== "-" ? (bpmInfoView.bpmText + (bpmInfoView.bpmFractionalText || "")).trim() : ""
        const textVal = textRaw ? (parseFloat(textRaw.replace(",", ".")) || 0) : 0
        const metaTol = !/[.,]/.test(metaRaw) ? 0.5001 : (/^[+-]?\d+[.,]\d$/.test(metaRaw) ? 0.0501 : 0.001)
        const synced = orig > 0
            ? (cur > 0 && Math.abs(cur - orig) >= 0.001)
            : (cur > 0 && meta > 0 && Math.abs(cur - meta) > metaTol)
        if (dec === 1 && pitch === 0 && !synced) return null
        if (orig > 0) {
            const live = synced ? cur : orig * (1 + pitch / 100)
            return Math.max(0, live).toFixed(dec).split(".")
        }
        if (cur > 0 && meta > 0) {
            const live = synced ? cur : cur * (1 + pitch / 100)
            return Math.max(0, live).toFixed(dec).split(".")
        }
        const base = (cur > 0 ? cur : 0) || (meta > 0 ? meta : 0) || (textVal > 0 ? textVal : 0)
        if (base <= 0) return null
        return Math.max(0, base * (1 + pitch / 100)).toFixed(dec).split(".")
    }
    property int layoutAlignment: Qt.AlignCenter

    font: Style.fontH0
    property font fractionTextFont: font
    property color fractionTextColor: Style.font02Color
    property int fractionTextTopPadding: 0
    property color syncColor: Style.active01Color

    contentItem: RowLayout {
        spacing: 0
        Row {
            Layout.alignment: bpmInfo.layoutAlignment
            Text {
                objectName: "Deck_Bpm"

                color: bpmInfo.syncEnabled ? bpmInfo.syncColor : Style.font02Color
                font: bpmInfo.font
                text: bpmInfo.scBpm2 ? bpmInfo.scBpm2[0] : bpmInfoView && bpmInfoView.bpmText
            }

            Text {
                objectName: "Deck_Bpm_FractionalText"

                topPadding: bpmInfo.fractionTextTopPadding
                color: bpmInfo.syncEnabled ? bpmInfo.syncColor : fractionTextColor
                font: bpmInfo.fractionTextFont
                text: bpmInfo.scBpm2 ? "." + bpmInfo.scBpm2[1] : bpmInfoView && bpmInfoView.bpmFractionalText
            }
        }
    }

    Loader {
        anchors.centerIn: parent
        width: parent.width
        height: parent.height + 32
        active: bpmInfo.tappable
        visible: active
        sourceComponent: MouseArea {
            onClicked: bpmInfoView && bpmInfoView.onBpmClicked()
        }
    }
}
