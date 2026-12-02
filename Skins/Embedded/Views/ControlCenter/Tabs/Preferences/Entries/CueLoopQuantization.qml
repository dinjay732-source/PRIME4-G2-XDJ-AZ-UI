import QtQuick 2.12
import "Base"

PrefsStringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("Cue/Loop Quantization") : "Cue/Loop Quantization")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/QuantizeToGrid")
    entryWidth: PrefsComponentSizes.ListEntryButton.Smaller
}
