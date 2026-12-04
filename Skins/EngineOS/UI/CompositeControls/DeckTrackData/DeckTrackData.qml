import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

import EngineOS.UI.Style 1.0
import EngineOS.UI.CompositeControls 1.0
import EngineOS.UI.Controls 1.0

import UIKit.Elements 1.0

import Planck 1.0

Control {
    id: control

    objectName: "DeckTrackData"

    implicitHeight: 72
    implicitWidth: 300

    Layout.fillWidth: true
    Layout.minimumHeight: 64
    Layout.maximumHeight: 64

    required property PerformanceViewDeckInterface deckView
    required property bool isPortrait

    readonly property PerformanceViewDeckDataInterface deckData: deckView.deckData

    readonly property bool albumArtVisible: PlanckGUI.views.performanceViewController.deckController.albumArtVisible
    readonly property bool libraryViewVisible: PlanckGUI.views.performanceViewController.libraryView?.visible ?? false

    Component {
        id: groupedMainDeckComp

        GroupedMainDeckTrackDataContent {
            deckView: control.deckView
        }
    }

    Component {
        id: groupedMiniDeckComp

        GroupedMiniDeckTrackDataContent {
            deckView: control.deckView
        }
    }

    Component {
        id: splitMainDeckComp

        SplitMainDeckTrackDataContent {
            deckView: control.deckView
        }
    }

    Component {
        id: splitMiniDeckComp

        SplitMiniDeckTrackDataContent {
            deckView: control.deckView
        }
    }

    Component {
        id: portraitDeckComp

        PortraitDeckTrackDataContent {
            deckView: control.deckView
            albumArtVisible: control.albumArtVisible
        }
    }

    readonly property int scGroupMode: deckView.deckGroupMode
    readonly property int scSizeMode: deckView.deckSizeMode
    readonly property bool scGrouped: !isPortrait && scGroupMode === PerformanceViewDeckControllerInterface.Grouped
    readonly property bool scSplit: !isPortrait && scGroupMode === PerformanceViewDeckControllerInterface.Split
    readonly property bool scCanMini: scSplit || (scGrouped && (scSizeMode === PerformanceViewDeckInterface.Mini ||
        (PlanckGUI.views.performanceViewController.deckController && PlanckGUI.views.performanceViewController.deckController.deckViews &&
            PlanckGUI.views.performanceViewController.deckController.deckViews.length > 2)))

    contentItem: Item {
        id: contentHost

        Loader {
            id: mainLoader
            anchors.fill: parent
            active: control.scGrouped || control.scSplit
            visible: active && control.visible && control.scSizeMode === PerformanceViewDeckInterface.Main
            sourceComponent: control.scSplit ? splitMainDeckComp : groupedMainDeckComp
        }

        Loader {
            id: miniLoader
            anchors.fill: parent
            active: control.scCanMini
            visible: active && control.visible && control.scSizeMode === PerformanceViewDeckInterface.Mini
            sourceComponent: control.scSplit ? splitMiniDeckComp : groupedMiniDeckComp
        }

        Loader {
            id: portraitLoader
            anchors.fill: parent
            active: control.isPortrait
            visible: active && control.visible
            sourceComponent: portraitDeckComp
        }
    }

    states: [
        State {
            name: "Portrait"
            when: control.visible && control.isPortrait

            PropertyChanges {
                target: control
                Layout.minimumHeight: control.albumArtVisible ? 320 : 160
                Layout.maximumHeight: control.albumArtVisible ? 320 : 160
            }
        },
        State {
            name: "Grouped_Main"
            when: control.visible &&
                !control.isPortrait &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Grouped &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Main

            PropertyChanges {
                target: control
                Layout.minimumHeight: 48
                Layout.maximumHeight: 48
            }
        },
        State {
            name: "Grouped_Mini"
            when: control.visible &&
                !control.isPortrait &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Grouped &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini

            PropertyChanges {
                target: control
                Layout.minimumHeight: 64
                Layout.maximumHeight: 64
            }
        },
        State {
            name: "Split_Main"
            when: control.visible &&
                !control.isPortrait &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Split &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Main

            PropertyChanges {
                target: control
                Layout.minimumHeight: 80
                Layout.maximumHeight: 80
            }
        },
        State {
            name: "Split_Mini"
            when: control.visible &&
                !control.isPortrait &&
                control.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Split &&
                control.deckView.deckSizeMode === PerformanceViewDeckInterface.Mini

            PropertyChanges {
                target: control
                Layout.minimumHeight: 64
                Layout.maximumHeight: 64
            }
        }
    ]
}
