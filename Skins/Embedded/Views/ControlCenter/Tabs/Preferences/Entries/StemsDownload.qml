import QtQuick 2.12
import Planck 1.0

import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0
import "Base"

PrefsConditionalEntry {
    id: entry
    property StemsProcessorDownloadManager manager: Planck.librarianController.stemsProcessorDownloadManager
    active: false
    sourceComponent: PrefsEntry {
        readonly property bool isRendering: Planck.librarianController.stemsQueueManager &&
            Planck.librarianController.stemsQueueManager.renderStemsQueueCount > 0
        enabled: !isRendering

        text: entry.manager.supportEntryTitle

        ProgressRing {
            id: progressRing
            objectName: "StemsDownloadProgressRing"
            width: 32
            height: 32
            anchors {
                verticalCenter: parent.verticalCenter
                right: button.left
                rightMargin: 24
            }
            visible: entry.manager.isDownloading
            progress: entry.manager.downloadProgress
            backgroundColor: Style.surface03Color
            ringColor: Style.icon01Color
        }

        Text {
            id: progressText
            objectName: "StemsDownloadProgressText"
            anchors {
                verticalCenter: parent.verticalCenter
                right: progressRing.left
                rightMargin: 24
            }
            font: Style.fontH2
            color: Style.font01Color
            visible: entry.manager.isDownloading
            text: `${String(Math.round(entry.manager.downloadProgress * 100))}%`
            verticalAlignment: Text.AlignVCenter
        }

        PrefsEntryButton {
            id: button
            objectName: "EntryButton"
            anchors {
                right: parent.right
                rightMargin: 24
                verticalCenter: parent.verticalCenter
            }
            implicitWidth: Math.max(
                PrefsComponentSizes.ListEntryButton.Default,
                Math.max(
                    implicitBackgroundWidth + leftInset + rightInset,
                    implicitContentWidth + leftPadding + rightPadding
                )
            )
            text: entry.manager.supportButtonAction
            onClicked: entry.manager.onSupportButtonClicked()
        }

        Component.onCompleted: entry.manager.isStemsProcessorAvailable()
    }
}
