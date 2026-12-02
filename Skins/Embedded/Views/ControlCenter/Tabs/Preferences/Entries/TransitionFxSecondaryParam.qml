import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    property TransitionFxViewInterface view
    property int indexOfEffectWithSecondaryParam: 0
    property string effectName: ""
    property string secondaryParamName: ""
    active: view

    sourceComponent: PrefsSliderEntry {
        text: root.scT(`${effectName} ${secondaryParamName}`)
        sliderValue: view.transitionFxSecondaryParamValues[indexOfEffectWithSecondaryParam]
        sliderValueText: view.transitionFxSecondaryParamText[indexOfEffectWithSecondaryParam]
        onSliderMoved: view.setTransitionFxSecondaryParam(indexOfEffectWithSecondaryParam, value)
    }
}
