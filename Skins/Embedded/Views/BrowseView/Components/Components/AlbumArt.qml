import QtQuick 2.0

Image {
    anchors.left: playOrderItem.visible ? playOrderItem.right : parent.left
    width: parent.height
    height: parent.height
    sourceSize.width: parent.height
    sourceSize.height: parent.height
    source: (!row.modelData.albumArt || row.modelData.albumArt === "image://streaming/") && row.streamingProviderName && root.scScope !== "tidal" && row.modelData.song ? "http://127.0.0.1:8080/v1/enginex/art?song=" + encodeURIComponent(root.scPlainTitle(row.modelData.song)) + "&artist=" + encodeURIComponent(row.modelData.artist || "") : (row.modelData.albumArt ? row.modelData.albumArt : "")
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
