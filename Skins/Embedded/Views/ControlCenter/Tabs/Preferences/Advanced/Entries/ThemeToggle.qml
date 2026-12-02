import QtQuick 2.12
import EngineOS.UI.Style 1.0
import "../../Entries/Base"

PrefsButtonEntry {
    text: "Toggle Theme"
    buttonText: (Math.scI18n ? Math.scI18n.t("Toggle") : "Toggle")
    onClicked: Style.toggleTheme()
}
