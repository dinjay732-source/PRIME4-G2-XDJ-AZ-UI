import QtQml 2.15
import UIKit.Elements.Settings 1.0 as ElementsSettings
import Planck 1.0
import "../Items"

ElementsSettings.ConditionalEntry {
    id: section
    objectName: "MicEffects"

    readonly property MicFxViewInterface controller: PlanckGUI.views.micFx

    active: controller
    sourceComponent: ElementsSettings.Section {
        label: (Math.scI18n ? Math.scI18n.t("Mic FX") : "Mic FX")
        content: [
            MixerMenuMicFxSelectEffect {
                id: micFxSelectEffect
                controller: section.controller
            },
            MixerMenuMicFxEnable {
                id: micFxEnable
                controller: section.controller
            },
            ElementsSettings.Separator {
                visible: micFxEnable.visible
            },
            MixerMenuMicFxAmount {
                id: micFxAmount
                controller: section.controller
            },
            ElementsSettings.Separator {
                visible: micFxAmount.visible
            },
            MicFxSecondaryParams {
                controller: section.controller
            },
            MicFxSpeeds {
                controller: section.controller
            }
        ]
    }
}
