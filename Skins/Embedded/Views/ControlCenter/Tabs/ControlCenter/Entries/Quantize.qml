import QtQuick 2.12
import "Base"

CCConditionalEntry {
    active: !Config.device.hasHardwareQuantizeButton
    sourceComponent: TwoStateTranslatorButtonEntry {
        prop: Planck.getProperty("/Engine/Master/QuantizeEnabled")
        text: (Math.scI18n ? Math.scI18n.t("Quantize") : "Quantize")
        icon.source: "qrc:/Skins/UIKit/Icons/Quantise.png"
    }
}
