import QtQuick 2.12
import Planck 1.0

import Embedded

ConditionalEntry {
    property OutputEQViewControllerInterface view: PlanckGUI.views.getOutputEQ()
    active: view

    sourceComponent: ButtonEntry {
        objectName: "OutputEqualizerButtonEntry"
        text: (Math.scI18n ? Math.scI18n.t("Output Equalizer") : "Output Equalizer")
        buttonText: root.scT("Open")
        onClicked: view.show()
    }
}
