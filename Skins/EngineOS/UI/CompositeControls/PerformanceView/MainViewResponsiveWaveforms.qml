import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

import EngineOS.UI.Style 1.0
import Embedded
import EngineOS.UI.CompositeControls 1.0
import Planck 1.0

Control {
    id: responsiveWaveform
    objectName: "MainViewResponsiveWaveforms"

    required property bool suppressFxPopups

    required property bool hasFullScreenGradient

    required property PerformanceViewControllerInterface control
    readonly property PerformanceViewDeckControllerInterface deckControl: control.deckController
    readonly property PadViewControllerInterface padViewController: control.padViewController

    readonly property int deckGroupMode: deckControl.deckGroupMode
    readonly property bool padsVisible: padViewController && padViewController.visible

    readonly property bool gradientVisible: responsiveWaveform.hasFullScreenGradient &&
        (topDecks.visible || bottomDecks.visible)

    readonly property bool flushSections: Config.device.isPlayer && deckControl.useLayoutProxyDeck

    readonly property bool transparentDeckBackgrounds: responsiveWaveform.gradientVisible ||
        [PerformanceViewDeckInterface.Wave, PerformanceViewDeckInterface.Art].includes(deckControl.deckStyle)

    readonly property bool isWaveDualDeck: topDecks.visible &&
        bottomDecks.visible &&
        deckControl.deckStyle === PerformanceViewDeckInterface.Wave

    readonly property bool isArtDeck: deckControl.deckStyle === PerformanceViewDeckInterface.Art

    readonly property bool isStackedDeckPair: responsiveWaveform.deckControl.useLayoutProxyDeck &&
        topDecks.visible &&
        bottomDecks.visible

    readonly property int stackedWaveformTopMargin: Config.device.isPlayer ? -4 : -2

    property bool padModeSelectVisible: false
    Connections {
        target: padViewController ?? null
        function onPadModeSelectVisibleChanged() {
            responsiveWaveform.padModeSelectVisible = padViewController.isPadModeSelectVisible(
                planckQuickView.screenLocation
            )
        }
    }

    contentItem: ColumnLayout {
        spacing: responsiveWaveform.flushSections ? 0 : 2

        // Barra superiore touch stile AlphaTheta XDJ-AZ (sempre visibile in Performance View)
        Rectangle {
            id: xdjWaveformTopBar
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            visible: (typeof planckQuickView !== "undefined" && planckQuickView) ? planckQuickView.isMainScreen : true
            color: "#090E18"
            border.color: "#1B2536"
            border.width: 1

            readonly property int activeView: (typeof root !== "undefined" && typeof root.scViewActive !== "undefined") ? root.scViewActive : 1
            readonly property QObjProperty pAutoPlay: Planck.getProperty("/Client/Preferences/Profile/Application/AutoPlay")
            readonly property bool isContinue: pAutoPlay && pAutoPlay.translator ? Boolean(pAutoPlay.translator.state) : false
            readonly property var prefsView: (typeof PlanckGUI !== "undefined" && PlanckGUI && PlanckGUI.views) ? PlanckGUI.views.preferencesView : null
            readonly property bool isSmartCue: prefsView ? Boolean(prefsView.smartHeadphoneCue) : false
            readonly property QObjProperty pQuantGrid: Planck.getProperty("/Client/Preferences/Profile/Application/QuantizeToGrid")
            readonly property bool isAutoHotCue: pQuantGrid && pQuantGrid.translator ? (Number(pQuantGrid.translator.index) > 0 || Boolean(pQuantGrid.translator.state)) : false
            readonly property QObjProperty pQuantMaster: Planck.getProperty("/Engine/Master/QuantizeEnabled")
            readonly property bool isAutoCue: pQuantMaster && pQuantMaster.translator ? Boolean(pQuantMaster.translator.state) : false

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                    text: "WAVEFORM"
                    color: "#F2F6FC"
                    font.pixelSize: 15
                    font.bold: true
                    Layout.rightMargin: 6
                }

                // Gruppo 1: 2 DECK | 2/4 DECK | 4 DECK (View 1 | View 3 | View 4)
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: deckRow.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Row {
                        id: deckRow
                        anchors.centerIn: parent
                        spacing: 7
                        Text {
                            text: "2 DECK"
                            color: xdjWaveformTopBar.activeView === 1 ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: if (typeof root !== "undefined" && root.scViewSelect) root.scViewSelect(1) }
                        }
                        Text { text: "|"; color: "#5C6A82"; font.pixelSize: 11 }
                        Text {
                            text: "2/4 DECK"
                            color: xdjWaveformTopBar.activeView === 3 ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: if (typeof root !== "undefined" && root.scViewSelect) root.scViewSelect(3) }
                        }
                        Text { text: "|"; color: "#5C6A82"; font.pixelSize: 11 }
                        Text {
                            text: "4 DECK"
                            color: xdjWaveformTopBar.activeView === 4 ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: if (typeof root !== "undefined" && root.scViewSelect) root.scViewSelect(4) }
                        }
                    }
                }

                Text { text: "|"; color: "#49566E"; font.pixelSize: 13 }

                // Gruppo 2: SINGLE | CONTINUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: contRow.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Row {
                        id: contRow
                        anchors.centerIn: parent
                        spacing: 7
                        Text {
                            text: "SINGLE"
                            color: !xdjWaveformTopBar.isContinue ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: if (xdjWaveformTopBar.pAutoPlay && xdjWaveformTopBar.pAutoPlay.translator) xdjWaveformTopBar.pAutoPlay.translator.state = false }
                        }
                        Text { text: "|"; color: "#5C6A82"; font.pixelSize: 11 }
                        Text {
                            text: "CONTINUE"
                            color: xdjWaveformTopBar.isContinue ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: if (xdjWaveformTopBar.pAutoPlay && xdjWaveformTopBar.pAutoPlay.translator) xdjWaveformTopBar.pAutoPlay.translator.state = true }
                        }
                    }
                }

                // Gruppo 3: SMART CUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: smartCueTxt.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Text {
                        id: smartCueTxt
                        anchors.centerIn: parent
                        text: "SMART CUE"
                        color: xdjWaveformTopBar.isSmartCue ? "#2E9BFF" : "#D4DCE8"
                        font.pixelSize: 11; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: if (xdjWaveformTopBar.prefsView && xdjWaveformTopBar.prefsView.smartHeadphoneCueClicked) xdjWaveformTopBar.prefsView.smartHeadphoneCueClicked()
                    }
                }

                // Gruppo 4: A. HOT CUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: aHotCueTxt.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Text {
                        id: aHotCueTxt
                        anchors.centerIn: parent
                        text: "A. HOT CUE"
                        color: xdjWaveformTopBar.isAutoHotCue ? "#2E9BFF" : "#D4DCE8"
                        font.pixelSize: 11; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (xdjWaveformTopBar.pQuantGrid && xdjWaveformTopBar.pQuantGrid.translator) {
                                if (typeof xdjWaveformTopBar.pQuantGrid.translator.index !== "undefined")
                                    xdjWaveformTopBar.pQuantGrid.translator.index = xdjWaveformTopBar.isAutoHotCue ? 0 : 1
                                else
                                    xdjWaveformTopBar.pQuantGrid.translator.state = !xdjWaveformTopBar.isAutoHotCue
                            }
                        }
                    }
                }

                // Gruppo 5: A. CUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: aCueTxt.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Text {
                        id: aCueTxt
                        anchors.centerIn: parent
                        text: "A. CUE"
                        color: xdjWaveformTopBar.isAutoCue ? "#2E9BFF" : "#D4DCE8"
                        font.pixelSize: 11; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: if (xdjWaveformTopBar.pQuantMaster && xdjWaveformTopBar.pQuantMaster.translator) xdjWaveformTopBar.pQuantMaster.translator.state = !xdjWaveformTopBar.isAutoCue
                    }
                }

                Item { Layout.fillWidth: true }
            }
        }

        Item {
            Layout.preferredHeight: responsiveWaveform.isWaveDualDeck ? 36 : responsiveWaveform.isArtDeck ? 0 : 90
            visible: responsiveWaveform.deckControl.deckStyle !== PerformanceViewDeckInterface.Classic &&
                !planckQuickView.isMainScreen
        }

        Waveforms {
            objectName: "MainViewResponsiveWaveforms_Waveforms"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 400

            control: responsiveWaveform.control.waveformController
            showPerformanceLibrary: responsiveWaveform.control.libraryView &&
                responsiveWaveform.control.libraryView.visible
            decksSwapped: responsiveWaveform.scDecksSwapped
            playheadPosition: responsiveWaveform.control.waveformController.playheadPosition.toFixed(4)
            isPortrait: PlanckGUI.views.isPortrait
            deckStyle: responsiveWaveform.deckControl.deckStyle
        }

        Loader {
            Layout.fillWidth: true

            active: !!responsiveWaveform.padViewController
            visible: active && responsiveWaveform.padViewController.visible

            sourceComponent: DeckPads {
                id: bottomPads
                padsModel: responsiveWaveform.padViewController.bottomPadsIndexes(planckQuickView.screenLocation)
                decksSwapped: responsiveWaveform.scDecksSwapped

                Connections {
                    target: responsiveWaveform.padViewController
                    function onBottomPadsIndexesChanged() {
                        bottomPads.padsModel = responsiveWaveform.padViewController.bottomPadsIndexes(
                            planckQuickView.screenLocation
                        )
                    }
                }
            }
        }

        Loader {
            id: fxView

            Layout.fillWidth: true
            Layout.minimumHeight: 72
            Layout.maximumHeight: Layout.minimumHeight

            active: control.mainFXView && planckQuickView.isMainScreen
            visible: active && control.mainFXView.visible

            sourceComponent: FxView {
                objectName: "ResponsiveUI_fxView"
                suppressPopups: responsiveWaveform.suppressFxPopups
            }
        }

        Decks {
            id: topDecks
            Layout.fillWidth: true
            decksSwapped: responsiveWaveform.scDecksSwapped
            deckViewsModel: responsiveWaveform.deckControl.topDeckViews(planckQuickView.screenLocation)
            isPortrait: PlanckGUI.views.isPortrait

            Connections {
                target: responsiveWaveform.deckControl
                function onDeckViewsChanged() {
                    topDecks.deckViewsModel = responsiveWaveform.deckControl.topDeckViews(
                        planckQuickView.screenLocation
                    )
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 400

            active: PlanckGUI.views.isPortrait && responsiveWaveform.control.libraryView
            visible: active && responsiveWaveform.control.libraryView.visible
            sourceComponent: PerformanceLibrary {}
        }

        Decks {
            id: bottomDecks
            Layout.fillWidth: true
            decksSwapped: responsiveWaveform.scDecksSwapped
            deckViewsModel: responsiveWaveform.deckControl.bottomDeckViews(planckQuickView.screenLocation)
            isPortrait: PlanckGUI.views.isPortrait

            Connections {
                target: responsiveWaveform.deckControl
                function onDeckViewsChanged() {
                    bottomDecks.deckViewsModel = responsiveWaveform.deckControl.bottomDeckViews(
                        planckQuickView.screenLocation
                    )
                }
            }
        }
    }

    background: Rectangle { color: "#000000" }
}
