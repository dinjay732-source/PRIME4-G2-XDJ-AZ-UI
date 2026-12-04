import QtQuick 2.15

import '../../../Base'

GridEditButtonDefault {
    objectName: "BeatGridEditor_ShiftDownbeatLeftButton"
    enabled: viewController.currentDeckState.canShiftDownbeatLeft
    onClicked: { if (typeof root !== "undefined" && root && root.scShadowDebug) root.scPerfGridMut++; viewController.shiftDownbeatBackwards() }
    text: (Math.scI18n ? Math.scI18n.t("Downbeat Left") : "Downbeat Left")
    icon.source: Qt.resolvedUrl("img/shiftdownbeat-backward.png")
}
