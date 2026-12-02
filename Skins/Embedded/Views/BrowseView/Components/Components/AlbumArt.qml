import QtQuick 2.0

Item {
    id: vinylSleeveRoot
    anchors.left: playOrderItem.visible ? playOrderItem.right : parent.left
    width: Math.round(parent.height * 1.46)
    height: parent.height
    opacity: trackLoadPossible && trackLoadPermitted ? 1 : 0.3
    visible: !pSongEditMode.translator.state && !row.dragging && !(songEditCheck.checked && dragHandle.isDragged)

    readonly property real sleeveSize: Math.max(20, height - 4)
    readonly property real discSize: Math.max(18, sleeveSize - 2)

    // 1. Disco in vinile 12" dietro la copertina
    Rectangle {
        x: Math.round(vinylSleeveRoot.sleeveSize * 0.42)
        anchors.verticalCenter: parent.verticalCenter
        width: vinylSleeveRoot.discSize
        height: vinylSleeveRoot.discSize
        radius: width / 2
        color: "#07090D"
        border.color: "#7A869A"
        border.width: 1

        Rectangle { anchors.centerIn: parent; width: parent.width * 0.90; height: width; radius: width / 2; color: "transparent"; border.color: "#384459"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.78; height: width; radius: width / 2; color: "transparent"; border.color: "#1B222E"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.66; height: width; radius: width / 2; color: "transparent"; border.color: "#435169"; border.width: 1 }

        Rectangle {
            anchors.centerIn: parent
            width: Math.round(parent.width * 0.44); height: width; radius: width / 2
            color: "#D97706"; border.color: "#F8FAFC"; border.width: 1.2
        }
        Rectangle {
            anchors.centerIn: parent
            width: Math.max(4, Math.round(parent.width * 0.14)); height: width; radius: width / 2
            color: "#05070A"; border.color: "#F1F5F9"; border.width: 1
        }
    }

    // 2. Copertina diretta in primo piano (100% compatibile con layer.enabled FBO!)
    Image {
        x: 2; y: 2
        width: vinylSleeveRoot.sleeveSize
        height: vinylSleeveRoot.sleeveSize
        sourceSize.width: vinylSleeveRoot.sleeveSize
        sourceSize.height: vinylSleeveRoot.sleeveSize
        source: (!row.modelData.albumArt || row.modelData.albumArt === "image://streaming/") && row.streamingProviderName && root.scScope !== "tidal" && row.modelData.song ? "http://127.0.0" + encodeURIComponent(root.scPlainTitle(row.modelData.song)) + "&artist=" + encodeURIComponent(row.modelData.artist || "") : (row.modelData.albumArt ? row.modelData.albumArt : "")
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
    }
}
