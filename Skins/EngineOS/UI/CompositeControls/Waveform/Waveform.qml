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
    property color backgroundColor: Style.surface01Color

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

            RotateableSlipWaveformLabeled {
                id: horizontalWaveform
                anchors.left: parent.left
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
                showIndicator: !waveform.isPortrait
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
                    showIndicator: !waveform.isPortrait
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
                objectName: "Waveform_LockedDeckHint"
                anchors.fill: parent
                color: Style.surface01Color
                visible: lockedDeckHint.active && !(typeof root !== "undefined" && root && root.scShadowVisible && root.scShadowVisible(waveform.deckIndex))

                ColoredDeckLabel {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 30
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
        color: waveform.backgroundColor
    }
}
