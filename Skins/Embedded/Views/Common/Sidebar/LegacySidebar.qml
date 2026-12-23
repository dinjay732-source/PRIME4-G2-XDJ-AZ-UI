import QtQuick 2.5
import QtQuick.Layouts 1.15
import StateMap 1.0
import Planck 1.0
import Embedded
import EngineOS.UI.Style 1.0

FocusScope {
    id: sidebar
    objectName: "Sidebar"
    readonly property QObjProperty pShowBrowseView: Planck.getProperty("/GUI/ShowBrowseView")
    readonly property QObjProperty pRecordingView: Planck.getProperty("/GUI/RecordingView")
    readonly property bool isRecordingActive: Planck.recordingViewController && Planck.recordingViewController.state === RecordingViewStateController.Recording
    readonly property QObjProperty pCollections: Planck.getProperty("/Client/Librarian/Collections")
    readonly property QObjProperty pSidebarCollections: Planck.getProperty("/Client/Librarian/SidebarCollections")
    readonly property string collections: pCollections && pCollections.translator ? pCollections.translator.string : ""
    readonly property int buttonHeight: 80
    property string azActiveTab: "TRACK"
    width: buttonHeight
    height: 100
    Rectangle { anchors.fill: parent; color: "#18181A" }
    function selectAzItem(id) {
        azActiveTab = id
        if (id === "SOURCE") { PlanckGUI.views.sourceScreenView.onQuickSourceButtonClicked(); return }
        if (id === "REC") { if (sidebar.pRecordingView && sidebar.pRecordingView.translator) sidebar.pRecordingView.translator.state = true; return }
        if (sidebar.pShowBrowseView && sidebar.pShowBrowseView.translator && !sidebar.pShowBrowseView.translator.state) sidebar.pShowBrowseView.translator.state = true
        if (!pCollections || !pCollections.translator) return
        const avail = (pSidebarCollections && pSidebarCollections.translator && pSidebarCollections.translator.strings) ? pSidebarCollections.translator.strings : []
        const hasStreamPl = avail.indexOf(CollectionNameStreamingPlaylists) >= 0 || sidebar.collections.indexOf("Streaming") >= 0 || Planck.librarianController.streamingInterfaceController.selectedProviderName !== ""
        const hasStreamSearch = avail.indexOf(CollectionNameStreamingSearch) >= 0 || hasStreamPl
        const hasStreamFiles = avail.indexOf(CollectionNameStreamingFiles) >= 0 || hasStreamPl
        if (id === "PLAYLIST") pCollections.translator.string = hasStreamPl ? CollectionNameStreamingPlaylists : CollectionNameCraylist
        else if (id === "MATCHING") pCollections.translator.string = CollectionNamePreparelist
        else if (id === "FOLDER") pCollections.translator.string = hasStreamFiles ? CollectionNameStreamingFiles : CollectionNameFiles
        else if (id === "HISTORY") pCollections.translator.string = CollectionNameHistory
        else pCollections.translator.string = hasStreamSearch ? CollectionNameStreamingSearch : CollectionNameSearch
    }
    ColumnLayout {
        anchors.fill: parent; spacing: 1
        Repeater {
            model: ["SOURCE", "ARTIST", "ALBUM", "TRACK", "KEY", "PLAYLIST", "HISTORY", "MATCHING", "FOLDER", "REC"]
            delegate: Rectangle {
                id: btn
                readonly property string itemId: modelData
                readonly property bool isSel: itemId === "PLAYLIST" ? (sidebar.collections === CollectionNameCraylist || sidebar.collections === CollectionNameStreamingPlaylists) : itemId === "MATCHING" ? sidebar.collections === CollectionNamePreparelist : itemId === "FOLDER" ? (sidebar.collections === CollectionNameFiles || sidebar.collections === CollectionNameStreamingFiles) : itemId === "HISTORY" ? sidebar.collections === CollectionNameHistory : itemId === "REC" ? sidebar.azActiveTab === "REC" : ((sidebar.collections === CollectionNameSearch || sidebar.collections === CollectionNameStreamingSearch || sidebar.collections === "") && sidebar.azActiveTab === itemId)
                Layout.fillWidth: true; Layout.fillHeight: true
                color: isSel ? "#686A75" : (ma.pressed ? "#4A4A4E" : "#323234")
                Item {
                    anchors.horizontalCenter: parent.horizontalCenter; y: Math.max(4, (parent.height - 44) / 2); width: 28; height: 24
                    Image {
                        anchors.centerIn: parent
                        width: 24; height: 24
                        fillMode: Image.PreserveAspectFit
                        visible: btn.itemId === "SOURCE"
                        readonly property string u: PlanckGUI.views.sourceScreenView.iconUrl
                        source: u.indexOf("TIDAL") >= 0 && typeof root !== "undefined" && root.scScope ? root.scIcon(root.scScope) : u
                    }
                    Item { anchors.fill: parent; visible: btn.itemId === "ARTIST"; Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 1; width: 11; height: 11; radius: 6; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.6 } Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: 20; height: 10; radius: 5; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.6 } }
                    Rectangle { anchors.centerIn: parent; width: 22; height: 20; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.5; visible: btn.itemId === "ALBUM"; Rectangle { x: 4; y: 0; width: 1.5; height: 20; color: "#B4B6BE" } Rectangle { x: 8; y: 4; width: 11; height: 11; radius: 6; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.5 } Rectangle { x: 12; y: 8; width: 3; height: 3; radius: 2; color: "#B4B6BE" } }
                    Text { anchors.centerIn: parent; visible: btn.itemId === "TRACK"; text: "♪"; color: btn.isSel ? "#D8DAE2" : "#B4B6BE"; font.pixelSize: 22; font.bold: true }
                    Rectangle { anchors.centerIn: parent; width: 22; height: 18; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.5; visible: btn.itemId === "KEY"; Text { anchors.centerIn: parent; text: "b#"; color: "#B4B6BE"; font.family: "sans-serif"; font.pixelSize: 11; font.bold: true } }
                    Rectangle { anchors.centerIn: parent; width: 22; height: 19; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.5; visible: btn.itemId === "PLAYLIST"; Column { anchors.centerIn: parent; spacing: 3; Repeater { model: 3; Row { spacing: 2; Rectangle { width: 2; height: 2; color: "#B4B6BE" } Rectangle { width: 11; height: 1.5; color: "#B4B6BE" } } } } }
                    Item { anchors.fill: parent; visible: btn.itemId === "HISTORY"; Rectangle { x: 3; y: 2; width: 20; height: 17; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.5 } Column { x: 6; y: 5; spacing: 2.5; Repeater { model: 3; Rectangle { width: 9; height: 1.5; color: "#B4B6BE" } } } Rectangle { x: 15; y: 11; width: 10; height: 10; radius: 5; color: btn.color; border.color: "#B4B6BE"; border.width: 1.5 } }
                    Item { anchors.fill: parent; visible: btn.itemId === "MATCHING"; Rectangle { x: 4; y: 5; width: 13; height: 13; radius: 7; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.6 } Rectangle { x: 11; y: 5; width: 13; height: 13; radius: 7; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.6 } }
                    Item { anchors.fill: parent; visible: btn.itemId === "FOLDER"; Rectangle { x: 3; y: 3; width: 9; height: 4; color: "transparent"; border.color: "#B4B6BE"; border.width: 1.5 } Rectangle { x: 3; y: 6; width: 22; height: 14; color: btn.color; border.color: "#B4B6BE"; border.width: 1.5 } }
                    Rectangle { anchors.centerIn: parent; width: 20; height: 20; radius: 10; color: "transparent"; border.color: sidebar.isRecordingActive ? "#FF3B30" : "#FFFFFF"; border.width: 1.8; visible: btn.itemId === "REC"; Rectangle { anchors.centerIn: parent; width: 10; height: 10; radius: 5; color: sidebar.isRecordingActive ? "#FF3B30" : "#FFFFFF" } }
                }
                Text { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: Math.max(4, (parent.height - 44) / 2); text: btn.itemId; color: (btn.itemId === "REC" && sidebar.isRecordingActive) ? "#FF3B30" : "#FFFFFF"; font.family: "sans-serif"; font.pixelSize: 10 }
                MouseArea { id: ma; anchors.fill: parent; onClicked: { sidebar.forceActiveFocus(); sidebar.selectAzItem(btn.itemId) } }
            }
        }
        Rectangle {
            id: togglePlaylistTreeButton
            objectName: "togglePlaylistTreeButton"
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            readonly property var pBeh: Planck.getProperty("/Client/Preferences/Profile/Application/CollectionBrowseBehavior")
            readonly property bool keepOpen: pBeh && pBeh.translator ? (pBeh.translator.index === 0 || String(pBeh.translator.string).toLowerCase() === "preview") : true
            color: toggleTreeMa.pressed ? "#4A4A4E" : "#262629"
            Row {
                anchors.centerIn: parent
                spacing: 4
                Rectangle {
                    width: 16; height: 14; radius: 2; color: "transparent"; border.color: togglePlaylistTreeButton.keepOpen ? "#00C3E3" : "#B4B6BE"; border.width: 1.5
                    Rectangle { x: 0; y: 0; width: togglePlaylistTreeButton.keepOpen ? 6 : 2; height: 14; color: togglePlaylistTreeButton.keepOpen ? "#00C3E3" : "#B4B6BE" }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: togglePlaylistTreeButton.keepOpen ? "◀" : "▶"
                    color: togglePlaylistTreeButton.keepOpen ? "#00C3E3" : "#B4B6BE"
                    font.pixelSize: 10
                }
            }
            MouseArea {
                id: toggleTreeMa
                anchors.fill: parent
                onClicked: {
                    sidebar.forceActiveFocus()
                    if (togglePlaylistTreeButton.pBeh && togglePlaylistTreeButton.pBeh.translator) {
                        togglePlaylistTreeButton.pBeh.translator.index = togglePlaylistTreeButton.keepOpen ? 1 : 0
                    }
                    if (PlanckGUI.views.browseViewController) {
                        PlanckGUI.views.browseViewController.showExtendedTrackList = !togglePlaylistTreeButton.keepOpen
                    }
                }
            }
        }
    }
}