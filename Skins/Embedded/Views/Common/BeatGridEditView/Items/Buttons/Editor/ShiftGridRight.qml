import QtQuick 2.15

import '../../../Base'

GridEditButtonDefault {
    objectName: "BeatGridEditor_ShiftGridRightButton"
    enabled: viewController.currentDeckState.canShiftGridRight
    onPressedChanged: { if (typeof root !== "undefined" && root && root.scShadowDebug) root.scPerfGridShift = pressed; viewController.setShiftingGridRight(pressed) }
    text: (Math.scI18n ? Math.scI18n.t("Shift Right") : "Shift Right")
    icon.source: Qt.resolvedUrl("img/next-beat.png")
}
