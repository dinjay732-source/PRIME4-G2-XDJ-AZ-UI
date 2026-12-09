import QtQuick 2.0
import QtQuick.Layouts 1.12
import Qt5Compat.GraphicalEffects
import QtQuick.Controls 2.15
import EngineOS.UI.Style 1.0
import EngineOS.UI.Controls 1.0
import Planck

import UIKit.Icons 1.0

Control {
    id: pad
    property int scDeckIndex: 0
    property string scPadMode: ""
    property int scSlotIndex: -1
    readonly property var pScPadOffset: scDeckIndex > 0 ? Planck.getProperty("/Engine/Deck" + scDeckIndex + "/Pads/IndexOffset") : null
    readonly property int scRealSlot: scSlotIndex >= 0 ? (scSlotIndex + 1 + (pScPadOffset && pScPadOffset.translator ? Math.round(pScPadOffset.translator.unnormalized) : 0)) : 0
    readonly property var pScQcExists: pad.visible && scPadMode === "CUES" && scDeckIndex > 0 && scRealSlot >= 1 && scRealSlot <= 8
        ? Planck.getProperty("/Engine/Deck" + scDeckIndex + "/Track/QuickCue" + scRealSlot + "Exists") : null
    readonly property var pScLrFilled: pad.visible && scPadMode === "CUES" && scDeckIndex > 0 && scRealSlot >= 1 && scRealSlot <= 8
        ? Planck.getProperty("/Engine/Deck" + scDeckIndex + "/Track/LoopRegionFilled" + scRealSlot) : null
    readonly property var pScQcPos: pScQcExists && pScQcExists.translator && pScQcExists.translator.state && pScLrFilled && pScLrFilled.translator && pScLrFilled.translator.state
        ? Planck.getProperty("/Engine/Deck" + scDeckIndex + "/Track/QuickCue" + scRealSlot + "Position") : null
    readonly property var pScLrIn: pScQcPos
        ? Planck.getProperty("/Engine/Deck" + scDeckIndex + "/Track/LoopRegionInPosition" + scRealSlot) : null
    readonly property bool scIsHotCueLoop: !!(pScQcPos && pScQcPos.translator && pScLrIn && pScLrIn.translator &&
        Math.abs(pScQcPos.translator.value - pScLrIn.translator.value) <= 512)

    implicitWidth: 160
    implicitHeight: 32
    padding: 0

    required property var model
    required property var padStyle

    readonly property variant iconData: ({
        quickcue: Qt.resolvedUrl("img/icon_cue.png"),
        loopregionin: Qt.resolvedUrl("img/icon_loopin.png"),
        loopregionout: Qt.resolvedUrl("img/icon_loopout.png"),
        loopregioncomplete: Qt.resolvedUrl("img/icon_loopcomplete.png"),
        loopregiondisabled: Qt.resolvedUrl("img/icon_loopdisabled.png"),
        sampler: Qt.resolvedUrl("img/icon_sampler.png"),
        previoustrack: Qt.resolvedUrl("img/icon_previoustrack.png"),
        nexttrack: Qt.resolvedUrl("img/icon_nexttrack.png"),
        sampler: Qt.resolvedUrl("img/icon_sampler.png"),
    })

    background: Rectangle {
        color: "#0A0E16"
        radius: 2
    }
    contentItem: ListView {
        id: layout

        readonly property real itemWidth: count > 0 ? (width - (count - 1) * 2) / count : 0

        anchors.fill: parent
        model: pad.model
        orientation: ListView.Horizontal
        spacing: 2
        delegate: Rectangle {
            width: layout.itemWidth
            height: parent ? parent.height : 0
            color: "transparent"
            border.width: 1
            border.color: model.empty ? "#252E3E" : (model.backgroundActive ? "#FFFFFF" : model.color)
            radius: 2

            Rectangle {
                id: activeBackgroundLayer
                objectName: "Deck_Pad_Color_Identifier"
                anchors.fill: parent
                color: model.empty ? "#0D131E" : model.color
                visible: model.backgroundActive || shouldFlash || flashAnimation.running || !model.empty
                opacity: model.empty ? 1 : (model.backgroundActive ? 0.42 : 0.16)
                radius: 2

                readonly property bool scPadVisible: pad.visible
                onScPadVisibleChanged: if (!scPadVisible && flashAnimation.running) { flashAnimation.stop(); opacity = Qt.binding(function() { return model.empty ? 1 : 0.3 }) }
                property bool shouldFlash: pad.visible && model.flash &&
                    (pad.padStyle === PadViewInterface.Verbal || pad.padStyle === PadViewInterface.Iconographic)
                onShouldFlashChanged: {
                    if (shouldFlash) {
                        flashAnimation.restart()
                    }
                }

                NumberAnimation {
                    id: flashAnimation
                    target: activeBackgroundLayer
                    property: "opacity"
                    duration: 525
                    from: 1
                    to: 0.3
                }

                Behavior on color {
                    enabled: pad.visible
                    ColorAnimation {
                        duration: Style.colorAnimationDuration
                    }
                }
            }

            Image {
                id: mask
                source: "qrc:/Skins/UIKit/Icons/StripePattern.png"
                smooth: true
                visible: false
            }

            OpacityMask {
                anchors.fill: activeBackgroundLayer
                source: activeBackgroundLayer
                maskSource: mask
                visible: pad.visible && model.activeSymbol
            }

            Rectangle {
                readonly property bool isSubDivider: index % 2 == 1 && parent.ListView.view.count > 2
                x: -layout.spacing
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: isSubDivider ? 8 : 12
                antialiasing: true
                visible: index > 0
                color: Style.surface03Color
            }

            // Barra colorata superiore netta + etichetta letterale (A, B, C, D...) in alto a sinistra stile XDJ-AZ
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 3
                radius: 1
                color: model.empty ? "transparent" : model.color
                visible: !model.empty
            }

            Rectangle {
                id: azLetterBadge
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 2
                width: 14
                height: 13
                radius: 1
                color: model.empty ? "#161E2C" : model.color
                visible: pad.scRealSlot >= 1 && pad.scRealSlot <= 8 && index === 0
                Text {
                    anchors.centerIn: parent
                    text: pad.scRealSlot >= 1 && pad.scRealSlot <= 8 ? String.fromCharCode(64 + pad.scRealSlot) : ""
                    color: model.empty ? "#6E7E98" : "#080B10"
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Text {
                id: scPadLabel
                objectName: "Deck_Pad_Label"
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.horizontalCenterOffset: scLoopIcon.visible ? -(scLoopIcon.width + 3) / 2 : 0
                width: Math.min(Math.max(0, parent.width - 8 - (scLoopIcon.visible ? scLoopIcon.width + 3 : 0)), Math.ceil(implicitWidth) + 2)
                height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                visible: pad.padStyle === PadViewInterface.Verbal
                elide: Text.ElideMiddle
                readonly property string scRawLabel: model.label ? String(model.label) : ""
                text: scRawLabel.trim() !== "" ? scRawLabel
                    : (!model.empty && index === 0 && pad.scRealSlot >= 1 && pad.scPadMode === "CUES" ? ("Cue " + pad.scRealSlot)
                    : (!model.empty && index === 0 && pad.scRealSlot >= 1 && pad.scPadMode === "LOOPS" ? ("Loop " + pad.scRealSlot) : scRawLabel))
                color: model.backgroundActive ? Style.font02Color : Style.font01Color
                Behavior on color {
                    enabled: pad.visible
                    ColorAnimation {
                        duration: Style.colorAnimationDuration
                    }
                }
                font: Style.mainFont(pad.height > 50 ? 20 : 16, Font.Normal, model.capitalization)
            }

            LoopDefault {
                id: scLoopIcon
                objectName: "Deck_Pad_HotCueLoop_Icon"
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: scPadLabel.right
                anchors.leftMargin: 3
                width: 14
                height: 10
                visible: pad.padStyle === PadViewInterface.Verbal && !model.empty && index === 0 && pad.scIsHotCueLoop
                color: model.backgroundActive ? Style.font02Color : Style.icon01Color
            }

            ColoredImage {
                anchors.centerIn: parent
                visible: pad.padStyle === PadViewInterface.Iconographic
                source: {
                    if (model.icon === "") {
                        return ""
                    }

                    if (model.icon.startsWith("qrc:/")) {
                        return model.icon
                    }

                    return pad.iconData[model.icon] ?? ""
                }
                color: Style.icon01Color
                scale: 0.6
            }

            Rectangle {
                visible: pad.padStyle === PadViewInterface.Colorful
                anchors.centerIn: parent
                width: 12
                height: 12
                color: model.color
            }
        }
    }
}
