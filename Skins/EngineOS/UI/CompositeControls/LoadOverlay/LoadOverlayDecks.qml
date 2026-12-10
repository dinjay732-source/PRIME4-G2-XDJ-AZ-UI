import QtQuick 2.15
import QtQuick.Layouts 1.15

import EngineOS.UI.CompositeControls 1.0

import Planck 1.0

RowLayout {
    id: loadOverlayDecks

    implicitHeight: 180
    implicitWidth: 500

    spacing: 32

    required property LoadOverlayViewInterface view

    Item {
        Layout.fillWidth: true
        visible: repeater.count === 2 || !!(typeof root !== "undefined" && root && root.scFourDeckRole)
    }

    Repeater {
        id: repeater
        objectName: "LoadOverlayDecksRepeater"

        model: view.deckInfoViews

        LoadOverlayDeck {
            Layout.fillHeight: true
            Layout.fillWidth: true
            Layout.maximumWidth: 300

            required property DeckInfoViewInterface modelData
            view: modelData
            visible: modelData.visible && !(typeof root !== "undefined" && root && root.scFourDeckRole && root.scDeckLocked(modelData.deckIndex))
        }
    }

    Item {
        Layout.fillWidth: true
        visible: repeater.count === 2 || !!(typeof root !== "undefined" && root && root.scFourDeckRole)
    }
}
