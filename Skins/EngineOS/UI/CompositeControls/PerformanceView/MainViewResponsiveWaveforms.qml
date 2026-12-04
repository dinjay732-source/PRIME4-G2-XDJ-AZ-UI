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
    readonly property bool scDecksSwapped: deckControl.decksSwapped || (typeof root !== "undefined" && !!root && !!root.scPairedSwap)
    readonly property bool padsVisible: padViewController && padViewController.visible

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
        spacing: 2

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
