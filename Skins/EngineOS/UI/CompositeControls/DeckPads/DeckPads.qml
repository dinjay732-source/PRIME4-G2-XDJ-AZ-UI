import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import EngineOS.UI.Style 1.0
import Embedded
import Planck 1.0

Control {
    id: deckPads

    objectName: "DeckPads"

    implicitWidth: 300

    required property var padsModel
    required property bool decksSwapped
    property bool persistent: false

    readonly property var scPersistentDecks: {
        const p = Planck.getProperty("/GUI/Decks/Decks")
        const e = p && p.translator ? p.translator.entries : null
        const out = []
        if (e && e.length) {
            for (let i = 0; i < e.length; i++) {
                const n = Number(e[i])
                if (n > 0) out.push(n)
            }
        }
        if (out.length) return out
        return Config.audio && Config.audio.numberOfDecks === 4 ? [1, 2, 3, 4] : [1, 2]
    }

    readonly property var scActiveSlots: {
        const m = {}
        const src = deckPads.padsModel || []
        for (let i = 0; i < src.length; i++) m[Number(src[i])] = i
        return m
    }

    property alias backgroundColor: backgroundRect.color

    contentItem: GridLayout {
        columns: 2
        columnSpacing: 2

        layoutDirection: decksSwapped ? Qt.RightToLeft : Qt.LeftToRight
        Repeater {
            objectName: "DeckPadsRepeater"
            model: deckPads.persistent ? deckPads.scPersistentDecks : deckPads.padsModel

            Pads {
                required property int index
                required property var modelData
                readonly property int scDeckNum: Number(modelData)
                readonly property int scSlot: deckPads.persistent
                    ? (deckPads.scActiveSlots[scDeckNum] !== undefined ? deckPads.scActiveSlots[scDeckNum] : -1)
                    : -2

                visible: !deckPads.persistent || scSlot >= 0
                Layout.fillWidth: true
                Layout.preferredWidth: 400
                Layout.row: 0
                Layout.column: deckPads.persistent ? (scSlot >= 0 ? scSlot : 0) : index
                deckIndex: scDeckNum
            }
        }
    }

    background: Rectangle {
        id: backgroundRect
        color: Style.surface03Color
    }
}
