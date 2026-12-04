import QtQuick 2.0
import "../../../../Items"
import "../../../../Items/Utils"

ScrollableText {
    objectName: "Browser_TrackList_ViewDelegate_Title"
    height: parent.height / 2
    scroll: false
    text: (playedThisSession ? "▶  " : "♪  ") + displayText.display
    color: isCurrentRow ? "#00E5FF" : rowColor
    font.family: "sans-serif"
    font.pixelSize: 17
    font.weight: isCurrentRow ? Font.DemiBold : Font.Normal
    font.letterSpacing: 0.2
    textFormat: Text.PlainText

    TrackDisplayText {
        id: displayText
        filename: row.modelData.filename || ""
        title: root.scPlainTitle(row.modelData.song)
        providerName: row.streamingProviderName || ""
        forceFilename: trackList.showFileNamesOnly
    }
}
