import QtQuick 2.12
import UIKit.Elements.Settings 1.0 as ElementsSettings
import Planck 1.0

ElementsSettings.ConditionalEntry {
    id: entry
    objectName: "MicFxSpeedEntry"

    property MicFxViewInterface controller

    property int effectsWithSpeedIndex
    property string effectName

    active: controller && effectName === controller.micFxEffectName
    sourceComponent: ElementsSettings.ListEntry {
        label: root.scT(`${entry.effectName} Speed`)
        values: entry.controller.micFxAvailableSpeeds(effectName)
        currentValues: entry.controller.micFxSpeeds[entry.effectsWithSpeedIndex]
        onValueSelected: selectedValue => entry.controller.setMicFxSpeed(entry.effectsWithSpeedIndex, selectedValue)
    }
}
