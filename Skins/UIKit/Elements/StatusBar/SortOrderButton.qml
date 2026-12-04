import QtQuick
import Planck
import UIKit.Compounds
import UIKit.Style
import UIKit.Icons as Icons

StatusBarButton {
    objectName: "StatusBar_SortOrderButton"

    readonly property LibraryViewModelInterface libraryViewModel: PlanckGUI.views.libraryViewModel
    readonly property var sortViewModel: libraryViewModel ? libraryViewModel.sortViewModel : null

    iconSize: 48

    dividerVisible: true
    dividerHeight: statusBar.height / 2

    iconItem: Icons.SortOrder {
        rotation: sortViewModel && sortViewModel.isAscending ? 180 : 0
        Behavior on rotation {
            RotationAnimation {
                duration: Style.animationDuration
                direction: RotationAnimation.Clockwise
                easing.type: Easing.OutQuad
            }
        }
    }

    onClicked: {
        if (sortViewModel) {
            const cc = Planck.librarianController.currentCollectionController
            if (cc && cc.isCurrentCollectionStreaming) {
                var willBeAsc = !sortViewModel.isAscending
                try {
                    var scReq = new XMLHttpRequest()
                    scReq.open("POST", "http://127.0.0.1:8080/v1/enginex/ui", true)
                    scReq.setRequestHeader("Content-Type", "application/json")
                    scReq.send(JSON.stringify({
                        "streamSortOrder": willBeAsc ? "asc" : "desc"
                    }))
                } catch (e) {}
            }
            sortViewModel.toggleOrder()
        }
    }
}
