import QtQuick 2.15

import '../../../Base'

GridEditButtonDefault {
    objectName: "BeatGridEditor_ShiftDownbeatRightButton"
    enabled: viewController.currentDeckState.canShiftDownbeatRight
    onClicked: viewController.shiftDownbeatForwards()
    text: (Math.scI18n ? Math.scI18n.t("Downbeat Right") : "Downbeat Right")
    icon.source: Qt.resolvedUrl("img/shiftdownbeat-forward.png")
}
