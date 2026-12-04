import QtQuick 2.0

Image {
    anchors.left: playOrderItem.visible ? playOrderItem.right : parent.left
    anchors.leftMargin: (hasValidData && !row.isButton && !row.isLabel && trackList.showOverView) ? 156 : 0
    width: parent.height
    height: parent.height
    sourceSize.width: parent.height
    sourceSize.height: parent.height
    source: (!row.modelData.albumArt || row.modelData.albumArt === "image://streaming/") && row.streamingProviderName && root.scScope !== "tidal" && row.modelData.song ? root.scRowArt(root.scPlainTitle(row.modelData.song), row.modelData.artist || "", root.scArtMissGen) : (row.modelData.albumArt ? row.modelData.albumArt : "")
    onStatusChanged: root.scRowArtSeen(source, status === Image.Error)
    Component.onCompleted: root.scRowArtCheck()
    fillMode: Image.PreserveAspectCrop
    smooth: true
    asynchronous: true
    Image {
        objectName: "albumArt_placeholder"
        anchors.fill: parent
        source: "qrc:/AlbumArtPlaceholder.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        visible: !!parent && parent.status !== Image.Ready && String(parent.source) !== ""
    }
    opacity: trackLoadPossible && trackLoadPermitted ? 1 : 0.3
    visible: !pSongEditMode.translator.state && !row.dragging && !(songEditCheck.checked && dragHandle.isDragged)
}
