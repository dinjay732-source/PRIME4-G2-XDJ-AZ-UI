import QtQuick 2.12
import "Base"

TwoStateTranslatorSwitchEntry {
    text: (Math.scI18n ? Math.scI18n.t("Maintain Play State on Load") : "Maintain Play State on Load")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/MaintainPlayState")
}
