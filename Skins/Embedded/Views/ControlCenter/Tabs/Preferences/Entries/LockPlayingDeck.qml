import QtQuick 2.12
import "Base"

TwoStateTranslatorSwitchEntry {
    text: (Math.scI18n ? Math.scI18n.t("Lock Playing Deck") : "Lock Playing Deck")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/LockPlayingDeck")
    reverseState: true
}
