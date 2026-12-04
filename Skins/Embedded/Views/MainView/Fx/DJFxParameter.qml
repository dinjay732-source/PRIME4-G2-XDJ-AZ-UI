import QtQuick 2.15
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import Planck 1.0
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0

ColumnLayout {
    id: dJFxParameter

    property alias showValueText: valueChangedHandler.enabled
    property bool tempBlockValueTextUpdate: false
    property EmbeddedDJFxParameterInterface parameter
    readonly property string label: parameter ? parameter.label : ""
    readonly property var value: parameter ? parameter.value : ""
    readonly property string valueText: parameter ? parameter.valueText : ""
    property alias headerText: header.text
    property alias headerColor: header.color

    property bool active: false
    property bool effectActive: false

    readonly property alias foregroundColor: fxForegroundColor.foregroundColor

    FxForegroundColor {
        id: fxForegroundColor
        active: dJFxParameter.active
        parameter: dJFxParameter.parameter
    }

    // Unfortunately Behavior on valueText has a bug where on rapid change the last is not handled
    Connections {
        id: valueChangedHandler
        target: dJFxParameter
        enabled: showValueText
        function onValueTextChanged() {
            animation.restart()
        }
    }
    SequentialAnimation {
        id: animation
        PropertyAction {
            target: header
            property: "text"
            value: valueText
        }
        PauseAnimation {
            duration: 2000
        }
        PropertyAction {
            target: header
            property: "text"
            value: label
        }
    }

    function triggerValueAnimation() {
        animation.restart()
    }

    LabelWithLED {
        id: header
        parameter: dJFxParameter.parameter
    }
}
