import UIKit.Elements.Settings 1.0 as ElementsSettings
import Planck 1.0

ElementsSettings.SwitchEntry {
    objectName: "FaderStartRight"

    required property MixerMenuCrossfaderPage controller

    label: (Math.scI18n ? Math.scI18n.t("Fader Start Right") : "Fader Start Right")
    checkedExternally: controller.faderStartRight
    onClicked: controller.onFaderStartRightPressed()
}
