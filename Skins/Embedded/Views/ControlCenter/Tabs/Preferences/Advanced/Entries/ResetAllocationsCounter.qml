import QtQuick 2.12
import "../../Entries/Base"

PrefsButtonEntry {
    text: "Reset Allocations Counter"
    buttonText: (Math.scI18n ? Math.scI18n.t("Reset") : "Reset")
    onClicked: Planck.getProperty("/Client/ResetAllocationMetrics").translator.state = true
}
