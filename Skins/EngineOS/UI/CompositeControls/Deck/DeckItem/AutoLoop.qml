import QtQuick
import QtQuick.Layouts

import EngineOS.UI.Style
import EngineOS.UI.Controls
import UIKit.Icons

import Planck

RowLayout {
    required property AutoLoopViewInterface view
    property int deckIndex: 0
    readonly property bool scLoop: view.loopEnableState || (typeof root !== "undefined" && root && root.scShadowHeadOf && typeof root.scShadowHeadOf(deckIndex).loop === "boolean" ? root.scShadowHeadOf(deckIndex).loop : (false))

    property alias textFont: autoLoopText.font
    property alias iconWidth: autoloopImage.implicitWidth
    property alias iconHeight: autoloopImage.implicitHeight

    readonly property bool showText: Config.device.hasAutoLoop || scLoop

    spacing: 6

    LoopLength {
        id: autoloopImage
        objectName: "Deck_AutoLoop_Icon"

        implicitWidth: 48
        implicitHeight: 25

        color: scLoop ? Style.active01Color : Style.icon01Color
        Behavior on color {
            ColorAnimation {
                duration: Style.colorAnimationDuration
            }
        }
    }

    Text {
        id: autoLoopText
        Layout.fillWidth: parent.Layout.preferredWidth > 0 && parent.Layout.preferredWidth <= 64
        Layout.minimumWidth: parent.Layout.preferredWidth > 0 && parent.Layout.preferredWidth <= 64 ? 0 : -1
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 14
        objectName: "Deck_AutoLoop_Text"

        Layout.alignment: Qt.AlignHCenter | Qt.AlignLeft
        Layout.preferredWidth: parent.Layout.preferredWidth
            ? parent.Layout.preferredWidth - parent.spacing - autoloopImage.width
            : -1

        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.StyledText

        font: Style.fontH0
        color: scLoop ? Style.active01Color : Style.font01Color
        Behavior on color {
            ColorAnimation {
                duration: Style.colorAnimationDuration
            }
        }

        text: parent.showText ? view.autoLoopLabel : "--"
    }
}
