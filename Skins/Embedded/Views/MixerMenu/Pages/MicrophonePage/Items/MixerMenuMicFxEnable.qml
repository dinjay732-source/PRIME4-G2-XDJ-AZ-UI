import QtQuick 2.12
import UIKit.Elements.Settings 1.0 as ElementsSettings
import Planck 1.0

ElementsSettings.ConditionalEntry {
    id: entry

    required property MicFxViewInterface controller

    active: controller && controller.micFxEnabledVisible
    sourceComponent: ElementsSettings.SwitchEntry {
        label: (Math.scI18n ? Math.scI18n.t("Mic FX") : "Mic FX")
        checked: entry.controller.micFxEnabled
        onClicked: entry.controller.micFxEnabled = !entry.controller.micFxEnabled
    }
}
