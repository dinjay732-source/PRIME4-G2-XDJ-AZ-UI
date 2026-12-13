import QtQuick 2.0
import EngineOS.UI.Style 1.0

Text {
    horizontalAlignment: Text.AlignRight
    text: row.modelData.bpm || root.scPreview(row.modelData.providerName)[1]
    color: playedThisSession || !trackLoadPossible || !trackLoadPermitted ? rowColor : "#FFFFFF"
    font.weight: Font.DemiBold
    visible: !trackList.isFileSystemList
    textFormat: Text.PlainText
}
