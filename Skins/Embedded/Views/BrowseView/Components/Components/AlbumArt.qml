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

    // 1. Disco in vinile 12" che esce dalla fessura destra della custodia (z: 1)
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

        // Riflessi controluce a spicchio (anisotropic vinyl sheen)
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.94
            height: width
            radius: width / 2
            rotation: -28
            gradient: Gradient {
                GradientStop { position: 0.00; color: "#28FFFFFF" }
                GradientStop { position: 0.28; color: "#05FFFFFF" }
                GradientStop { position: 0.50; color: "#2EFFFFFF" }
                GradientStop { position: 0.72; color: "#05FFFFFF" }
                GradientStop { position: 1.00; color: "#26FFFFFF" }
            }
        }

        // Solchi concentrici fitti ad alto contrasto
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.91; height: width; radius: width / 2; color: "transparent"; border.color: "#333D4F"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.84; height: width; radius: width / 2; color: "transparent"; border.color: "#0D1117"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.77; height: width; radius: width / 2; color: "transparent"; border.color: "#3D495E"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.70; height: width; radius: width / 2; color: "transparent"; border.color: "#11161F"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.63; height: width; radius: width / 2; color: "transparent"; border.color: "#364154"; border.width: 1 }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.56; height: width; radius: width / 2; color: "transparent"; border.color: "#141A24"; border.width: 1 }

        // Etichetta centrale del vinile con anello lucido
        Rectangle {
            anchors.centerIn: parent
            width: Math.round(parent.width * 0.44)
            height: width
            radius: width / 2
            color: "#E11D48"
            border.color: "#F8FAFC"
            border.width: 1.2
            Rectangle {
                anchors.centerIn: parent
                width: Math.round(parent.width * 0.72)
                height: width
                radius: width / 2
                color: "transparent"
                border.color: "#55FFFFFF"
                border.width: 0.8
            }
        }
        // Foro centrale cromato
        Rectangle {
            anchors.centerIn: parent
            width: Math.max(4, Math.round(parent.width * 0.14))
            height: width
            radius: width / 2
            color: "#040609"
            border.color: "#F8FAFC"
            border.width: 1
        }
    }

    // 2. Ombra 3D proiettata dal bordo della custodia sul disco in uscita (z: 1.6)
    Rectangle {
        x: Math.round(vinylSleeveRoot.sleeveSize * 0.86)
        y: 2
        width: 11
        height: vinylSleeveRoot.sleeveSize
        z: 1.6
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#E6000000" }
            GradientStop { position: 0.45; color: "#75000000" }
            GradientStop { position: 1.0; color: "#00000000" }
        }
    }

    // 3. Custodia quadrata in cartoncino con controluce e incavo fessura destra (z: 2)
    Rectangle {
        id: squareSleeve
        x: 2
        y: 2
        width: vinylSleeveRoot.sleeveSize
        height: vinylSleeveRoot.sleeveSize
        color: "#0F131A"
        border.color: "#526075"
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

        // Riflesso controluce diagonale sulla copertina plastificata
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            gradient: Gradient {
                GradientStop { position: 0.00; color: "#38FFFFFF" }
                GradientStop { position: 0.30; color: "#10FFFFFF" }
                GradientStop { position: 0.65; color: "#00000000" }
                GradientStop { position: 1.00; color: "#45000000" }
            }
        }

        // Bordo controluce superiore e sinistro (rim light)
        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#66FFFFFF" }
        Rectangle { x: 1; y: 1; width: 1; height: parent.height - 2; color: "#4DFFFFFF" }

        // Sottile ombra interna sulla fessura destra della copertina (apertura della busta)
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 1
            width: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 1.0; color: "#99000000" }
            }
        }
    }
}
