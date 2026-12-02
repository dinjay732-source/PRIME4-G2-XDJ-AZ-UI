import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.hasPreview
    sourceComponent: TwoStateTranslatorSwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Track Preview") : "Track Preview")
        prop: Planck.getProperty("/Client/Librarian/Preview/Enabled")
    }
}
