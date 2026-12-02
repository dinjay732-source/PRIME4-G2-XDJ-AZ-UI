import QtQuick 2.12
import Planck 1.0
import "Base"

CCConditionalEntry {
    readonly property TransitionFxViewInterface view: PlanckGUI.views.transitionFx
    active: Config.audio.fx.hasTransitionFx && !Config.device.hasHardwareFaderFxButtons && view

    sourceComponent: CCButtonEntry {
        text: (Math.scI18n ? Math.scI18n.t("Fader Echo") : "Fader Echo")
        icon.source: "qrc:/Skins/UIKit/Icons/Faderecho.png"
        checked: view.enabled
        onClicked: view.enabled = !view.enabled
    }
}
