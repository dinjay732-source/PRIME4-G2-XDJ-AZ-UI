import QtQuick 2.12
import "Base"

TwoStateTranslatorButtonEntry {
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/AutoPlay")
    text: (Math.scI18n ? Math.scI18n.t("Continue") : "Continue")
    icon.source: Qt.resolvedUrl("img/icon_continue.png")
}
