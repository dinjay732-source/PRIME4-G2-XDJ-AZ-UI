import QtQuick

Item {
    id: vinylSleeveRoot
    anchors.left: playOrderItem.visible ? playOrderItem.right : parent.left
    width: Math.round(parent.height * 1.46)
    height: parent.height
    opacity: trackLoadPossible && trackLoadPermitted ? 1 : 0.3
    visible: !pSongEditMode.translator.state && !row.dragging && !(songEditCheck.checked && dragHandle.isDragged)

    readonly property real sleeveSize: Math.max(20, height - 4)
    readonly property real discSize: Math.max(18, sleeveSize - 2)

    // 1. Disco in vinile realistico che fuoriesce sul lato destro (interamente dentro vinylSleeveRoot.width!)
    Rectangle {
        id: peekingVinyl
        x: Math.round(vinylSleeveRoot.sleeveSize * 0.42)
        anchors.verticalCenter: parent.verticalCenter
        width: vinylSleeveRoot.discSize
        height: vinylSleeveRoot.discSize
        radius: width / 2
        color: "#07090D"
        border.color: "#64748B"
        border.width: 1
        z: 1

        // Solchi fitti e realistici del vinile
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.92; height: width; radius: width / 2; color: "transparent"; border.color: "#293242"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.84; height: width; radius: width / 2; color: "transparent"; border.color: "#161B24"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.76; height: width; radius: width / 2; color: "transparent"; border.color: "#333F54"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.68; height: width; radius: width / 2; color: "transparent"; border.color: "#1B222E"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.60; height: width; radius: width / 2; color: "transparent"; border.color: "#2B3547"; border.width: 1 }

        // Etichetta centrale del vinile con anello lucido
        Rectangle {
            anchors.centerIn: parent
            width: Math.round(parent.width * 0.44)
            height: width
            radius: width / 2
            color: "#D97706"
            border.color: "#F8FAFC"
            border.width: 1.2
        }
        // Foro centrale cromato
        Rectangle {
            anchors.centerIn: parent
            width: Math.max(4, Math.round(parent.width * 0.14))
            height: width
            radius: width / 2
            color: "#05070A"
            border.color: "#F1F5F9"
            border.width: 1
        }
    }

    // 2. Ombra netta della custodia sul vinile
    Rectangle {
        x: 5
        y: 2
        width: vinylSleeveRoot.sleeveSize
        height: vinylSleeveRoot.sleeveSize
        color: "#AA000000"
        z: 1.5
    }

    // 3. Custodia quadrata HD in primo piano (z: 2)
    Rectangle {
        id: squareSleeve
        x: 2
        y: 2
        width: vinylSleeveRoot.sleeveSize
        height: vinylSleeveRoot.sleeveSize
        color: "#0F131A"
        border.color: "#475569"
        border.width: 1
        z: 2

        Image {
            anchors.fill: parent
            anchors.margins: 1
            sourceSize.width: 256
            sourceSize.height: 256
            source: (!row.modelData.albumArt || row.modelData.albumArt === "image://streaming/") && row.streamingProviderName && root.scScope !== "tidal" && row.modelData.song ? "http://127.0.0" + encodeURIComponent(root.scPlainTitle(row.modelData.song)) + "&artist=" + encodeURIComponent(row.modelData.artist || "") : (row.modelData.albumArt ? row.modelData.albumArt : "")
            fillMode: Image.PreserveAspectCrop
            smooth: true
            mipmap: true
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
}
