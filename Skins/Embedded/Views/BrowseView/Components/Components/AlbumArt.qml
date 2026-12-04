import QtQuick 2.0

Image {
    id: albumArtImg
    anchors.left: playOrderItem.visible ? playOrderItem.right : parent.left
    anchors.leftMargin: row.state.indexOf("Compact") >= 0 ? 152 : 0
    width: parent.height
    height: parent.height
    sourceSize.width: parent.height
    sourceSize.height: parent.height
    property string deezerFallbackUrl: ""
    property string lastQueriedSong: ""
    readonly property string trackSong: (row.modelData && row.modelData.song) ? root.scPlainTitle(row.modelData.song) : ""
    readonly property string trackArtist: (row.modelData && row.modelData.artist) ? String(row.modelData.artist) : ""
    readonly property string baseArtUrl: (!row.modelData.albumArt || String(row.modelData.albumArt).indexOf("image://streaming/") === 0) && trackSong !== "" ? root.scRowArt(trackSong, trackArtist, root.scArtMissGen) : (row.modelData.albumArt ? row.modelData.albumArt : "")
    onTrackSongChanged: {
        deezerFallbackUrl = ""
        lastQueriedSong = ""
        if (root.scScope === "spotify" || String(row.modelData.albumArt).indexOf("image://streaming/") === 0) {
            fetchDeezerCover()
        }
    }
    source: deezerFallbackUrl !== "" ? deezerFallbackUrl : baseArtUrl
    function fetchDeezerCover() {
        var key = trackSong + "|" + trackArtist
        if (trackSong === "" || lastQueriedSong === key) return
        lastQueriedSong = key
        var q = trackSong + " " + trackArtist
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === 4 && xhr.status === 200) {
                try {
                    var res = JSON.parse(xhr.responseText)
                    if (res && res.data && res.data.length > 0 && res.data[0].album && res.data[0].album.cover_medium) {
                        albumArtImg.deezerFallbackUrl = String(res.data[0].album.cover_medium).replace("https://", "http://")
                    }
                } catch (e) {}
            }
        }
        xhr.open("GET", "http://deezer.com" + encodeURIComponent(q.trim()) + "&limit=1")
        xhr.send()
    }
    onStatusChanged: {
        root.scRowArtSeen(source, status === Image.Error)
        if ((status === Image.Error || status === Image.Null) && deezerFallbackUrl === "") {
            fetchDeezerCover()
        }
    }
    Component.onCompleted: {
        root.scRowArtCheck()
        if (root.scScope === "spotify" || String(row.modelData.albumArt).indexOf("image://streaming/") === 0) {
            fetchDeezerCover()
        }
    }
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
