import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    property MicFxViewInterface view
    property int effectsWithSpeedIndex: 0
    property string effectName: ""
    active: view

    sourceComponent: ListEntry {
        text: root.scT(`${effectName} Speed`)
        values: view.micFxAvailableSpeeds(effectName)
        currentValue: view.micFxSpeeds[effectsWithSpeedIndex]
        onSelected: index => {
            view.setMicFxSpeed(effectsWithSpeedIndex, index)
        }
    }
}
