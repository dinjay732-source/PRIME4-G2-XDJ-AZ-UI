import QtQuick 2.15

import '../../../Base'

GridEditButtonDefault {
    objectName: "BeatGridEditor_ShiftGridRightButton"
    enabled: viewController.currentDeckState.canShiftGridRight
    onPressedChanged: viewController.setShiftingGridRight(pressed)
    text: (Math.scI18n ? Math.scI18n.t("Shift Right") : "Shift Right")
    icon.source: Qt.resolvedUrl("img/next-beat.png")
}
