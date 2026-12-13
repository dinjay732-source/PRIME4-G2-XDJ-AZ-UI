import QtQuick 2.0
import Planck 1.0
import EngineOS.UI.Style 1.0

Text {
    id: azBpmText
    horizontalAlignment: Text.AlignRight
    rightPadding: 8
    font.pixelSize: 21
    font.weight: Font.Bold
    visible: !trackList.isFileSystemList
    textFormat: Text.PlainText

    readonly property string rawBpmStr: String(row.modelData.bpm || root.scPreview(row.modelData.providerName)[1] || "").trim()
    readonly property real trackBpmVal: parseFloat(rawBpmStr) || 0
    readonly property var pMasterTempo: Planck.getProperty("/Engine/Master/MasterTempo")
    readonly property real masterBpmVal: (pMasterTempo && pMasterTempo.translator) ? (pMasterTempo.translator.unnormalized || 0) : 0
    readonly property bool isBpmCompatible: trackBpmVal > 0 && masterBpmVal > 0 && (Math.abs(trackBpmVal - masterBpmVal) / masterBpmVal <= 0.06)

    text: trackBpmVal > 0 ? trackBpmVal.toFixed(1) : rawBpmStr

    color: {
        if (!trackLoadPossible || !trackLoadPermitted) return rowColor
        if (isCurrentRow) return isBpmCompatible ? "#00E5FF" : "#FFFFFF"
        if (isBpmCompatible || playedThisSession) return "#00E676"
        return "#FFFFFF"
    }
}
