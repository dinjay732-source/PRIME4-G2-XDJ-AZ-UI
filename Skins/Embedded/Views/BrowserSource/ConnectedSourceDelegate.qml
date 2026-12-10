import QtQuick
import QtQuick.Layouts

import Planck
import EngineOS.UI.CompositeControls
import EngineOS.UI.Controls
import EngineOS.UI.Style

import UIKit.Icons as Icons
import UIKit.Elements as Elements
import "../../Items" as Embedded

MouseArea {
    id: connectedSourceDelegate
    objectName: "ConnectedSourceDelegate"
    readonly property var modelIndex: ListView.view.model.index(model.index, 0)
	readonly property bool isSelected: (ListView.view.scFocusKind ? (ListView.view.scFocusKind === "conn" && ListView.view.scFocusRow === model.index) : ListView.isCurrentItem) || pressed
    readonly property bool isCurrent: model.isCurrent

    property alias leftPadding: delegateLayout.anchors.leftMargin
    property alias rightPadding: delegateLayout.anchors.rightMargin

    property int horizontalSpacing: 16
    property int verticalSpacing: 8

    onClicked: {
        if (typeof sourceScreen !== "undefined" && sourceScreen) sourceScreen.startupHold = false
        var ev = parent
        while (ev) {
            if (typeof ev.startupSourceHold !== "undefined") { ev.startupSourceHold = false; break }
            ev = ev.parent
        }
        Planck.librarianController.browserSourceControllerPtr().select(modelIndex)
        var pSel = Planck.getProperty("/GUI/SelectDatabaseSource")
        if (pSel && pSel.translator) pSel.translator.state = false
        var pShow = Planck.getProperty("/GUI/ShowBrowseView")
        if (pShow && pShow.translator) pShow.translator.state = true
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: connectedSourceDelegate.isSelected ? Style.focus02Color : Style.surface02Color
        Behavior on color {
            ColorAnimation {
                duration: Style.colorAnimationDuration
            }
        }

        border {
            color: Style.icon02Color
            width: model.isCurrent ? 2 : 0
        }
    }

    RowLayout {
        id: delegateLayout

        anchors.fill: parent
        spacing: connectedSourceDelegate.horizontalSpacing

        ColumnLayout {
            Layout.fillHeight: true
            Layout.preferredWidth: 64
            spacing: connectedSourceDelegate.verticalSpacing
            visible: !spinner.visible

            ColoredImage {
                objectName: "SourceSelect_ListDelegate_SourceIcon"
                Layout.alignment: Qt.AlignCenter
                Layout.minimumWidth: 48
                Layout.maximumWidth: 48
                Layout.minimumHeight: 48
                Layout.maximumHeight: 48
                source: model.iconUrl
                color: Style.icon02Color
                useOriginal: !model.colorizeIcon
                Behavior on color {
                    ColorAnimation {
                        duration: Style.animationDuration
                    }
                }

                Image {
                    objectName: "QuickSourceMenu_DelegateStatusIcon"
                    id: statusIcon
                    anchors {
                        right: parent.right
                        bottom: parent.bottom
                    }

                    width: 25
                    height: 25
                    source: model.statusIconUrl ?? ""
                }
            }

            Text {
                objectName: "SourceSelect_ListDelegate_ReadOnlyText"
                Layout.alignment: Qt.AlignCenter
                text: model.iconText
                color: Style.font02Color
                font: Style.fontH5
                visible: model.iconText && !progressBar.visible && !model.isDemoDevice && !model.isSamplerDemoDevice
            }

            ProgressBar {
                id: progressBar

                Layout.alignment: Qt.AlignCenter
                Layout.preferredWidth: 56
                height: 8

                value: model.progressNormalisedValue ?? 0.0
                visible: value > 0.0 && value < 1.0
            }
        }

        Item {
            id: spinner
            Layout.fillHeight: true
            Layout.preferredWidth: 64
            visible: model.hasSpinner

            Embedded.Spinner {
                anchors.centerIn: parent
                width: 48
                height: 48
                running: visible
            }
        }

        Elements.BankTag {
            id: connectedSourceBankTag
            Layout.alignment: Qt.AlignCenter

            index: model.bankTag
            inFocus: true
            width: 16
            visible: index > 0
        }

        ColumnLayout {
            Layout.fillHeight: true
            Layout.fillWidth: true
            spacing: connectedSourceDelegate.verticalSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: connectedSourceDelegate.horizontalSpacing

                Text {
                    id: sourceTitle
                    objectName: "SourceSelectTitle"
                    Layout.fillWidth: true
                    Layout.maximumWidth: sourceTitleTextMetrics.width + 8
                    text: model.name
                    color: Style.font02Color
                    font: Style.fontH1
                    elide: Text.ElideMiddle

                    TextMetrics {
                        id: sourceTitleTextMetrics
                        font: sourceTitle.font
                        text: sourceTitle.text
                    }
                }

                OnAirIndicator {
                    objectName: "ConnectedSourceOnAirIndicator"
                    playing: model.hasTrackPlaying
                    visible: playing
                }
            }

            Embedded.ScrollableText {
                objectName: "SourceSelectStatus"
                Layout.fillWidth: true
                Layout.preferredHeight: 16

                visible: text
                text: model.statusText

                color: Style.font02Color
                font: Style.fontH3
                scroll: true
            }
        }

        Item {
            Layout.fillWidth: true
        }

        Icons.Record {
            Layout.preferredHeight: 48
            Layout.preferredWidth: 48
            visible: model.isRecordingDestination

            readonly property bool recordingActive: Planck.recordingViewController &&
                Planck.recordingViewController.state === RecordingViewStateController.Recording
            color: recordingActive ? Style.systemRed01Color : Style.icon02Color
            Behavior on color {
                ColorAnimation {
                    duration: Style.animationDuration
                }
            }
        }

        Row {
            Layout.fillHeight: true

            readonly property int buttonWidth: 48 + delegateLayout.spacing * 2

            Button {
                objectName: "SourceSelect_ListDelegate_Settings_Icon"
                height: parent.height
                width: parent.buttonWidth
                visible: model.actionIconUrl
                icon.source: model.actionIconUrl
                upColor: Style.icon02Color
                onClicked: Planck.librarianController
                    .browserSourceControllerPtr()
                    .action(connectedSourceDelegate.modelIndex)
            }

            Button {
                objectName: "SourceSelect_ListDelegate_EjectButton"
                height: parent.height
                width: parent.buttonWidth
                visible: model.detachIconUrl
                icon.source: model.detachIconUrl
                upColor: Style.icon02Color
                onClicked: Planck.librarianController
                    .browserSourceControllerPtr()
                    .detach(connectedSourceDelegate.modelIndex)
            }

            Button {
                objectName: "SourceSelect_ListDelegate_MassStorageButton"
                height: parent.height
                width: parent.buttonWidth
                visible: model.isMassStorageMode
                icon.source: "qrc:/Skins/UIKit/Icons/MassStorageMode.png"
                upColor: Style.icon02Color
                onClicked: PlanckGUI.views.storageMode.buttonPressed()
            }
        }
    }
}
