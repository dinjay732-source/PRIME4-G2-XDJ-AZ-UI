import QtQuick 2.0
import airQuick 1.0
import StateMap 1.0
import Planck 1.0
import EngineOS.UI.Style 1.0

import Embedded

OverlayBase {
    id: recordingView
    objectName: "RecordingView"

    pShow: Planck.getProperty("/GUI/RecordingView")

    readonly property int recState: Planck.recordingViewController.state
    readonly property bool normalising: recState === RecordingViewStateController.Normalising
    property QObjProperty pFileName: Planck.getProperty("/Engine/Mixer/Recorder/FileName")

    AIRMouseEventBlocker {}
    Keys.enabled: !normalising

    function fireEvent(event) {
        Planck.recordingViewController.processEvent(event)
    }

    onShownChanged: {
        if (shown) {
            fireEvent(RecordingViewStateController.Open)
        } else {
            fireEvent(RecordingViewStateController.Close)
        }
    }

    Connections {
        target: Planck.recordingViewController
        function onBackShouldClose() {
            recordingView.hide()
        }
    }

    AIRFont {
        id: titleFont
        family: root.robotoRegularFontLoader.name
        capitalization: Font.AllUppercase
        pointSizeF: 25
    }

    Rectangle {
        anchors.fill: parent
        color: Style.surface01Color
    }

    Rectangle {
        id: titleBar
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: 115

        color: Style.surface01Color

        MouseArea {
            id: backArrow
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }
            width: 100
            visible: !normalising

            onClicked: {
                fireEvent(RecordingViewStateController.Back)
            }

            ColoredImage {
                anchors {
                    right: parent.right
                    rightMargin: 25
                    verticalCenter: parent.verticalCenter
                }

                source: Qt.resolvedUrl("img/chevron_back.png")
                color: backArrow.pressed ? Style.active01Color : Style.icon01Color
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                    }
                }
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 21

            Item {
                id: titleIcon

                anchors.verticalCenter: parent.verticalCenter
                width: 36
                height: 36

                readonly property bool recordingActive: recordingView.recState ===
                    RecordingViewStateController.Recording
                ColoredImage {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("img/icon_title_active.png")
                    opacity: parent.recordingActive ? 1 : 0
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 100
                        }
                    }
                    color: Style.systemRed01Color
                }

                ColoredImage {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("img/icon_title_inactive.png")
                    opacity: parent.recordingActive ? 0 : 1
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 100
                        }
                    }
                    color: Style.icon02Color
                }
            }

            Text {
                objectName: "RecordingView_TitleText"
                anchors.verticalCenter: parent.verticalCenter

                text: (Math.scI18n ? Math.scI18n.t("Record") : "Record")
                font: titleFont.font
                color: Style.font02Color
            }
        }

        DialogCloseButton {
            objectName: "RecordingView_CloseButton"
            anchors {
                top: parent.top
                right: parent.right
            }
            visible: !normalising
            onClicked: recordingView.hide()
        }
    }

    Component {
        id: mainViewComponent
        RecMainView {
            recState: recordingView.recState
            onButtonClicked: fireEvent(action)
        }
    }

    Component {
        id: destinationSelectComponent
        RecDestinationSelect {}
    }

    Component {
        id: saveRecordingComponent
        EmbeddedTextInputLayout {
            label: (Math.scI18n ? Math.scI18n.t("Save as...") : "Save as...")
            placeholder: pFileName.translator.string
            text: ""

            optionComponent: RecordingNormalisationSwitch {}

            validator: function (value) {
                return !value.match(/[\\/:*?"<>|]/)
            }

            onCancelled: fireEvent(RecordingViewStateController.Cancel)
            onDone: text => {
                pFileName.translator.string = text
                fireEvent(RecordingViewStateController.OK)
            }

            Component.onCompleted: forceActiveFocus()
        }
    }

    Component {
        id: clearPromptComponent
        RecDialog {
            iconUrl: Qt.resolvedUrl("img/icon_large_error.png")
            title: (Math.scI18n ? Math.scI18n.t("Warning") : "Warning")
            message: (Math.scI18n ? Math.scI18n.t("Are you sure you want to discard the recording?") : "Are you sure you want to discard the recording?")

            leftButton.title: (Math.scI18n ? Math.scI18n.t("No") : "No")
            leftButton.onClicked: fireEvent(RecordingViewStateController.Cancel)

            rightButton.title: (Math.scI18n ? Math.scI18n.t("Yes") : "Yes")
            rightButton.onClicked: fireEvent(RecordingViewStateController.OK)
        }
    }

    Component {
        id: resultComponent
        RecDialog {
            readonly property string errorMessage: Planck.recordingViewController.errorMessage()
            readonly property bool success: errorMessage === ""
            readonly property bool wasCanceled: Planck.recordingViewController.wasNormalisationCanceled()
            iconUrl: success ? Qt.resolvedUrl("img/icon_large_success.png") : Qt.resolvedUrl("img/icon_large_error.png")
            title: {
                if (success) {
                    ;("Success")
                } else {
                    wasCanceled ? "Info" : "Error"
                }
            }
            message: success ? (Math.scI18n ? Math.scI18n.t("Your recording was saved to the destination") : "Your recording was saved to the destination") : errorMessage

            leftButton.visible: false
            rightButton.title: (Math.scI18n ? Math.scI18n.t("OK") : "OK")
            rightButton.onClicked: {
                resultTimer.stop()
                fireEvent(RecordingViewStateController.OK)
            }

            Timer {
                id: resultTimer
                running: true
                interval: 10000
                onTriggered: {
                    if (recordingView.visible) {
                        fireEvent(RecordingViewStateController.OK)
                    }
                }
            }
        }
    }

    Component {
        id: normalisingComponent
        RecDialog {
            readonly property RecordingNormalisationViewInterface view: PlanckGUI.views.recordingNormalisationView
            title: (Math.scI18n ? Math.scI18n.t("Maximizing Recording Volume") : "Maximizing Recording Volume")
            message: "(Do not remove drive or shut down the unit)"
            leftButton.visible: false
            rightButton.title: (Math.scI18n ? Math.scI18n.t("Cancel") : "Cancel")
            rightButton.onClicked: fireEvent(RecordingViewStateController.CancelNormalization)
            progressBar.active: !!view
            progress: view ? view.normalisationProgress : 0.0
        }
    }

    Rectangle {
        anchors {
            top: titleBar.bottom
            topMargin: 4
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }

        color: titleBar.color

        Item {
            id: componentContainer
            anchors.fill: parent

            Loader {
                id: componentLoader
                anchors.fill: parent

                readonly property Component next: {
                    switch (recState) {
                        case RecordingViewStateController.DriveSelect:
                            destinationSelectComponent
                            break

                        case RecordingViewStateController.Ready:
                        case RecordingViewStateController.Recording:
                        case RecordingViewStateController.Paused:
                        case RecordingViewStateController.Stopped:
                            mainViewComponent
                            break

                        case RecordingViewStateController.FilenamePrompt:
                            saveRecordingComponent
                            break

                        case RecordingViewStateController.ClearPrompt:
                            clearPromptComponent
                            break

                        case RecordingViewStateController.Result:
                            resultComponent
                            break

                        case RecordingViewStateController.Normalising:
                            normalisingComponent
                            break

                        default:
                            console.warn("Unimplemented RecordingViewStateController::State:", recState)
                            break
                    }
                }

                onNextChanged: {
                    if (next !== sourceComponent) {
                        nextComponentAnimation.restart()
                    }
                }

                function loadNext() {
                    sourceComponent = next
                }
            }

            SequentialAnimation {
                id: nextComponentAnimation

                NumberAnimation {
                    target: componentContainer
                    property: "opacity"
                    to: 0
                    duration: 100
                    easing.type: Easing.InOutSine
                }

                ScriptAction {
                    script: componentLoader.loadNext()
                }

                NumberAnimation {
                    objectName: "RecordingView_NumberAnimation"
                    target: componentContainer
                    property: "opacity"
                    to: 1
                    duration: 100
                    easing.type: Easing.InOutSine
                }
            }
        }
    }
}
