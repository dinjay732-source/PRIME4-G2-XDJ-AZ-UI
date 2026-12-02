import QtQuick 2.12
import StateMap 1.0
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0

PrefsEntry {
    id: entry

    property alias prop: slider.prop
    property alias snapMode: slider.snapMode
    property alias stepSize: slider.stepSize
    property alias sliderWidth: slider.width
    property alias sliderValueItem: sliderValueLoader.sourceComponent
    property string sliderValueText: prop && prop.translator ? prop.translator.string : ""
    property alias reversed: slider.reversed
    property alias reversedColor: slider.reversedColor
    property real sliderValue: prop && prop.translator ? prop.translator.value : 0
    property alias value: slider.value
    property alias from: slider.from
    property alias to: slider.to
    property alias visualPosition: slider.visualPosition
    property alias pressed: slider.pressed

    signal sliderMoved()

    onSliderMoved: {
        if (prop && prop.translator) {
            prop.translator.value = slider.value
        }
    }

    Slider {
        id: slider
        objectName: "ControlCenterSlider"

        property QObjProperty prop

        anchors {
            right: sliderValueLoader.item ? sliderValueLoader.left : parent.right
            rightMargin: sliderValueLoader.item ? 8 : 60
            verticalCenter: parent.verticalCenter
        }
        width: PrefsComponentSizes.SliderWidths.Default
        value: entry.sliderValue
        onMoved: entry.sliderMoved()
    }

    Loader {
        id: sliderValueLoader
        anchors {
            right: parent.right
            rightMargin: 24
            verticalCenter: parent.verticalCenter
        }
        sourceComponent: Text {
            width: 142
            text: root.scT(entry.sliderValueText)
            font: Style.fontH2
            color: Style.font01Color
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
