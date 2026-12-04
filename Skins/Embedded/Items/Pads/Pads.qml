import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import EngineOS.UI.Style
import EngineOS.UI.Controls
import UIKit.Icons
import Planck

Control {
    id: pads
    opacity: typeof root !== "undefined" && root && root.scLedBrightness ? Math.max(0.2, Math.min(1, root.scLedBrightness / 100)) : 1
    objectName: "Deck_Pads"
    required property int deckIndex
    readonly property bool scMixstream: Config.audio.fx.hasNHFx
    readonly property bool scBeatJumpBank: scMixstream && Config.audio.deck.hasBeatJump && typeof root !== "undefined" && !!root.scBeatJumpPads
    function scJump(action) {
        const p = Planck.getProperty("/Engine/Deck" + deckIndex + "/Track/BeatJump/" + action)
        if (p && p.translator) p.translator.state = true
    }

    readonly property PadViewDeckModeSelectInterface padViewDeckModeSelect: PlanckGUI.views.performanceViewController.padViewController.getPadViewDeckModeSelect(
        deckIndex
    )
    readonly property bool isWideLayout: width > 700
    readonly property bool isPadLayoutMirrored: !Config.ui.hasFixedPadLayout && deckIndex % 2 == 1
    onVisibleChanged: if (!visible && padViewDeckModeSelect && padViewDeckModeSelect.visible) padViewDeckModeSelect.hide()

    enabled: pads.padViewDeckModeSelect.padsEnabled

    background: Rectangle {
        color: Style.surface01Color
    }

    PadModeSelectDialogue {
        deckIndex: pads.deckIndex
        padViewDeckModeSelect: pads.padViewDeckModeSelect
    }

    MouseArea {
        enabled: pads.visible && pads.padViewDeckModeSelect.showModeSelectUI
        anchors.fill: parent
        onClicked: pads.padViewDeckModeSelect.show()
    }

    contentItem: RowLayout {
        spacing: 16
        opacity: enabled ? 1.0 : 0.3
        layoutDirection: isPadLayoutMirrored ? Qt.RightToLeft : Qt.LeftToRight

        Control {
            id: padsModeInfo

            Layout.leftMargin: isPadLayoutMirrored ? 0 : 16
            Layout.rightMargin: isPadLayoutMirrored ? 16 : 0
            Layout.topMargin: 16
            Layout.bottomMargin: 16
            Layout.fillHeight: true
            implicitWidth: isWideLayout ? 64 : 32
            implicitHeight: isWideLayout ? 32 : 64

            visible: padViewDeckModeSelect.showModeSelectUI

            contentItem: GridLayout {
                rowSpacing: 0
                columnSpacing: 0
                columns: isWideLayout ? 2 : 1

                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    Layout.alignment: Qt.AlignCenter
                    Layout.row: isWideLayout ? 0 : 1
                    PadClassic {
                        anchors.centerIn: parent
                        visible: padViewDeckModeSelect.padCategory === PadCategories.Classic
                    }
                    PadQuad {
                        anchors.centerIn: parent
                        visible: padViewDeckModeSelect.padCategory === PadCategories.Quad
                    }
                    PadDual {
                        anchors.centerIn: parent
                        visible: padViewDeckModeSelect.padCategory === PadCategories.Dual
                    }
                    PadLighting {
                        anchors.centerIn: parent
                        visible: padViewDeckModeSelect.padCategory === PadCategories.Lighting
                    }
                    PadLightingAutoloops {
                        anchors.centerIn: parent
                        visible: padViewDeckModeSelect.padCategory === PadCategories.LightingAutoLoops
                    }
                    PadLightingStaticLooks {
                        anchors.centerIn: parent
                        visible: padViewDeckModeSelect.padCategory === PadCategories.LightingStaticLooks
                    }
                }

                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    Layout.alignment: Qt.AlignCenter
                    Layout.column: isWideLayout ? 1 : 0
                    ArrowUp {
                        anchors.centerIn: parent
                    }
                }
            }
            background: Rectangle {
                color: Style.surface02Color
                radius: 4
            }
        }

        // Mixstream-only controls are created only there: stock rebuilds Pads at every layer switch (#222).
        Loader {
            visible: pads.scMixstream
            active: pads.scMixstream
            Layout.preferredWidth: 44
            Layout.fillHeight: true
            Layout.leftMargin: isPadLayoutMirrored ? 0 : 16
            Layout.rightMargin: isPadLayoutMirrored ? 16 : 0
            Layout.topMargin: pads.scMixstream ? 4 : 16
            Layout.bottomMargin: pads.scMixstream ? 4 : 16
            sourceComponent: Button {
                objectName: "MixstreamSweepFx" + pads.deckIndex
                padding: 0
                font.pixelSize: 18
                text: "△"
                enabled: Config.ui.hasSweepFxSelectionPopup
                background: Rectangle {
                    color: parent.down ? Style.surface03Color : Style.surface02Color
                    radius: 4
                    border.width: 1
                    border.color: Style.surface03Color
                }
                onClicked: root.scMixstreamSweepOpen = true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: padViewDeckModeSelect.showModeSelectUI && !isPadLayoutMirrored ? 0 : 16
            Layout.rightMargin: padViewDeckModeSelect.showModeSelectUI && isPadLayoutMirrored ? 0 : 16
            Layout.topMargin: pads.scMixstream ? 4 : 16
            Layout.bottomMargin: pads.scMixstream ? 4 : 16
            spacing: pads.scBeatJumpBank ? 3 : 0

            GridLayout {
                id: padsLayout
                objectName: "Deck_Pads_Layout"

                columns: isWideLayout ? 8 : 4
                columnSpacing: 4
                rowSpacing: 4
                Layout.fillWidth: true

                readonly property string padViewMode: padViewDeckModeSelect.padViewMode

                Repeater {
                    model: pads.padViewDeckModeSelect.padViews.length

                    Pad {
                        objectName: "Deck_Pad"
                        Layout.fillWidth: true
                        implicitHeight: 32

                        required property int index
                        readonly property PadViewInterface view: pads.padViewDeckModeSelect.padViews[index]
                        model: view.model
                        padStyle: view.padStyle
                        scDeckIndex: pads.deckIndex
                        scPadMode: padsLayout.padViewMode
                        scSlotIndex: index
                    }
                }
            }

            RowLayout {
                objectName: "MixstreamBeatJumpBank" + pads.deckIndex
                visible: pads.scBeatJumpBank
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4
                Repeater {
                    model: pads.scBeatJumpBank ? [
                        {label: "Jump −", action: "JumpBack"},
                        {label: "Jump +", action: "JumpForward"},
                        {label: "½", action: "BeatJumpHalve"},
                        {label: "×2", action: "BeatJumpDouble"}
                    ] : []
                    delegate: Button {
                        required property var modelData
                        objectName: "Mixstream" + modelData.action + pads.deckIndex
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        leftPadding: 4; rightPadding: 4; topPadding: 0; bottomPadding: 0
                        font.pixelSize: 13
                        font.bold: true
                        background: Rectangle {
                            color: parent.down ? Style.surface03Color : Style.surface02Color
                            radius: 4
                            border.width: 1
                            border.color: Style.surface03Color
                        }
                        text: typeof root !== "undefined" && root.scT ? root.scT(modelData.label) : modelData.label
                        onClicked: pads.scJump(modelData.action)
                    }
                }
            }
        }
    }
}
