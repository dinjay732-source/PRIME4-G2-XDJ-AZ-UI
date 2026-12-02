import QtQuick 2.12
import QtQuick.Controls 2.5
import "Base"

PrefsConditionalEntry {
    active: Config.device.hasAutoLoop
    sourceComponent: PrefsStringListTranslatorEntry {
        text: (Math.scI18n ? Math.scI18n.t("Default Beat Jump Size") : "Default Beat Jump Size")
        prop: Planck.getProperty("/Client/Preferences/Profile/Application/DefaultBeatJump")
        entryWidth: PrefsComponentSizes.ListEntryButton.Smaller
    }
}
