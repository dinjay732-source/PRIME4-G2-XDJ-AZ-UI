import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    property MicFxViewInterface view
    property int indexOfEffectWithSecondaryParam: 0
    property string effectName: ""
    property string secondaryParamName: ""
    active: view

    sourceComponent: PrefsSliderEntry {
        text: root.scT(`${effectName} ${secondaryParamName}`)
        sliderValue: view.micFxSecondaryParamValues[indexOfEffectWithSecondaryParam]
        sliderValueText: view.micFxSecondaryParamText[indexOfEffectWithSecondaryParam]
        onSliderMoved: view.setMicFxSecondaryParam(indexOfEffectWithSecondaryParam, value)
    }
}
