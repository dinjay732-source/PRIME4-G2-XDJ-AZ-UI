import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    property TransitionFxViewInterface view
    property int effectsWithRateIndex: 0
    property string effectName: ""
    property string rateParamName: ""
    active: view

    sourceComponent: ListEntry {
        text: root.scT(`${effectName} ${rateParamName}`)
        entryWidth: PrefsComponentSizes.ListEntryButton.Smaller
        values: view.transitionFxAvailableRates(effectName)
        currentValue: view.transitionFxRates[effectsWithRateIndex]
        onSelected: index => {
            view.setTransitionFxRate(effectsWithRateIndex, index)
        }
    }
}
