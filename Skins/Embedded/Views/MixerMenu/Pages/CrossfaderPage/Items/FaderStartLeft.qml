import UIKit.Elements.Settings 1.0 as ElementsSettings
import Planck 1.0

ElementsSettings.SwitchEntry {
    objectName: "FaderStartLeft"

    required property MixerMenuCrossfaderPage controller

    label: (Math.scI18n ? Math.scI18n.t("Fader Start Left") : "Fader Start Left")
    checkedExternally: controller.faderStartLeft
    onClicked: controller.onFaderStartLeftPressed()
}
