import QtQuick 2.15
import QtQuick.Layouts 1.12
import EngineOS.UI.Style 1.0
import Planck 1.0

ColumnLayout {
    id: header
    objectName: "ChannelSection_Header"
    property MixerMenuChannelSection controller

    Layout.fillWidth: true
    spacing: 35

    Text {
        objectName: "ChannelSection_HeaderText"
        Layout.topMargin: 35
        Layout.preferredHeight: 18

        text: root.scT(header.controller.title)

        color: Style.font02Color
        font: Style.fontH0
    }

    Rectangle {
        objectName: "ChannelSection_ColorItem"
        Layout.fillWidth: true
        height: 2
        color: section.controller.deckColor
    }
}
