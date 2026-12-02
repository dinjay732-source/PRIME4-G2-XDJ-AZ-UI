import QtQuick 2.12
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("BPM Filter Tolerance") : "BPM Filter Tolerance")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/BpmTolerance")
    entryWidth: PrefsComponentSizes.ListEntryButton.Smaller
}
