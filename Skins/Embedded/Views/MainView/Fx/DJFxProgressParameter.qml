import QtQuick 2.15
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import Planck 1.0
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0

DJFxParameter {
    property bool isTouchable: parameter && parameter.isTouchable
    property alias hasVerticalCenterLine: slider.hasVerticalCenterLine
    property alias bipolar: slider.bipolar
    enabled: isTouchable

    readonly property bool fxEnabled: parameter && parameter.enabled

    Slider {
        id: slider
        objectName: `DJFx_Parameter_Slider`
        //extend touch area to upper and bottom of main fx widget
        readonly property int activeAreaAdjustment: 39
        topInset: activeAreaAdjustment
        bottomInset: activeAreaAdjustment
        Layout.topMargin: -activeAreaAdjustment
        Layout.bottomMargin: -activeAreaAdjustment

        Layout.fillWidth: true
        Layout.fillHeight: true
        progressColor: parent.foregroundColor
        progressBackgroundColor: parent.fxEnabled ? Style.disabled01Color : Style.disabled02Color

        handleSize: isTouchable ? 30 : 0
        value: parameter ? parameter.value : 0.0
        from: parameter ? parameter.rangeStart : 0.0
        to: parameter ? parameter.rangeEnd : 1.0

        onMoved: parameter.value = value

        function resetToCenter() {
            if (!isTouchable || !bipolar || !parameter) return
            const center = slider.from + (slider.to - slider.from) * 0.5
            slider.value = center
            parameter.value = center
            if (typeof parent.triggerValueAnimation === "function") {
                parent.triggerValueAnimation()
            }
        }

        TapHandler {
            objectName: "DJFx_Parameter_DoubleTap"
            enabled: isTouchable && bipolar
            onDoubleTapped: slider.resetToCenter()
        }
    }
}
