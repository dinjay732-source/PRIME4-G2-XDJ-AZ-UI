import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import EngineOS.UI.Style 1.0
import EngineOS.UI.CompositeControls 1.0

import Planck 1.0

Control {
    id: deckTabs

    objectName: "DeckTabs"

    implicitWidth: 300
    implicitHeight: 80

    required property DecksTabBarViewControllerInterface viewController
    required property PerformanceViewDeckControllerInterface deckController
    readonly property int currentDeckNumber: viewController.currentDeckNumber
    readonly property bool decksSwapped: deckController && deckController.decksSwapped

    property bool isTouchable: true

    contentItem: RowLayout {
        layoutDirection: decksSwapped ? Qt.RightToLeft : Qt.LeftToRight

        spacing: 2

        Repeater {
            model: {
                const beatGridEditor = PlanckGUI.views.beatGridEditor(planckQuickView.screenLocation)
                const labels = beatGridEditor ? beatGridEditor.deckLabels() : []
                const deck = l => { const m = viewController.getDeckTabViewModel(l); return m ? m.deckNumber : 0 }
                return typeof root !== "undefined" && root && root.scFourDeckRole ? labels.slice().sort((a, b) => deck(a) - deck(b)) : labels
            }

            Loader {
                id: microDeckLoader

                readonly property DeckTabViewModel viewModel: viewController.getDeckTabViewModel(modelData)

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 400

                active: viewModel && viewModel.visible
                visible: active

                sourceComponent: MicroDeck {
                    id: microDeck

                    readonly property PerformanceViewDeckInterface deckView: deckTabs.deckController.deckViews[
                        microDeckLoader.viewModel.deckNumber - 1
                    ]

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    selected: deckTabs.currentDeckNumber === microDeckLoader.viewModel.deckNumber
                    deckIndex: microDeckLoader.viewModel.deckNumber
                    activeDeck: microDeckLoader.viewModel.activeDeck
                    deckLoaded: microDeck.deckView.deckData.songLoaded
                    lineIn: microDeck.deckView.deckData.lineInEnabled
                    computer: microDeck.deckView.computer
                    loadedDeckAlbumArtPath: microDeck.deckView.artistSongView.albumArtPath
                    loadedDeckSongName: microDeck.deckView.artistSongView.songName
                    loadedDeckSongPosition: microDeck.deckView.deckData.songPosition

                    headerTextVisible: width < 400
                    contentTextVisible: !headerTextVisible
                    albumArtVisible: !headerTextVisible

                    greyOut: typeof root !== "undefined" && root && root.scFourDeckRole ? root.scDeckLocked(microDeckLoader.viewModel.deckNumber) : !microDeckLoader.viewModel.activeDeck && !deckTabs.isTouchable

                    TapHandler {
                        enabled: deckTabs.isTouchable
                        onTapped: deckTabs.viewController.selectDeck(deckIndex)
                    }
                }
            }
        }
    }

    background: Rectangle {
        color: Style.surface01Color
    }
}
