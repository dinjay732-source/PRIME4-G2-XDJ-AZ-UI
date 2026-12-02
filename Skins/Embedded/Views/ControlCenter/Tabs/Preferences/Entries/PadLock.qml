import QtQuick 2.12
import "Base"

TwoStateTranslatorSwitchEntry {
    text: (Math.scI18n ? Math.scI18n.t("Pad Lock") : "Pad Lock")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/PadLock")
}
