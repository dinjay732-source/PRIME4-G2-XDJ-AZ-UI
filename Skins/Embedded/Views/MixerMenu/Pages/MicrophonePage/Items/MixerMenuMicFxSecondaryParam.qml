import QtQuick 2.12
import UIKit.Elements.Settings 1.0 as ElementsSettings
import Planck 1.0

ElementsSettings.ConditionalEntry {
    id: entry
    objectName: "MicFxParamEntry"

    property MicFxViewInterface controller

    property int paramIndex
    property string effectName
    property string secondaryParamName

    active: controller && effectName === controller.micFxEffectName
    sourceComponent: ElementsSettings.SliderEntry {
        label: root.scT(`${entry.effectName} ${entry.secondaryParamName}`)
        sliderValue: entry.controller.micFxSecondaryParamValues[entry.paramIndex]
        sliderValueText: entry.controller.micFxSecondaryParamText[entry.paramIndex]
        onSliderMoved: value => entry.controller.setMicFxSecondaryParam(entry.paramIndex, value)
    }
}
