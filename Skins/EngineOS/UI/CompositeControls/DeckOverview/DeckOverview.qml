import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import Embedded
import EngineOS.UI.CompositeControls 1.0
import EngineOS.UI.Style 1.0
import UIKit.Elements 1.0

import Planck 1.0

Control {
    id: control

    objectName: "DeckOverview"

    implicitHeight: 72
    implicitWidth: 300

    Layout.fillWidth: true
    Layout.minimumHeight: 64
    Layout.maximumHeight: 64

    required property PerformanceViewDeckInterface deckView
    readonly property PerformanceViewDeckDataInterface deckData: deckView.deckData

    property alias needleLockMouseAreaPressed: waveformOverview.needleLockMouseAreaPressed
    readonly property bool isConsoleMini: control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Grouped && control.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini

    contentItem: RowLayout {
        spacing: control.isConsoleMini ? 8 : 32

        // XDJ-AZ 4-deck: REMAIN / TIME grande e più alto a sinistra della overview
        Column {
            visible: control.isConsoleMini && control.deckData.songLoaded
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 4
            Layout.preferredWidth: 96
            spacing: 1
            Row {
                spacing: 3
                Text { text: "REMAIN"; color: azOvTime.showNegative ? "#FFFFFF" : "#6e737b"; font.family: Style.fontH3.family; font.pixelSize: 11; font.weight: Font.Bold }
                Text { text: "/"; color: "#6e737b"; font.family: Style.fontH3.family; font.pixelSize: 11; font.weight: Font.Bold }
                Text { text: "TIME"; color: !azOvTime.showNegative ? "#FFFFFF" : "#6e737b"; font.family: Style.fontH3.family; font.pixelSize: 11; font.weight: Font.Bold }
            }
            Item {
                width: 96
                height: 32
                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: (control.deckData.songLoaded && azOvTime.timeInfo && azOvTime.timeInfo.time) ? azOvTime.timeInfo.time : "--:--"
                    color: "#FFFFFF"
                    font.family: Style.fontH3.family
                    font.pixelSize: 35
                    font.weight: Font.Light
                    lineHeight: 0.85
                }
                DeckInfoTimeInfo {
                    id: azOvTime
                    anchors.fill: parent
                    opacity: 0.01
                    showMilliseconds: false
                    extraTouchHeight: 16
                    deckIndex: control.deckData.deckIndex
                }
            }
        }

        Item {
            Layout.fillHeight: true
            Layout.fillWidth: true

            WaveformOverviewWithNeedleLock {
                id: waveformOverview
                anchors.fill: parent
                enabled: !gridEditView.editorVisible && !cueEditView.visible

                deckIndex: control.deckData.deckIndex
                isActiveDeck: true
                needleDropEnabled: true
                timeBarOnlyOnActiveDeck: false
                darkenInactiveDeck: true
                backgroundColor: control.isConsoleMini ? "#000000" : Style.surface01Color
                invisibleActiveAreaWidthAtBeginning: 10
                invisibleActiveAreaWidthAtEnd: 0
            }

            Loader {
                id: gridEditView
                anchors.fill: waveformOverview
                active: !PlanckGUI.views.beatGridEditor(planckQuickView.screenLocation)

                readonly property bool editorVisible: item && item.visible
                sourceComponent: GridEditor {
                    deckIndex: control.deckData.deckIndex
                    deckLoaded: control.deckData.songLoaded
                }
            }

            CueEditor {
                id: cueEditView
                anchors.fill: waveformOverview

                deckIndex: control.deckData.deckIndex
                deckLoaded: control.deckData.songLoaded
            }
        }

        // XDJ-AZ 4-deck: riquadro grigio (#26292E) sotto i BPM con Q rosso e range/percentuale pitch verde
        Rectangle {
            visible: control.isConsoleMini
            Layout.fillHeight: true
            Layout.preferredWidth: 162
            color: "#26292E"

            Column {
                visible: control.deckData.songLoaded
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: 14
                spacing: 2

                readonly property var pQuant: Planck.getProperty("/Engine/Deck" + control.deckData.deckIndex + "/Quantize")
                readonly property bool qOn: pQuant && pQuant.translator && !!pQuant.translator.state
                readonly property var pRange: Planck.getProperty("/Engine/Deck" + control.deckData.deckIndex + "/SpeedRange")
                readonly property string rangeTxt: (pRange && pRange.translator && pRange.translator.string) ? String(pRange.translator.string) : "±8%"
                readonly property bool isWide: rangeTxt.toUpperCase().indexOf("WIDE") >= 0 || rangeTxt.indexOf("100") >= 0
                readonly property var pSpeed: Planck.getProperty("/Engine/Deck" + control.deckData.deckIndex + "/CurrentSpeed")
                readonly property real speedPct: (pSpeed && pSpeed.translator) ? ((pSpeed.translator.unnormalized - 1.0) * 100.0) : 0.0

                Item {
                    width: parent.width
                    height: 17
                    Item {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 26
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Q"
                            color: parent.parent.parent.qOn ? "#ff3b30" : "#6e737b"
                            font.family: Style.fontH3.family
                            font.pixelSize: 13
                            font.weight: Font.Bold
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                var pq = Planck.getProperty("/Engine/Deck" + control.deckData.deckIndex + "/Quantize")
                                if (pq && pq.translator) pq.translator.state = !pq.translator.state
                            }
                        }
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.parent.isWide ? "WIDE" : ("±" + parent.parent.rangeTxt.replace("%", "").replace("±", "").replace("+/-", "").trim())
                        color: parent.parent.isWide ? "#ff3b30" : "#34c759"
                        font.family: Style.fontH3.family
                        font.pixelSize: 13
                        font.weight: Font.Bold
                    }
                }

                Item {
                    width: parent.width
                    height: 17
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: (parent.parent.speedPct >= 0 ? "+" : "") + parent.parent.speedPct.toFixed(2) + "%"
                        color: "#34c759"
                        font.family: Style.fontH3.family
                        font.pixelSize: 13
                        font.weight: Font.Bold
                    }
                }
            }
        }

        Loader {
            id: rightComponentLoader

            Layout.fillHeight: true

            active: control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Split
            visible: active && control.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini && control.deckData.songLoaded

            sourceComponent: RowLayout {
                spacing: 0
                AutoLoop {
                    id: autoLoop
                    Layout.preferredWidth: 108
                    Layout.rightMargin: 16
                    deckIndex: control.deckView.deckData.deckIndex
                    view: control.deckView.autoLoopView
                    spacing: 6
                    iconWidth: 26
                    iconHeight: 16
                    textFont: Style.fontH0
                }

                BeatJump {
                    Layout.preferredWidth: 108
                    Layout.rightMargin: 16
                    view: control.deckView.beatJumpView
                    deckIndex: control.deckView.deckData.deckIndex
                    spacing: 6
                    iconWidth: 26
                    iconHeight: 16
                    textFont: Style.fontH0
                    visible: Config.audio.deck.hasBeatJump
                }

                Separator {
                    height: 30
                }

                SpeedInfo {
                    Layout.fillHeight: true

                    speedState: control.deckData.speedState
                    speedRange: control.deckData.speedRange
                    speedRangeTextFont: Style.fontH0
                    speedStateTextFont: Style.fontH0
                    speedStateTextColor: Style.font02Color
                    speedRangeTextColor: Style.font02Color
                    speedRangeTextWidth: 128
                    speedStateTextWidth: 128
                    speedRangeTextHorizontalAlignment: Text.AlignHCenter
                    speedStateTextHorizontalAlignment: Text.AlignRight
                    textLayoutAlignment: Qt.AlignCenter
                    columnSpacing: 0
                    flat: true
                    separatorHeight: 30
                }
            }
        }
    }

    background: Rectangle {
        color: control.isConsoleMini ? "#000000" : Style.surface01Color
    }

    states: [
        State {
            name: "Console_Mini"
            when: control.visible &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Grouped &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini

            PropertyChanges {
                target: control
                Layout.minimumHeight: 50
                Layout.maximumHeight: 50
            }
            PropertyChanges {
                target: waveformOverview
                extraTouchHeight: 24
            }
        },
        State {
            name: "Player_Main"
            when: control.visible &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Split &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Main

            PropertyChanges {
                target: control
                Layout.minimumHeight: 88
                Layout.maximumHeight: 88
            }
        },
        State {
            name: "Player_Mini"
            when: control.visible &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Split &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini
            PropertyChanges {
                target: control
                Layout.minimumHeight: 48
                Layout.maximumHeight: 48
            }
        }
    ]
}
