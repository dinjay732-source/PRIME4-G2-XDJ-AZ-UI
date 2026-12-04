import QtQuick 2.0
import StateMap 1.0
import EngineOS.UI.Style 1.0

Rectangle {
    readonly property bool isListening: previewItem.isListening
    readonly property QObjProperty pPercentageComplete: Planck.getProperty(
        "/Client/Librarian/Preview/PercentageComplete"
    )
    readonly property real percentageComplete: isListening && pPercentageComplete && pPercentageComplete.translator
        ? pPercentageComplete.translator.value
        : 0

    anchors.left: albumArtImageItem.right
    width: {
        // Note because this confused me: This is a normalised value (0 - 1), not actually a percentage
        let percentage = 0
        if (row.isDownloading) {
            percentage = row.downloadProgress
        } else if (isListening) {
            percentage = percentageComplete
        } else if (row.isOfflineDownloading) {
            percentage = row.offlineDownloadProgress
        } else if (row.isRenderingStems) {
            percentage = row.stemsRenderProgress
        }
        ;(parent.width - x) * percentage
    }
    Behavior on width {
        NumberAnimation {
            duration: 30
        }
    }
    height: parent.height
    color: row.isDownloading
        ? Style.focus01Color
        : isListening
          ? Style.activeFauxOpacityColor
          : row.isOfflineDownloading
            ? Style.alpha(Style.systemMagenta01Color, 0.2)
            : row.stemState === 2 ? Qt.darker(Style.systemBlue01Color, 1.2)
              : Style.activeFauxOpacityColor
    visible: (isListening && percentageComplete > 0 && row.isCurrentRow) ||
        row.isDownloading || row.stemState === 2 ||
        row.isOfflineDownloading
}
