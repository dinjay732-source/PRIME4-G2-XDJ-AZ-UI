import QtQuick
import QtQuick.Layouts

import EngineOS.UI.Style
import EngineOS.UI.Controls
import UIKit.Icons

import Planck

RowLayout {
    id: beatJump

    required property BeatJumpViewInterface view
    property int deckIndex: 1

    property alias textFont: beatJumpText.font
    property alias iconWidth: beatJumpImage.implicitWidth
    property alias iconHeight: beatJumpImage.implicitHeight
    property alias textHorizontalAlignment: beatJumpText.horizontalAlignment

    readonly property string beatJumpLabel: view ? view.beatJumpLabel : ""

    spacing: 6

    Connections {
        enabled: view
        target: view
        function onBeatJumpActiveTriggered() {
            beatJumpImageAnimation.running = true
            beatJumpTextAnimation.running = true
        }
    }

    BeatJumpSize {
        id: beatJumpImage
        objectName: "Deck_BeatJump_Icon"
        implicitWidth: 48
        implicitHeight: 25

        color: Style.icon01Color

        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: 0
            anchors.topMargin: -6
            anchors.bottomMargin: -6
            onClicked: { const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/JumpBack"); if (p && p.translator) p.translator.state = true }
        }

        SequentialAnimation {
            id: beatJumpImageAnimation

            PropertyAnimation {
                target: beatJumpImage
                property: "color"
                to: Style.active01Color
                duration: Style.colorAnimationDuration
            }

            PropertyAnimation {
                target: beatJumpImage
                property: "color"
                to: Style.icon01Color
                duration: Style.colorAnimationDuration
            }
        }
    }

    Text {
        id: beatJumpText
        Layout.fillWidth: parent.Layout.preferredWidth > 0 && parent.Layout.preferredWidth <= 64
        Layout.minimumWidth: parent.Layout.preferredWidth > 0 && parent.Layout.preferredWidth <= 64 ? 0 : -1
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 14
        rightPadding: 14
        objectName: "Deck_BeatJump_Text"

        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.StyledText

        Layout.alignment: Qt.AlignHCenter | Qt.AlignLeft
        Layout.preferredWidth: parent.Layout.preferredWidth
            ? parent.Layout.preferredWidth - parent.spacing - beatJumpImage.width
            : -1

        font: Style.fontH0
        color: Style.font01Color

        text: beatJump.beatJumpLabel

        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: 14
            anchors.topMargin: -6
            anchors.bottomMargin: -6
            onClicked: { const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/BeatJumpIndex"); if (p && p.translator) p.translator.incValue(0, 1, 0, true) }
        }
        Text {
            objectName: "Deck_BeatJump_Forward"
            anchors.right: parent.right
            height: parent.height
            width: 14
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
            font: beatJumpText.font
            color: Style.font01Color
            text: "\u00bb"
        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: 0
            anchors.topMargin: -6
            anchors.bottomMargin: -6
            onClicked: { const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/JumpForward"); if (p && p.translator) p.translator.state = true }
        }
        }

        SequentialAnimation {
            id: beatJumpTextAnimation

            PropertyAnimation {
                target: beatJumpText
                property: "color"
                to: Style.active01Color
                duration: Style.colorAnimationDuration
            }

            PropertyAnimation {
                target: beatJumpText
                property: "color"
                to: Style.font01Color
                duration: Style.colorAnimationDuration
            }
        }
    }
}
