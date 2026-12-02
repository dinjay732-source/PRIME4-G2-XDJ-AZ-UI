import QtQuick 2.12
import Planck 1.0
import EngineOS.UI.Style 1.0
import UIKit.Elements 1.0
import UIKit.Icons 1.0
import UIKit.Compounds 1.0

StatusBarButton {
    id: transitionFXButton
    objectName: "StatusBar_TransitionFxButton"

    dividerVisible: true

    readonly property TransitionFxViewInterface transitionFx: PlanckGUI.views.transitionFx
    property bool active: Config.audio.fx.hasTransitionFx && transitionFx.enabled

    iconSize: 48

    iconItem: Faderecho {}

    foregroundColor: active || pressed ? Style.active01Color : Style.icon02Color

    visible: Config.audio.fx.hasTransitionFx && transitionFx && !Config.ui.hasTransitionFxSelectionPopup && (typeof root === "undefined" || !root || root.scHasMixer)
    checked: active
    onClicked: transitionFx.enabled = !transitionFx.enabled
}
