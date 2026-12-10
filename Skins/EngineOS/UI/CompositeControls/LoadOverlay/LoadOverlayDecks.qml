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

    // Auto-load on first encoder press onto the first free/paused visible deck
    function autoLoadFirstFreeDeck() {
        if (!loadOverlayDecks.visible || !repeater || repeater.count === 0) return
        var chosenItem = null
        var chosenDeck = 0
        var fallbackItem = null
        var fallbackDeck = 0

        for (var i = 0; i < repeater.count; i++) {
            var it = repeater.itemAt(i)
            if (!it || !it.visible || !it.view) continue
            var d = it.view.deckIndex
            if (d < 1 || d > 4) continue
            var pLoaded = Planck.getProperty("/Engine/Deck" + d + "/Track/SongLoaded")
            var pPlay = Planck.getProperty("/Engine/Deck" + d + "/PlayState")
            var isLoaded = !!(pLoaded && pLoaded.translator && pLoaded.translator.state)
            var isPlaying = !!(pPlay && pPlay.translator && pPlay.translator.state)
            if (!fallbackItem) { fallbackItem = it; fallbackDeck = d }
            if (!isLoaded) { chosenItem = it; chosenDeck = d; break }
            if (!isPlaying && !chosenItem) { chosenItem = it; chosenDeck = d }
        }

        var targetIt = chosenItem || fallbackItem
        var targetD = chosenDeck || fallbackDeck
        if (!targetIt || targetD < 1) return

        if (targetIt.view && typeof targetIt.view.load === "function") {
            targetIt.view.load()
        } else if (loadOverlayDecks.view && typeof loadOverlayDecks.view.loadToDeck === "function") {
            loadOverlayDecks.view.loadToDeck(targetD)
        } else if (typeof targetIt.clicked === "function") {
            targetIt.clicked()
        } else {
            for (var c = 0; c < targetIt.children.length; c++) {
                if (typeof targetIt.children[c].clicked === "function") {
                    targetIt.children[c].clicked(null)
                    break
                }
            }
            var pLoadCmd = Planck.getProperty("/Engine/Deck" + targetD + "/Load")
            if (pLoadCmd && pLoadCmd.translator) pLoadCmd.translator.state = true
        }
    }

    onVisibleChanged: {
        if (visible) Qt.callLater(autoLoadFirstFreeDeck)
    }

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
