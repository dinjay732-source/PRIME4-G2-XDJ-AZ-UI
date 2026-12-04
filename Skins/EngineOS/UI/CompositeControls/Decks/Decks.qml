import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import EngineOS.UI.Style 1.0
import EngineOS.UI.CompositeControls 1.0

import Planck 1.0

Control {
    id: control

    objectName: "Decks"

    required property bool decksSwapped
    required property var deckViewsModel
    required property bool isPortrait

    readonly property int deckViewsCount: deckViewsModel && deckViewsModel.length
    readonly property bool padsVisible: PlanckGUI.views.performanceViewController.padViewController?.visible ?? false

    property alias backgroundColor: backgroundRect.color

    readonly property bool useLayoutProxyDeck: PlanckGUI.views.performanceViewController.deckController
        .useLayoutProxyDeck

    readonly property bool isArtMiniDualDeck: deckViewsCount > 0 &&
        deckViewsModel[0].deckLayout === PerformanceViewDeckInterface.ArtMini
    leftPadding: isArtMiniDualDeck ? 92 : 0
    rightPadding: isArtMiniDualDeck ? 92 : 0

    visible: deckViewsModel.some(view => view.deckData.visible)

    contentItem: GridLayout {
        id: gridLayout

        columnSpacing: 2
        rowSpacing: 0
        columns: 2

        layoutDirection: {
            if (control.deckViewsModel.length >= 2) {
                const deck1 = control.deckViewsModel[0]
                const deck2 = control.deckViewsModel[1]
                const onlyDeck2Visible = !deck1.deckData.visible && deck2.deckData.visible
                return planckQuickView.isLeftScreen || onlyDeck2Visible || control.decksSwapped
                    ? Qt.RightToLeft
                    : Qt.LeftToRight
            } else {
                return Qt.LeftToRight
            }
        }

        Repeater {
            objectName: "Decks_Repeater"

            model: control.deckViewsCount

            ColumnLayout {
                id: deckLayout
                objectName: "Deck_Layout"

                required property int index
                readonly property PerformanceViewDeckInterface deckView: control.deckViewsModel[index]
                readonly property PerformanceViewDeckDataInterface deckData: deckView.deckData

                visible: deckData.visible

                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                Deck {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 400

                    deckView: deckLayout.deckView
                    isPortrait: control.isPortrait
                }

                Loader {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 400

                    active: control.padsVisible &&
                        deckLayout.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Split &&
                        !Config.device.hasSideScreens &&
                        !control.useLayoutProxyDeck &&
                        PlanckGUI.views.performanceViewController.layoutController.layoutType !==
                            PerformanceViewLayoutControllerInterface.SingleDeck
                    visible: active &&
                        deckLayout.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini

                    sourceComponent: DeckPads {
                        padsModel: [deckLayout.deckData.deckIndex]
                        decksSwapped: control.decksSwapped
                        backgroundColor: control.backgroundColor
                    }
                }
            }
        }
    }

    background: Rectangle {
        id: backgroundRect
        color: Style.surface03Color
    }
}
