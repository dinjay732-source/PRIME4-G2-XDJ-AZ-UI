import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.device.hasMotorizedPlatters
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Motorized Platter Start") : "Motorized Platter Start")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/PlatterMode")
    }
}
