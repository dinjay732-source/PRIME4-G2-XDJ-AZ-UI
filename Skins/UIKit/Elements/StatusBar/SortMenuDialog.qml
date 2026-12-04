import QtQuick

import "../../../Embedded/Items"

SlideDialog {
    id: sortMenuDialog
    anchors.fill: parent

    property var sortViewModel

    property real rowHeight
    property real rowWidth
    property real menuSpacing

    bodyMargins: menuSpacing
    slideFromLeft: false

    body: Item {
        id: frame
        width: sortMenuDialog.rowWidth
        implicitHeight: childrenRect.height
        height: implicitHeight > 0 ? implicitHeight : 500

        Grid {
            id: grid
            anchors.right: parent.right
            width: parent.width - menuSpacing

            columns: 2
            spacing: menuSpacing

            Repeater {
                id: buttons
                objectName: "SortMenuRepeater"
                model: sortMenuDialog.sortViewModel ? sortMenuDialog.sortViewModel.categories : []

                UnderlinedButton {
                    id: cell
                    objectName: `SortMenu_Button_${modelData.field}`
                    width: (grid.width - grid.spacing) / 2
                    height: rowHeight
                    text: modelData.label
                    active: sortMenuDialog.sortViewModel &&
                        modelData.field === sortMenuDialog.sortViewModel.currentField

                    onClicked: {
                        const cc = Planck.librarianController.currentCollectionController
                        if (cc && cc.isCurrentCollectionStreaming) {
                            try {
                                var scReq = new XMLHttpRequest()
                                scReq.open("POST", "http://127.0.0.1:8080/v1/enginex/ui", true)
                                scReq.setRequestHeader("Content-Type", "application/json")
                                scReq.send(JSON.stringify({
                                    "streamSortRole": modelData.field === "playOrder" ? "default" : modelData.field
                                }))
                            } catch (e) {}
                        }
                        if (sortMenuDialog.sortViewModel) {
                            sortMenuDialog.sortViewModel.selectField(modelData.field)
                        }
                        onScreen = false
                    }
                }
            }
        }
    }
}
