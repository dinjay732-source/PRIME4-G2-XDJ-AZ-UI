import QtQuick 2.0
import EngineOS.UI.Style 1.0
import Planck 1.0
import "../../../../Items"

Item {
    objectName: "sortRole_tracklist"
    property alias font: sortRoleTextItem.font

    readonly property bool inBrowseView: Planck.getProperty("/GUI/ShowBrowseView").translator.state
    readonly property var rolesToShow: ["year", "dateImported", "genre", "comment"]
    readonly property string role: trackList.sortRole
    readonly property string displayData: {
        switch (role) {
            case "year":
                row.modelData.year || ""
                break
            case "dateImported":
                row.modelData.dateImported || ""
                break
            case "genre":
                row.modelData.genre || ""
                break
            case "comment":
                row.modelData.comment || ""
                break
            default:
                ""
                break
        }
    }

    visible: inBrowseView &&
        currentCollection !== CollectionNamePreparelist &&
        rolesToShow.indexOf(role) !== -1 &&
        !(songEditCheck.checked && dragHandle.isDragged) &&
        !row.isDownloading &&
        !row.isPreparingDownload &&
        !row.isRenderingStems

    ScrollableText {
        id: sortRoleTextItem
        anchors.fill: parent
        horizontalAlignment: Text.AlignRight
        text: root.scDualColumn && (row.modelData.bpm || "") !== "" ? ((row.modelData.bpm || "") + (parent.displayData ? " · " + parent.displayData : "")) : parent.displayData
        scroll: songTextItem.scroll
        color: playedThisSession || !trackLoadPossible || !trackLoadPermitted ? rowColor : Style.font01Color
    }
}
