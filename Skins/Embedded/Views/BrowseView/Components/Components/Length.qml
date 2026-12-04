import QtQuick 2.0
import EngineOS.UI.Style 1.0

Text {
    horizontalAlignment: Text.AlignRight
    text: {
        if (row.isDownloading) {
            "Downloading " + String(Math.round(row.downloadProgress * 100)) + "%"
        } else if (row.isPreparingDownload) {
            ;("Download Queued")
        } else if (previewItem.isListening && row.isCurrentRow) {
            currentTime
        } else if (row.isOfflineDownloading) {
            "Downloading " + String(Math.round(row.offlineDownloadProgress * 100)) + "%"
        } else if (row.scStem) {
			root.scStemText(row.scStem, row.stemsRenderProgress, root.scStemLeft)
		} else if (row.isRenderingStems) {
            "Rendering " + String(Math.round(row.stemsRenderProgress * 100)) + "%"
        } else {
            row.modelData.length || ""
        }
    }
    color: playedThisSession || !trackLoadPossible || !trackLoadPermitted ? rowColor : Style.font02Color
    visible: !trackList.isFileSystemList
    textFormat: Text.PlainText
}
