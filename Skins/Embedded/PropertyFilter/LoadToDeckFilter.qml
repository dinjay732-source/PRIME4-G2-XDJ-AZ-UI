import QtQuick 2.9
import StateMap 1.0
import Planck 1.0

Item {
    property int deckIndex
    readonly property bool isValidDeck: deckIndex >= 1
    readonly property bool songLoading: isValidDeck &&
        Planck.getProperty("/Engine/Deck%1/Track/SongLoading".arg(deckIndex)).translator.state
    readonly property bool songLoaded: Planck.getProperty("/Engine/Deck%1/Track/SongLoaded".arg(deckIndex)).translator
        .state
    readonly property bool line: isValidDeck &&
        Planck.getProperty("/Engine/Mixer/Channel%1/Line".arg(deckIndex)).translator.state
    readonly property bool lockLine: line && !Config.device.hasHybridMode

    QmlPropertyFilter {
        filterProperty: Planck.getProperty("/Client/Librarian/LoadToDeck%1".arg(deckIndex))
        active: songLoading || lockLine || root.scDeckLocked(deckIndex)
    }
    QmlPropertyFilter {
        filterProperty: Planck.getProperty("/Client/Librarian/AddToPrepareArea")
        active: songLoading
    }
}
