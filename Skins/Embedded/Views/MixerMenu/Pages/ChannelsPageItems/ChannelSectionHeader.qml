import QtQuick 2.15
import QtQuick.Layouts 1.12
import EngineOS.UI.Style 1.0
import EngineOS.UI.CompositeControls 1.0
import Planck 1.0

ColumnLayout {
    id: header
    objectName: "ChannelSection_Header"
    property MixerMenuChannelSection controller

    Layout.fillWidth: true
    spacing: 35

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 35
        Layout.rightMargin: 10

        Text {
            objectName: "ChannelSection_HeaderText"
            Layout.fillWidth: true

            text: root.scT(header.controller.title)

            color: Style.font02Color
            font: Style.fontH0
        }

        OnAirIndicator {
            id: onAirIndicator
            objectName: "ChannelSection_OnAirIndicator"

            Layout.bottomMargin: -6

            playing: controller.isOnAir
        }
    }

    Rectangle {
        objectName: "ChannelSection_ColorItem"
        Layout.fillWidth: true
        height: 2
        color: section.controller.deckColor
    }
}
