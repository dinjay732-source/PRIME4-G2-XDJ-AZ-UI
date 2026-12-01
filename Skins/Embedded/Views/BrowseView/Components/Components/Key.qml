import QtQuick 2.0

Item {
    id: keyCell
    visible: !trackList.isFileSystemList
    readonly property string keyStr: row.modelData.key || root.scPreview(row.modelData.providerName)[2] || ""
    readonly property color keyHarmonicColor: trackLoadPossible && trackLoadPermitted
        ? root.getColorForKey(keyStr, rowColor)
        : rowColor
    readonly property bool isHighlightedKey: keyStr !== "" && keyHarmonicColor !== rowColor

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        anchors.leftMargin: 2
        anchors.rightMargin: 2
        radius: 2
        color: keyCell.isHighlightedKey ? "#00D65B" : "transparent"
        visible: keyCell.keyStr !== ""

        Text {
            anchors.centerIn: parent
            text: keyCell.keyStr
            color: keyCell.isHighlightedKey ? "#000000" : "#E2E8F0"
            font.family: "sans-serif"
            font.pixelSize: 17
            font.weight: keyCell.isHighlightedKey ? Font.Bold : Font.Normal
            textFormat: Text.PlainText
        }
    }
}
