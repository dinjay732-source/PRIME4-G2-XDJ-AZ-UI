import QtQuick 2.12
import Planck 1.0
import "Base"

PrefsConditionalEntry {
    readonly property FxSettingsViewInterface view: PlanckGUI.views.fxSettings
    active: view && Config.device.hasFavouriteFx
    sourceComponent: SwitchEntry {
        text: (Math.scI18n ? Math.scI18n.t("Mirror Favorite FX Banks") : "Mirror Favorite FX Banks")
        checked: view.mirrorFxBanks
        onClicked: view.mirrorFxBanks = !view.mirrorFxBanks
    }
}
