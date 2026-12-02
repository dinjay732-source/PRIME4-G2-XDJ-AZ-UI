import QtQuick 2.12
import EngineOS.UI.Style 1.0
import "../../Entries/Base"

PrefsButtonEntry {
    text: (Math.scI18n ? Math.scI18n.t("Reset to Defaults") : "Reset to Defaults")
    buttonText: (Math.scI18n ? Math.scI18n.t("Reset") : "Reset")
    onClicked: Style.resetTheme()
}
