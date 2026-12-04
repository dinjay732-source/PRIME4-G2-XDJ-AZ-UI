import QtQuick
import QtQuick.Layouts

import EngineOS.UI.Style
import UIKit.Elements

GridLayout {
    objectName: "Deck_SpeedInfo"

    required property real speedState
    required property string speedRange

    property alias speedStateTextColor: speedStateText.color
    property alias speedStateTextFont: speedStateText.font

    property alias speedRangeTextColor: speedRangeText.color
    property alias speedRangeTextFont: speedRangeText.font

    property int speedRangeTextHorizontalAlignment: Text.AlignHCenter
    property int speedStateTextHorizontalAlignment: Text.AlignHCenter
    property int textLayoutAlignment: Qt.AlignCenter

    property int speedRangeTextWidth: 56
    property int speedStateTextWidth: 84

    readonly property bool isPositiveSpeed: speedState > 0

    property bool flat: false
    property int separatorHeight: 0
    property alias separatorVisible: separator.visible

    columnSpacing: 16
    rowSpacing: 0
    columns: flat ? (separator.visible ? 3 : 2) : 1

    TextMetrics { id: scRangeWorstMetrics; font: speedRangeText.font; text: "\u00b1100" }
    TextMetrics { id: scStateWorstMetrics; font: speedStateText.font; text: "-100.00%" }

    Text {
        id: speedRangeText
        objectName: "Deck_SpeedInfo_PitchRange"

        Layout.alignment: textLayoutAlignment
        Layout.minimumWidth: speedRangeTextWidth > 0 ? speedRangeTextWidth : Math.max(speedRangeTextWidth, Math.ceil(scRangeWorstMetrics.width))
        Layout.maximumWidth: speedRangeTextWidth > 0 ? Number.POSITIVE_INFINITY : Math.max(speedRangeTextWidth, Math.ceil(scRangeWorstMetrics.width))

        text: "±%1".arg(speedRange)
        font: Style.fontH3
        color: Style.font01Color
        textFormat: Text.PlainText
        horizontalAlignment: speedRangeTextHorizontalAlignment
    }

    Separator {
        id: separator

        Layout.alignment: Qt.AlignCenter
        height: separatorHeight
        visible: separatorHeight > 0
        rotation: flat ? 0 : 90
    }

    Text {
        id: speedStateText
        objectName: "Deck_SpeedInfo_PitchValue"

        Layout.alignment: textLayoutAlignment
        Layout.minimumWidth: speedStateTextWidth > 0 ? speedStateTextWidth : Math.max(speedStateTextWidth, Math.ceil(scStateWorstMetrics.width))
        Layout.maximumWidth: speedStateTextWidth > 0 ? speedStateTextWidth : Math.max(speedStateTextWidth, Math.ceil(scStateWorstMetrics.width))

        text: `${isPositiveSpeed ? "+" : ""}${speedState.toFixed(Math.abs(speedState) === 100 ? 0 : 2)}%`
        font: Style.fontH3
        color: Style.font01Color
        textFormat: Text.PlainText
        horizontalAlignment: speedStateTextHorizontalAlignment
    }
}
