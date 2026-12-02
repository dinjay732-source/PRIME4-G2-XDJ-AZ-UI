import QtQuick 2.0
import EngineOS.UI.Controls 1.0
import airQuick 1.0

CueEditorButton {
    text: (Math.scI18n ? Math.scI18n.t("Reset") : "Reset")
    objectName: "Deck_WaveformOverview_CueEditor_ResetButton"
    onPressed: cueEditorController.reset()
}
