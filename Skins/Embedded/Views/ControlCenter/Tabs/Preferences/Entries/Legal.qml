import QtQuick
import "../../../../../Items/MessageBoxes/"
import "Base"

PrefsButtonEntry {
    buttonText: (Math.scI18n ? Math.scI18n.t("Legal") : "Legal")
    onClicked: licensesBoxDialog.visible = true

    LicensesBoxDialog {
        id: licensesBoxDialog
    }
}
