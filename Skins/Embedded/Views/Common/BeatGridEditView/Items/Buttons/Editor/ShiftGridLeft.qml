import QtQuick 2.15

import '../../../Base'

GridEditButtonDefault {
    objectName: "BeatGridEditor_ShiftGridLeftButton"
    enabled: viewController.currentDeckState.canShiftGridLeft
    onPressedChanged: { if (typeof root !== "undefined" && root && root.scShadowDebug) root.scPerfGridShift = pressed; viewController.setShiftingGridLeft(pressed) }
    text: (Math.scI18n ? Math.scI18n.t("Shift Left") : "Shift Left")
    icon.source: Qt.resolvedUrl("img/previous-beat.png")
}
