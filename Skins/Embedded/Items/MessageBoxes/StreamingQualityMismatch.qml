import QtQuick 2.15
import StateMap 1.0
import Planck 1.0

Item {
    Repeater {
        model: Planck.getProperty("/GUI/Decks/Decks").translator.entries

        Item {
            readonly property QObjProperty pStreamingQualityMismatch: Planck.getProperty(
                `/Engine/Deck${modelData}/InstantDouble/StreamingQualityMismatch`
            )

            Connections {
                target: pStreamingQualityMismatch.translator
                function onStateChanged() {
                    if (pStreamingQualityMismatch.translator.state) {
                        let messageObject = {
                            id: "StreamingQualityMissmatch",
                            type: Prompt.Warning,
                            title: (Math.scI18n ? Math.scI18n.t("Streaming quality mismatch") : "Streaming quality mismatch"),
                            message: (Math.scI18n ? Math.scI18n.t("Players must be set to the same streaming quality to instant double.") : "Players must be set to the same streaming quality to instant double."),
                            options: Prompt.Ok,
                        }
                        PlanckGUI.views.prompts.post(messageObject)
                        pStreamingQualityMismatch.translator.state = false
                    }
                }
            }
        }
    }
}
