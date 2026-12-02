import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import EngineOS.UI.CompositeControls 1.0
import EngineOS.UI.Style 1.0

import Planck 1.0

Control {
    id: control

    objectName: "DeckPerformanceData"

    Layout.fillWidth: true
    Layout.minimumHeight: 36
    Layout.maximumHeight: 36

    required property PerformanceViewDeckInterface deckView
    required property bool isPortrait

    Component {
        id: contentComp

        DeckPerformanceDataContent {
            deckView: control.deckView
        }
    }

    Component {
        id: portraitContentComp

        PortraitDeckPerformanceDataContent {
            deckView: control.deckView
        }
    }

    contentItem: Loader {
        id: contentLoader
        visible: control.opacity !== 0 && (control.deckView.deckData.songLoaded || (typeof root !== "undefined" && root && root.scShadowVisible && root.scShadowVisible(control.deckView.deckData.deckIndex)))
        sourceComponent: contentComp
    }

    background: Rectangle {
        color: Style.surface01Color
    }

    states: [
        State {
            name: "Portrait"
            when: control.visible && control.isPortrait

            PropertyChanges {
                target: control
                Layout.minimumHeight: 128
                Layout.maximumHeight: 128
            }
            PropertyChanges {
                target: contentLoader
                sourceComponent: portraitContentComp
            }
        }
    ]
}
