import QtQuick 2.15

import '../../../Base'

GridEditButtonDefault {
    objectName: "BeatGridEditor_DecreaseBpmButton"
    enabled: viewController.currentDeckState.canDecreaseBpm
    onPressedChanged: viewController.setDecreasingBpm(pressed)
    text: (Math.scI18n ? Math.scI18n.t("Decrease BPM") : "Decrease BPM")
    icon.source: Qt.resolvedUrl("img/minus.png")
}
