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

    contentItem: RowLayout {
        spacing: 32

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
                backgroundColor: Style.surface01Color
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
        color: Style.surface01Color
    }

    states: [
        State {
            name: "Console_Mini"
            when: control.visible &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Grouped &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini

            PropertyChanges {
                target: control
                Layout.minimumHeight: 32
                Layout.maximumHeight: 32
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
