import QtQuick 2.15
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    active: Planck.logDumper.enabled
    sourceComponent: PrefsButtonEntry {
        text: (Math.scI18n ? Math.scI18n.t("Debug Information") : "Debug Information")
        buttonText: (Math.scI18n ? Math.scI18n.t("Save to Source") : "Save to Source")
        enabled: Planck.logDumper.dumpPossible
        onClicked: Planck.logDumper.dump()

        Connections {
            target: Planck.logDumper
            function onDumpComplete(success, path) {
                let messageObject = {
                    id: "DumpComplete",
                    title: `Save ${success ? "completed" : "failed"}`,
                    message: success
                        ? `Debug information has been saved to source drive as ${path}.`
                        : `Failed to save the debug information to ${path}.`,
                    options: Prompt.Ok,
                }
                PlanckGUI.views.prompts.post(messageObject)
            }
        }
    }
}
