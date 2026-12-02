import QtQuick 2.15
import QtQuick.Layouts 1.15

import '../../../Base'

GridEditButtonBase {
    objectName: "BeatGridEditor_TapTempoButton"
    Layout.preferredWidth: 245
    enabled: viewController.currentDeckState.canTapTempo
    onPressed: viewController.tapTempo()
    text: (Math.scI18n ? Math.scI18n.t("Tap Tempo") : "Tap Tempo")
    icon.source: Qt.resolvedUrl("img/tap.png")
}
