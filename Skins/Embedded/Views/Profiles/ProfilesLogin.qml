import QtQuick 2.15

import Planck 1.0
import StateMap 1.0
import "../../Items/Base"

Overlay {
    id: profilesLoginDialog

    property var controller: Planck.librarianController.profilesLoginController
    readonly property bool scSuppressTidalPairing:
        controller.selectedView === ProfilesLoginController.StreamingProviderPairing &&
        String(controller.streamingProvider && controller.streamingProvider.name || "").toUpperCase() === "TIDAL" &&
        (root.scQuiet() || root.scScope !== "tidal")
    shown: controller.showDialog && !scSuppressTidalPairing
    function scDismissTidalPairing() {
        if (scSuppressTidalPairing && controller.showDialog) Qt.callLater(function() {
            // Do not cancel pairing or restore the previous source: this TIDAL
            // browser is the carrier for the selected EngineX service (#224).
            if (profilesLoginDialog.scSuppressTidalPairing) controller.showDialog = false
        })
    }
    onScSuppressTidalPairingChanged: scDismissTidalPairing()
    Connections {
        target: profilesLoginDialog.controller
        function onShowDialogChanged() { profilesLoginDialog.scDismissTidalPairing() }
    }
    onHideRequested: {
        controller.showDialog = false
        controller.selectedView = ProfilesLoginController.Idle
    }
    onShowRequested: controller.showDialog = true

    headerComponent: ProfilesLoginHeader {
        active: shown
    }
    contentComponent: ProfilesLoginContent {
        active: shown
    }
}
