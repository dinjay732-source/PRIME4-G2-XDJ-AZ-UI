import QtQuick 2.0
import Planck 1.0
import EngineOS.UI.Style 1.0
import "../../../../Items"

Item {
    readonly property int scStems: row.stemState !== undefined ? row.stemState : (row.modelData.stems || 0)
	readonly property bool isStemmed: scStems === 3
    readonly property bool renderingInProgress: scStems === 2
    readonly property bool inStemsQueue: scStems === 1
    width: 24
    height: 24
    visible: (typeof root !== "undefined" && root && root.scIsAZ04 ? (Planck.hasStemsPreRenderedPlayback() || (!!row.modelData.isDemoTrack && Config.device.hasDemoContentPreRenderedStems)) : true) && scStems !== 0

    ColoredImage {
        id: image
        objectName: "StemsIcon"
        width: 24
        height: 24
        anchors.centerIn: parent
        visible: isStemmed || inStemsQueue
        color: isStemmed ? Style.icon01Color : Style.disabled01Color
        source: Qt.resolvedUrl("../img/icon_stems_rendered.png")
    }

    Spinner {
        id: spinner
        width: 24
        height: 24
        anchors.centerIn: parent
        visible: renderingInProgress
        running: renderingInProgress
    }
}
