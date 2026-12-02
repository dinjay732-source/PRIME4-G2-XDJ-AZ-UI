import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Embedded
import EngineOS.UI.CompositeControls
import EngineOS.UI.Style
import Planck

Control {
    id: waveform

    objectName: "Waveform"

    implicitHeight: 100
    implicitWidth: 300

    required property int deckIndex
    required property bool activeDeck
    required property int waveformOrientation
    required property string deckLabel
    required property real playheadPosition
    required property bool silentCueActive
    property int waveformMaxHeight: 500
    property bool isPortrait: false

    contentItem: Item {
        Item {
            anchors.fill: parent
            visible: waveform.waveformOrientation === Qt.Horizontal

            readonly property bool overviewAtTopSide: waveform.deckIndex === 1 || waveform.deckIndex === 3

            Loader {
                id: horizontalOverviewLoader
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.overviewAtTopSide ? parent.top : undefined
                anchors.bottom: !parent.overviewAtTopSide ? parent.bottom : undefined
                height: 48

                active: waveform.isPortrait
                visible: active
                sourceComponent: WaveformOverviewRotatable {
                    deckIndex: waveform.deckIndex
                    isActiveDeck: waveform.activeDeck
                    invisibleActiveAreaWidthAtBeginning: 8
                    invisibleActiveAreaWidthAtEnd: 8
                    rotate: false
                }
            }

            Rectangle {
                id: azWaveSidebar
                x: 0; y: 0; width: 136; height: parent.height
                color: "#161920"; border.color: "#262C36"; border.width: 1; z: 20
                readonly property var dv: (typeof PlanckGUI !== "undefined" && PlanckGUI.views && PlanckGUI.views.performanceViewController && PlanckGUI.views.performanceViewController.deckController) ? PlanckGUI.views.performanceViewController.deckController.deckViews[waveform.deckIndex - 1] : null
                readonly property var dd: dv ? dv.deckData : null
                readonly property var scHead: (typeof root !== "undefined" && root && root.scShadowHeadOf) ? root.scShadowHeadOf(waveform.deckIndex) : null
                readonly property bool loaded: dd ? dd.songLoaded : false
                readonly property string liveSource: {
                    if (!loaded) return "---"
                    const art = (dv && dv.artistSongView && dv.artistSongView.albumArtPath) ? String(dv.artistSongView.albumArtPath).toLowerCase() : ""
                    const scScope = (typeof root !== "undefined" && root && root.scDeckScope) ? String(root.scDeckScope(waveform.deckIndex) || "").toUpperCase() : ""
                    const selProv = (Planck.librarianController && Planck.librarianController.streamingInterfaceController) ? String(Planck.librarianController.streamingInterfaceController.selectedProviderName || "").toUpperCase() : ""
                    const devName = (PlanckGUI.views && PlanckGUI.views.sourceScreenView && PlanckGUI.views.sourceScreenView.sourceName) ? String(PlanckGUI.views.sourceScreenView.sourceName).toUpperCase() : ""
                    const pDev = Planck.getProperty("/Client/Librarian/DevicesController/CurrentDeviceType")
                    const devType = (pDev && pDev.translator && pDev.translator.string) ? String(pDev.translator.string).toUpperCase() : ""
                    if (scScope !== "") return scScope
                    if (art.indexOf("spotify") >= 0) return "SPOTIFY"
                    if (art.indexOf("deezer") >= 0) return "DEEZER"
                    if (art.indexOf("tidal") >= 0) return "TIDAL"
                    if (art.indexOf("beatport") >= 0) return "BEATPORT"
                    if (art.indexOf("beatsource") >= 0) return "BEATSOURCE"
                    if (art.indexOf("soundcloud") >= 0) return "SOUNDCLOUD"
                    if (art.indexOf("netease") >= 0) return "NETEASE"
                    if (art.indexOf("streaming") >= 0) return selProv !== "" ? selProv : "STREAM"
                    if (devName.indexOf("SPOTIFY") >= 0 || devName.indexOf("DEEZER") >= 0 || devName.indexOf("TIDAL") >= 0 || devName.indexOf("BEATPORT") >= 0 || devName.indexOf("BEATSOURCE") >= 0 || devName.indexOf("SOUNDCLOUD") >= 0 || devName.indexOf("NETEASE") >= 0) return devName
                    if (devType.indexOf("USB") >= 0 || devName.indexOf("USB") >= 0) return "USB"
                    if (devType.indexOf("SD") >= 0 || devName.indexOf("SD") >= 0) return "SD"
                    if (devType.indexOf("INTERNAL") >= 0 || devType.indexOf("SSD") >= 0 || devType.indexOf("SATA") >= 0) return "SSD"
                    return "USB"
                }
                readonly property string keyLabel: !loaded ? "---" : ((scHead && scHead.keyName && scHead.keyName !== "-") ? scHead.keyName : ((dv && dv.keyEditor && dv.keyEditor.getViewModel() && dv.keyEditor.getViewModel().currentKey) ? dv.keyEditor.getViewModel().currentKey : "---"))
                readonly property string beatJumpVal: (dv && dv.beatJumpView && dv.beatJumpView.beatJumpLabel) ? dv.beatJumpView.beatJumpLabel : "16"
                readonly property bool quantizeOn: { const pq = Planck.getProperty("/Client/Preferences/Profile/Application/Quantize"); return (pq && pq.translator) ? pq.translator.state : true }
                ColumnLayout {
                    anchors.fill: parent; spacing: 0
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 23; color: waveform.activeDeck ? "#0078D7" : "#4A505C"; Text { x: 7; anchors.verticalCenter: parent.verticalCenter; text: "DECK " + waveform.deckIndex; color: waveform.activeDeck ? "#FFFFFF" : "#0B0E14"; font.family: Style.fontH3.family; font.pixelSize: 12; font.bold: true } Rectangle { anchors.right: parent.right; anchors.rightMargin: 5; anchors.verticalCenter: parent.verticalCenter; width: 17; height: 17; radius: 9; color: "#161920"; border.color: "#CBD5E1"; border.width: 1.2; Text { anchors.centerIn: parent; text: "+"; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true } } }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: "transparent"; Row { x: 7; anchors.verticalCenter: parent.verticalCenter; spacing: 6; Rectangle { width: 14; height: 15; radius: 2; color: "#CBD5E1"; anchors.verticalCenter: parent.verticalCenter; Text { anchors.centerIn: parent; text: (azWaveSidebar.liveSource === "USB" || azWaveSidebar.liveSource === "SD" || azWaveSidebar.liveSource === "SSD") ? "U" : "S"; color: "#0B0E14"; font.pixelSize: 9; font.bold: true } } Text { anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.liveSource; color: "#E2E8F0"; font.family: Style.fontH3.family; font.pixelSize: 14; elide: Text.ElideRight; width: 102 } } Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#262C36" } }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: "transparent"; Text { x: 7; anchors.verticalCenter: parent.verticalCenter; text: "KEY"; color: "#8C93A0"; font.family: Style.fontH3.family; font.pixelSize: 10; font.bold: true } Text { x: 42; anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.keyLabel; color: "#E2E8F0"; font.family: Style.fontH3.family; font.pixelSize: 15 } Rectangle { anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; radius: 8; color: "transparent"; border.color: "#8C93A0"; border.width: 1; Text { anchors.centerIn: parent; text: "▸"; color: "#CBD5E1"; font.pixelSize: 10 } } Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#262C36" } }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: "transparent"; Column { x: 7; anchors.verticalCenter: parent.verticalCenter; spacing: -2; Text { text: "BEAT"; color: "#8C93A0"; font.family: Style.fontH3.family; font.pixelSize: 9; font.bold: true } Text { text: "JUMP"; color: "#8C93A0"; font.family: Style.fontH3.family; font.pixelSize: 9; font.bold: true } } Text { x: 42; anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.beatJumpVal; color: "#E2E8F0"; font.family: Style.fontH3.family; font.pixelSize: 15 } Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#262C36" } }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: "transparent"; Text { x: 7; anchors.verticalCenter: parent.verticalCenter; text: "Q"; color: azWaveSidebar.quantizeOn ? "#FF5A1F" : "#64748B"; font.family: Style.fontH3.family; font.pixelSize: 14; font.bold: true } Text { x: 42; anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.quantizeOn ? "1" : "OFF"; color: azWaveSidebar.quantizeOn ? "#FF5A1F" : "#64748B"; font.family: Style.fontH3.family; font.pixelSize: 14; font.bold: true } }
                }
            }

            RotateableSlipWaveformLabeled {
                id: horizontalWaveform
                anchors.left: parent.left
                anchors.leftMargin: 138
                anchors.right: parent.right
                anchors.top: horizontalOverviewLoader.visible && parent.overviewAtTopSide
                    ? horizontalOverviewLoader.bottom
                    : parent.top
                anchors.bottom: horizontalOverviewLoader.visible && !parent.overviewAtTopSide
                    ? horizontalOverviewLoader.top
                    : parent.bottom
                anchors.topMargin: horizontalOverviewLoader.visible && parent.overviewAtTopSide ? 8 : 0
                anchors.bottomMargin: horizontalOverviewLoader.visible && !parent.overviewAtTopSide ? 8 : 0

                waveformHeight: height
                deckIndex: waveform.deckIndex
                isActiveDeck: waveform.activeDeck
                rotate: false
                zeroPosition: waveform.playheadPosition
                margins: 0
                beatLineColor: Style.icon01Color
                beatColor: Style.gridlinesColor
                beatGridOffset: 0
                waveformHeightScaleFactor: height < waveform.waveformMaxHeight ? 1 : waveformMaxHeight / height
                showIndicator: false
                silentCueActive: waveform.silentCueActive
            }
        }

        Item {
            anchors.fill: parent
            visible: waveform.waveformOrientation === Qt.Vertical

            RowLayout {
                id: verticalWaveformLayout
                objectName: "VerticalWaveformLayout"

                anchors.fill: parent
                spacing: 16
                visible: !deckCover.visible

                readonly property bool overviewAtRightSide: waveform.deckIndex === 1 || waveform.deckIndex === 3
                layoutDirection: overviewAtRightSide ? Qt.LeftToRight : Qt.RightToLeft

                Loader {
                    id: waveformOverviewVerticalLoader

                    Layout.fillHeight: true
                    Layout.minimumWidth: 64
                    Layout.maximumWidth: 64

                    active: waveform.isPortrait
                    visible: active
                    sourceComponent: WaveformOverviewRotatable {
                        deckIndex: waveform.deckIndex
                        isActiveDeck: waveform.activeDeck
                        invisibleActiveAreaWidthAtBeginning: 8
                        invisibleActiveAreaWidthAtEnd: 8
                    }

                    transform: Scale {
                        origin.x: waveformOverviewVerticalLoader.width / 2
                        xScale: verticalWaveformLayout.overviewAtRightSide ? 1 : -1
                    }
                }

                RotateableSlipWaveform {
                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    enabled: true
                    waveformHeight: width
                    deckIndex: waveform.deckIndex
                    isActiveDeck: waveform.activeDeck
                    showIndicator: false
                    beatLineColor: Style.icon01Color
                    beatColor: Style.gridlinesColor
                    beatGridOffset: 0
                    waveformHeightScaleFactor: width < waveform.waveformMaxHeight ? 1 : waveformMaxHeight / width
                    zeroPosition: waveform.playheadPosition
                    silentCueActive: waveform.silentCueActive
                }
            }

            Rectangle {
                id: deckCover
                anchors.fill: parent
                color: Style.surface01Color
                visible: lockedDeckHint.active && !(typeof root !== "undefined" && root && root.scShadowVisible && root.scShadowVisible(waveform.deckIndex))

                ColoredDeckLabel {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 24
                    deckIndex: waveform.deckIndex
                    fill: true
                    visible: !waveform.isPortrait
                }

                Item {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 80

                    LockedDeckHint {
                        id: lockedDeckHint
                        deckIndex: waveform.deckIndex
                    }
                }
            }
        }
    }

    background: Rectangle {
        color: Style.surface01Color
    }
}
