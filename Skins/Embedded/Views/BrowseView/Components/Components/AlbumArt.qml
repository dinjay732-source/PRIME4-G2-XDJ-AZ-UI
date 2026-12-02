import QtQuick

Item {
    id: vinylSleeveRoot
    anchors.left: playOrderItem.visible ? playOrderItem.right : parent.left
    width: Math.round(parent.height * 1.48)
    height: parent.height
    opacity: trackLoadPossible && trackLoadPermitted ? 1 : 0.3
    visible: !pSongEditMode.translator.state && !row.dragging && !(songEditCheck.checked && dragHandle.isDragged)

    readonly property real sleeveSize: Math.max(20, height - 4)
    readonly property real discSize: Math.max(18, sleeveSize - 2)

    // 1. Disco in vinile 12" in controluce che esce sul lato destro (z: 1)
    Rectangle {
        id: peekingVinyl
        x: Math.round(vinylSleeveRoot.sleeveSize * 0.44)
        anchors.verticalCenter: parent.verticalCenter
        width: vinylSleeveRoot.discSize
        height: vinylSleeveRoot.discSize
        radius: width / 2
        color: "#06080C"
        border.color: "#7A869A"
        border.width: 1
        z: 1

        // Riflessi controluce a spicchio sul vinile
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.94; height: width; radius: width / 2; rotation: -28
            gradient: Gradient {
                GradientStop { position: 0.00; color: "#2CFFFFFF" }
                GradientStop { position: 0.30; color: "#06FFFFFF" }
                GradientStop { position: 0.50; color: "#32FFFFFF" }
                GradientStop { position: 0.70; color: "#06FFFFFF" }
                GradientStop { position: 1.00; color: "#28FFFFFF" }
            }
        }

        // Solchi concentrici ad alto contrasto
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.90; height: width; radius: width / 2; color: "transparent"; border.color: "#384459"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.81; height: width; radius: width / 2; color: "transparent"; border.color: "#111620"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.72; height: width; radius: width / 2; color: "transparent"; border.color: "#435169"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.63; height: width; radius: width / 2; color: "transparent"; border.color: "#141A26"; border.width: 1 }

        // Etichetta centrale + foro cromato
        Rectangle {
            anchors.centerIn: parent
            width: Math.round(parent.width * 0.44); height: width; radius: width / 2
            color: "#E11D48"; border.color: "#F8FAFC"; border.width: 1.2
        }
        Rectangle {
            anchors.centerIn: parent
            width: Math.max(4, Math.round(parent.width * 0.14)); height: width; radius: width / 2
            color: "#040609"; border.color: "#F8FAFC"; border.width: 1
        }
    }

    // 2. Ombra 3D della custodia sul vinile che esce (z: 1.5)
    Rectangle {
        x: Math.round(vinylSleeveRoot.sleeveSize * 0.88)
        y: 2; width: 9; height: vinylSleeveRoot.sleeveSize; z: 1.5
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#D9000000" }
            GradientStop { position: 1.0; color: "#00000000" }
        }
    }

    // 3. Custodia quadrata con copertina HD nitida + riflesso controluce sui bordi (z: 2)
    Rectangle {
        id: squareSleeve
        x: 2; y: 2
        width: vinylSleeveRoot.sleeveSize
        height: vinylSleeveRoot.sleeveSize
        color: "#141923"
        border.color: "#64748B"
        border.width: 1
        z: 2

        Image {
            x: 1; y: 1
            width: vinylSleeveRoot.sleeveSize - 2
            height: vinylSleeveRoot.sleeveSize - 2
            sourceSize.width: 192
            sourceSize.height: 192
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

        // Bordo controluce luminoso (rim light) senza coprire la copertina
        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#88FFFFFF" }
        Rectangle { x: 1; y: 1; width: 1; height: parent.height - 2; color: "#66FFFFFF" }
    }
}
