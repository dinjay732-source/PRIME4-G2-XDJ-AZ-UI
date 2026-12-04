import QtQuick 2.0
import "../../../../Items"
import "../../../../Items/Utils"

ScrollableText {
    objectName: "Browser_TrackList_ViewDelegate_Title"
    height: parent.height / 2
    scroll: false
    text: displayText.display
    color: rowColor
    textFormat: Text.PlainText

    TrackDisplayText {
        id: displayText

        filename: row.modelData.filename || ""
        title: root.scPlainTitle(row.modelData.song)
        providerName: row.streamingProviderName || ""
        forceFilename: trackList.showFileNamesOnly
    }
}
