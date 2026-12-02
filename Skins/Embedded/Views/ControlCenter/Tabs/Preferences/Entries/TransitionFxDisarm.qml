import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    readonly property TransitionFxViewInterface view: PlanckGUI.views.transitionFx
    active: Config.audio.fx.hasTransitionFx && !Config.device.hasHardwareFaderFxButtons && view

    sourceComponent: SwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Disarm After Trigger") : "Disarm After Trigger")
        checked: view.disarmAfterTrigger
        onClicked: view.disarmAfterTrigger = !view.disarmAfterTrigger
    }
}
