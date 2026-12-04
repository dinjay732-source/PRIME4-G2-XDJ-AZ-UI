import QtQuick 2.0

Text {
    text: row.modelData.key || root.scPreview(row.modelData.providerName)[2] || ""
    color: trackListView.colorizeKey && !isCurrentRow && trackLoadPossible && trackLoadPermitted
        ? root.getColorForKey(text, rowColor)
        : rowColor
    visible: !trackList.isFileSystemList
    textFormat: Text.PlainText
}
