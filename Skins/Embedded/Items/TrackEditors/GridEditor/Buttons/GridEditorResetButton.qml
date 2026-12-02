import QtQuick 2.0
import EngineOS.UI.Controls 1.0

GridEditorButton {
    text: (Math.scI18n ? Math.scI18n.t("Reset") : "Reset")
    onPressed: gridEditor.gridEditorController.resetGrid()
}
