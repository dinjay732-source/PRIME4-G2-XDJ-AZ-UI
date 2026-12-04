import QtQuick 2.15

import '../../../Base'

GridEditButtonDefault {
    objectName: "BeatGridEditor_IncreaseBpmButton"
    enabled: viewController.currentDeckState.canIncreaseBpm
    onPressedChanged: { if (pressed && typeof root !== "undefined" && root && root.scShadowDebug) root.scPerfGridMut++; viewController.setIncreasingBpm(pressed) }
    text: (Math.scI18n ? Math.scI18n.t("Increase BPM") : "Increase BPM")
    icon.source: Qt.resolvedUrl("img/plus.png")
}
