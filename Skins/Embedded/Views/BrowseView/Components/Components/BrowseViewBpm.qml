import QtQuick 2.0
import EngineOS.UI.Style 1.0

Text {
    horizontalAlignment: Text.AlignRight
    text: row.modelData.bpm || root.scPreview(row.modelData.providerName)
    color: !trackLoadPossible || !trackLoadPermitted ? rowColor
         : isCurrentRow ? "#00E5FF"
         : playedThisSession ? "#00E676"
         : "#FFFFFF"
    font.family: "sans-serif"
    font.pixelSize: 17
    font.weight: isCurrentRow || playedThisSession ? Font.DemiBold : Font.Normal
    visible: !trackList.isFileSystemList
    textFormat: Text.PlainText
}
