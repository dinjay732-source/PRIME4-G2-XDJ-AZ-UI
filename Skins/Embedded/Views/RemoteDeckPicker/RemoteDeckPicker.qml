import QtQuick 2.0
import Planck 1.0
import StateMap 1.0
import airQuick 1.0
import Network 1.0

import Embedded
import Common

OverlayWithHeader {
    id: selectionDialog

    pShow: Planck.getProperty("/GUI/ShowRemoteDeckPicker")
    property QObjProperty pContext: Planck.getProperty("/Client/Librarian/DevicesController/RemoteDeckPickerContext")
    property int context: pContext && pContext.translator ? pContext.translator.unnormalized : 0
    readonly property int targetDeck: Planck.getProperty(
        "/Client/Librarian/DevicesController/RemoteDeckPickerTargetDeck"
    ).translator.unnormalized

    headline: {
        switch (context) {
            case RemoteDeckPickerContext.InstantDouble:
                return "INSTANT DOUBLE"
            case RemoteDeckPickerContext.KeySync:
                return "KEY SYNC"
            default:
                return ""
        }
    }

    readonly property string playerName: Planck.getProperty("/Client/Preferences/Player").translator.string
    readonly property QObjProperty pCurrentDeviceName: Planck.getProperty(
        "/Client/Librarian/DevicesController/CurrentDeviceName"
    )
    readonly property string currentDeviceName: pCurrentDeviceName && pCurrentDeviceName.translator
        ? pCurrentDeviceName.translator.string
        : ""
    readonly property string sourceString: currentDeviceName.length ? currentDeviceName : "No source selected"
    decorator: "PLAYER %1: %2".arg(playerName).arg(sourceString)

    // EngineX: Instant Double on the player boards, 2 Decks and 4 Decks (GlobalAssignmentConfig.scInstantDoubleAction).
    property Item scSelection: null
    readonly property var scIdProps: [1, 2, 3, 4].map(n => Planck.createProperty("EngineXInstantDouble" + n, false, 3))
        .concat([Planck.createProperty("EngineXInstantDoubleHow", 0.0, 0)])
    readonly property QObjProperty pScIdHow: scIdProps ? Planck.getProperty("/GUI/Scripted/EngineXInstantDoubleHow") : null
    // The unit's own decks in the 4-deck layout ("13", "24"; "" in any other): its other slots hold the
    // silent copies, as the hook's MASTER rule tells them apart. Never the file: a copy of a track on this
    // unit's own stick is that very file (stream-sync resolveNetPathFile).
    readonly property string scRole: typeof root !== "undefined" && root && root.scFourDeckRole ? String(root.scFourDeckRole) : ""
    property int scIdResultDeck: 0
    // Debug telemetry only (debug_telemetry=1 or /tmp/enginex-debug): the shadow debug log, and Engine's
    // journal in short key=value lines (Engine breaks a longer one across lines), one more per deck.
    // The 4-deck layout learns the switch from its shadow poll. 2 Decks runs none, so there the picker asks
    // GET /shadow itself (with no 4-deck role it answers at once and does no shadow work): until it has an
    // answer, and again at each press. The journal lines only: nothing posts the shadow log there.
    property bool scIdDebug: false
    property bool scIdDebugKnown: false
    function scIdAskDebug() {
        const x = new XMLHttpRequest()
        x.onreadystatechange = function () {
            if (x.readyState !== 4 || x.status !== 200) return
            try {
                selectionDialog.scIdDebug = !!JSON.parse(x.responseText).debug
                selectionDialog.scIdDebugKnown = true
            } catch (e) {}
        }
        x.open("GET", "http://127.0.0.1:8080/v1/enginex/shadow")
        x.send()
    }
    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: selectionDialog.scRole === "" && !selectionDialog.scIdDebugKnown
        onTriggered: selectionDialog.scIdAskDebug()
    }
    function scIdLog(step, o, decks) {
        if (typeof root === "undefined" || !root || !(scRole === "" ? scIdDebug : root.scShadowDebug)) return
        const v = x => typeof x === "string" && (x === "" || /\s/.test(x)) ? JSON.stringify(x.slice(0, 40)) : x
        console.warn(("EngineX instant-double " + step + " " + Object.keys(o).map(k => k + "=" + v(o[k])).join(" ")).slice(0, 110))
        for (const d of decks || [])
            console.warn(("EngineX instant-double " + step + "-deck " + (d.local ? "here " : "link ") + d.player + d.layer + (d.copy ? " copy" : " real")
                + (d.counted ? " counted" : " not-counted" + (d.why ? "(" + d.why + ")" : "")) + (d.shown === undefined ? "" : d.shown ? " shown" : " hidden") + (d.playing ? " playing " : " paused ")
                + (d.unfilled ? "unfilled " : "")
                + JSON.stringify(d.title.slice(0, 28))).slice(0, 110))
        if (root.scShadowDbg && scRole !== "") root.scShadowDbg(Object.assign({act: "instant-double", step: step, decks: decks || []}, o))
    }
    // Every loaded deck of the picker's players (this unit's four in the 4-deck layout): does Engine count
    // it for target deck n (its own rule: the LocalData/RemoteData isValid without the copy rule, and
    // another unit's deck only while that unit has not blocked it), is it a copy, does the list show it.
    function scIdDecks(n) {
        const out = []
        if (!scSelection) return out
        for (const player of scSelection.getPlayers()) {
            if (typeof player.getDeck !== "function") continue
            const count = player.deckCount !== undefined ? player.deckCount : 4
            // Stock's picker gives every Link unit four decks (its TODO). A unit whose deck 1 or 2 answered but
            // whose 3 and 4 never do has none there (a 2-deck unit): in 2 Decks those are left out, so a press
            // never waits for them (round 5). 4 Decks keeps round 3's rule for them.
            const answered = [0, 1].some(i => { const x = player.getDeck(i), y = x && x.itemData; return !!y && y.targetDeck === undefined && !y.scUnfilled })
            for (let i = 0; i < count; ++i) {
                const deck = player.getDeck(i), d = deck && deck.itemData
                if (!d || !(d.songTitle || d.isAnalyzed || d.scUnfilled)) continue
                if (i >= 2 && d.targetDeck === undefined && d.scUnfilled && answered && scRole === "") continue
                const local = d.targetDeck !== undefined
                const dev = local ? d.isOnOwnDrive || d.trackDevice === d.sourceDevice || d.isStreamingValid
                    : d.trackDevice === d.localSourceDevice || String(d.trackName).startsWith("streaming://")
                // The terms that fail, for the log: not analyzed, the target deck itself, blocked, another device.
                const why = [!d.isAnalyzed && "an", local && d.deckIndex === n && "self", !local && !!d.scBlocked && "blk", !dev && "dev"].filter(x => x)
                out.push({player: String(d.playerNumber), layer: "ABCD"[d.deckIndex - 1] || "?", local: local,
                          title: String(d.songTitle), playing: !!d.isPlaying, copy: !!d.scCopy, counted: !why.length, why: why.join(","),
                          shown: !!d.isValid, unfilled: !local && !!d.scUnfilled, refill: local ? null : () => d.scRefill(),
                          device: local ? "" : String(d.trackDevice || "")})
            }
        }
        return out
    }
    // Engine's own Instant Double: it doubles at once when it counts one deck and lists them otherwise.
    // It counts this unit's copies (the other unit's are blocked for it). When every deck it would count
    // is a copy, the list opens here without them, empty, as stock shows with no deck to double: no
    // deck is ever doubled from a copy, so none from its own copy on the other unit either.
    // again: true after a refill, "source" once Engine made the other unit's drive this unit's browse source.
    function scInstantDouble(n, again) {
        const how = ["?", "sync-hold", "load", "browse"][Math.round((pScIdHow && pScIdHow.translator ? pScIdHow.translator.value : 0) * 4)] || "?"
        if (scIdSwitch && !scIdSwitch.pressed && again !== "source") { // Engine is still switching for a press
            if (Date.now() - scIdSwitch.at < 180000) {
                scIdLog("press", {deck: n, how: how, to: "busy"})
                return
            }
            scIdSwitch = null // left by a press that never finished: it never blocks Instant Double for good
        }
        const decks = scIdDecks(n), counted = decks.filter(x => x.counted), real = counted.filter(x => !x.copy)
        // A Link deck whose state never arrived (registered while that unit was still starting) counts
        // for neither this list nor Engine, which reads the same state: ask for it again, decide once more.
        const unfilled = real.length ? [] : decks.filter(x => x.unfilled)
        if (unfilled.length && !again) {
            scIdLog("press", {deck: n, how: how, candidates: counted.length, real: 0, to: "refill"},
                    unfilled.map(x => ({player: x.player, layer: x.layer, local: false, title: x.title, playing: x.playing, copy: x.copy,
                                       why: x.why, unfilled: true})))
            for (const x of unfilled) x.refill()
            scIdAgain.deck = n
            scIdAgain.restart()
            return
        }
        if (!again && scIdAgain.deck === n) scIdAgain.stop()
        // The other unit's real decks Engine leaves out only because their drive is not this unit's browse
        // source (RemoteData.isValid and Engine's own count alike): Engine's own source selection takes that
        // drive first, Engine presses once it is the source, and the DJ's source comes back after the double.
        const away = again === "source" ? [] : decks.filter(x => !x.local && !x.copy && x.why === "dev" && x.device)
        if (away.length && scIdSwitchTo(n, how, away, counted.length, real.length)) return
        const copyOnly = !!scSelection && counted.length > 0 && real.length === 0
        scIdLog("press", {deck: n, how: how, candidates: counted.length, real: real.length, to: copyOnly ? "list-without-copies" : "engine"},
                counted.map(x => ({player: x.player, layer: x.layer, local: x.local, title: x.title, playing: x.playing, copy: x.copy, counted: true})))
        if (copyOnly) {
            const t = k => Planck.getProperty("/Client/Librarian/DevicesController/RemoteDeckPicker" + k).translator
            t("TargetDeck").unnormalized = n
            t("Context").unnormalized = RemoteDeckPickerContext.InstantDouble
            t("SelectionIndex").unnormalized = 0
            pShow.translator.state = true
        } else {
            const p = Planck.getProperty("/Engine/Deck" + n + "/InstantDouble/Sync").translator
            p.state = true
            p.state = false
        }
        scIdResultDeck = n
        scIdResult.restart()
        if (again === "source" && scIdSwitch) {
            scIdSwitch.pressed = Date.now()
            scIdSourceBack.restart()
        }
    }
    property var scIdSwitch: null
    readonly property QObjProperty pScIdSourceNow: Planck.getProperty("/Client/Librarian/DevicesController/CurrentDeviceNetworkPath")
    function scIdSourceList() {
        const lc = Planck.librarianController, bsc = lc && lc.browserSourceControllerPtr ? lc.browserSourceControllerPtr() : null
        return {bsc: bsc, model: bsc ? bsc.connectedSourceModel() : null}
    }
    // A row of Engine's source list: the one whose path (role 257) is path, or with path "" the selected one (265).
    function scIdSourceRow(s, path) {
        for (let i = 0; s.model && i < s.model.rowCount(); ++i) {
            const ix = s.model.index(i, 0)
            if (path ? String(s.model.data(ix, 257)) === path : String(s.model.data(ix, 265)) === "true") return i
        }
        return -1
    }
    // The drive most of those decks are on. False when Engine lists no such drive or it is the source already:
    // then stock's decision stands.
    function scIdSwitchTo(n, how, away, candidates, real) {
        const per = {}
        for (const x of away) per[x.device] = (per[x.device] || 0) + 1
        const device = Object.keys(per).sort((a, b) => per[b] - per[a])[0]
        const s = scIdSourceList(), row = scIdSourceRow(s, device), was = scIdSourceRow(s, "")
        if (row < 0 || row === was) return false
        // A switch whose way back is still pending keeps the DJ's source as the way back.
        const back = scIdSwitch ? scIdSwitch.back : was >= 0 ? String(s.model.data(s.model.index(was, 0), 257)) : ""
        scIdSwitch = {deck: n, device: device, back: back, at: Date.now(), pressed: 0, was: false, path: ""}
        scIdLog("press", {deck: n, how: how, candidates: candidates, real: real, to: "select-source", from: was >= 0 ? "source" : "none"},
                away.map(x => ({player: x.player, layer: x.layer, local: false, title: x.title, playing: x.playing, copy: false, why: x.why})))
        s.bsc.select(s.model.index(row, 0))
        scIdSourceWait.restart()
        return true
    }
    // Every 50 ms while Engine switches: once the drive is the browse source (or after 20 s), decide again.
    function scIdSourceTick() {
        const w = scIdSwitch
        if (!w || w.pressed) return false
        const now = pScIdSourceNow && pScIdSourceNow.translator ? String(pScIdSourceNow.translator.string) : ""
        const ms = Date.now() - w.at
        if (now !== w.device && ms < 20000) return true
        scIdLog("source", {deck: w.deck, ok: now === w.device, secs: Math.round(ms / 100) / 10})
        const g = k => { const x = Planck.getProperty("/Engine/Deck" + w.deck + k); return x && x.translator ? x.translator : {} }
        w.was = !!g("/Track/SongLoaded").state // an unloaded deck keeps its last path
        w.path = String(g("/Track/TrackNetworkPath").string || "")
        scInstantDouble(w.deck, "source")
        return false
    }
    // Once the deck holds its new track (8 s at most) and Engine's list is closed (2 min at most): the DJ's
    // source again, unless they chose another one meanwhile. With no source before, the drive stays the source.
    function scIdSourceBackTick() {
        const w = scIdSwitch
        if (!w || !w.pressed) return false // none, or a new switch is on its way (its press starts this again)
        const g = k => { const x = Planck.getProperty("/Engine/Deck" + w.deck + k); return x && x.translator ? x.translator : {} }
        const ms = Date.now() - w.pressed
        const loaded = !!g("/Track/SongLoaded").state && (!w.was || String(g("/Track/TrackNetworkPath").string || "") !== w.path)
        if ((shown && ms < 120000) || (!loaded && ms < 8000)) return true
        scIdSwitch = null
        const now = pScIdSourceNow && pScIdSourceNow.translator ? String(pScIdSourceNow.translator.string) : ""
        const s = scIdSourceList(), row = w.back ? scIdSourceRow(s, w.back) : -1
        const to = !w.back ? "kept" : now !== w.device ? "left" : row < 0 ? "gone" : "back"
        if (to === "back") s.bsc.select(s.model.index(row, 0))
        scIdLog("source-back", {deck: w.deck, to: to, loaded: loaded, secs: Math.round((Date.now() - w.at) / 100) / 10})
        return false
    }
    Timer {
        id: scIdSourceWait
        interval: 50
        repeat: true
        onTriggered: if (!selectionDialog.scIdSourceTick()) stop()
    }
    Timer {
        id: scIdSourceBack
        interval: 250
        repeat: true
        onTriggered: if (!selectionDialog.scIdSourceBackTick()) stop()
    }
    Timer {
        id: scIdAgain
        property int deck: 0
        interval: 600
        onTriggered: selectionDialog.scInstantDouble(deck, true)
    }
    Timer {
        id: scIdResult
        interval: 1000
        onTriggered: {
            const n = selectionDialog.scIdResultDeck
            const g = k => { const x = Planck.getProperty("/Engine/Deck" + n + k); return x && x.translator ? x.translator : {} }
            const sr = g("/Track/SampleRate").value || 0
            selectionDialog.scIdLog("result", {deck: n, playing: !!g("/PlayState").state, sync: String(g("/SyncMode").string || ""),
                pos: sr > 0 ? Math.round((g("/Track/TrackPosition").unnormalized || 0) / sr * 100) / 100 : -1,
                list: !!selectionDialog.shown, file: String(g("/Track/FileName").string || "")})
        }
    }
    // A press the controller hands over (scInstantDoubleAction). 2 Decks asks for the debug switch again
    // at each press, for the lines after this one.
    function scIdPress(n) {
        if (scRole === "") scIdAskDebug()
        scInstantDouble(n)
    }
    // RemoteDeckPickerDeck.triggerSelection: the row a tap, the encoder or scOnlyRow picks.
    function scIdPicked(d) {
        scIdLog("chosen", {deck: targetDeck, context: context,
            from: (d.targetDeck !== undefined ? "here-" : "link-") + d.playerNumber + ("ABCD"[d.deckIndex - 1] || "?")})
        scIdResultDeck = targetDeck
        scIdResult.restart()
    }
    ActionTranslatorStateChangeNotifier {
        prop: selectionDialog.scIdProps ? Planck.getProperty("/GUI/Scripted/EngineXInstantDouble1") : null
        onChanged: selectionDialog.scIdPress(1)
    }
    ActionTranslatorStateChangeNotifier {
        prop: selectionDialog.scIdProps ? Planck.getProperty("/GUI/Scripted/EngineXInstantDouble2") : null
        onChanged: selectionDialog.scIdPress(2)
    }
    ActionTranslatorStateChangeNotifier {
        prop: selectionDialog.scIdProps ? Planck.getProperty("/GUI/Scripted/EngineXInstantDouble3") : null
        onChanged: selectionDialog.scIdPress(3)
    }
    ActionTranslatorStateChangeNotifier {
        prop: selectionDialog.scIdProps ? Planck.getProperty("/GUI/Scripted/EngineXInstantDouble4") : null
        onChanged: selectionDialog.scIdPress(4)
    }

    contentComponent: Item {
        id: selection
        Component.onCompleted: selectionDialog.scSelection = selection

        readonly property QObjProperty pSelectionIndex: Planck.getProperty(
            "/Client/Librarian/DevicesController/RemoteDeckPickerSelectionIndex"
        )
        readonly property int selectionIndex: pSelectionIndex && pSelectionIndex.translator
            ? pSelectionIndex.translator.unnormalized
            : 0
        readonly property QObjProperty pVisibleDeckCount: Planck.getProperty("/Engine/Master/VisibleDeckCount")
        readonly property int visibleDeckCount: pVisibleDeckCount && pVisibleDeckCount.translator
            ? pVisibleDeckCount.translator.string
            : 0

        Connections {
            target: selectionDialog
            function onShownChanged() {
                if (selectionDialog.shown) {
                    if (listView.headerItem) {
                        listView.contentY = -listView.headerItem.height
                    }
                    listView.forceActiveFocus()
                    visualPositioningDelayer.restart()
                    scOnlyRow.restart()
                }
            }
        }

        onSelectionIndexChanged: visualPositioningDelayer.restart()

        Timer {
            id: visualPositioningDelayer
            interval: 100
            repeat: false
            onTriggered: {
                var players = getPlayers()

                for (var childIndex = 0; childIndex < players.length; ++childIndex) {
                    var player = players[childIndex]
                    var deckCount = 4
                    if (player.deckCount !== undefined) deckCount = player.deckCount

                    if (typeof player.getDeck !== "function") continue

                    for (var deckIndex = 0; deckIndex < deckCount; ++deckIndex) {
                        if (player.getDeck(deckIndex)) {
                            if (player.getDeck(deckIndex).visible &&
                                player.getDeck(deckIndex).globalIndex === selectionIndex) {
                                if (player.y + player.getDeck(deckIndex).y - listView.contentY + 112 >
                                    listView.height) {
                                    listView.contentY =
                                        listView.contentY +
                                        (player.y +
                                            player.getDeck(deckIndex).y -
                                            listView.contentY +
                                            112 -
                                            listView.height)
                                } else if (player.y + player.getDeck(deckIndex).y < listView.contentY) {
                                    listView.contentY =
                                        listView.contentY - (listView.contentY - player.y - player.getDeck(deckIndex).y)
                                }
                            }
                        }
                    }
                }
            }
        }

        function getPlayers() {
            var players = []
            for (var childIndex = 0; childIndex < listView.contentItem.children.length; ++childIndex)
                players.push(listView.contentItem.children[childIndex])
            players.sort(function (a, b) {
                return a.y - b.y
            })

            return players
        }

        Timer {
            id: scOnlyRow
            interval: 150
            onTriggered: {
                if (!selectionDialog.shown || selectionDialog.context !== RemoteDeckPickerContext.InstantDouble) return
                var rows = []
                var players = getPlayers()
                for (var i = 0; i < players.length; ++i) {
                    if (typeof players[i].getDeck !== "function") continue
                    var count = players[i].deckCount !== undefined ? players[i].deckCount : 4
                    for (var d = 0; d < count; ++d) {
                        var deck = players[i].getDeck(d)
                        if (deck && deck.itemData && deck.itemData.isValid) rows.push(deck)
                    }
                }
                selectionDialog.scIdLog("list", {deck: selectionDialog.targetDeck, rows: rows.length, take: rows.length === 1}, selectionDialog.scIdDecks(selectionDialog.targetDeck))
                if (rows.length === 1) rows[0].triggerSelection()
            }
        }

        Timer {
            id: globalIndexUpdateDelayer
            interval: 100
            repeat: false
            onTriggered: updateGlobalIndexes()
        }

        function updateGlobalIndexes() {
            var players = getPlayers()

            var currentIdx = 0
            for (var childIndex = 0; childIndex < players.length; ++childIndex) {
                var player = players[childIndex]
                if (typeof player.getDeck !== "function") continue

                var deckCount = 4
                if (player.deckCount !== undefined) deckCount = player.deckCount

                for (var deckIndex = 0; deckIndex < deckCount; ++deckIndex) {
                    if (player.getDeck(deckIndex)) {
                        if (player.getDeck(deckIndex).visible) {
                            player.getDeck(deckIndex).globalIndex = currentIdx
                            currentIdx++
                        } else {
                            player.getDeck(deckIndex).globalIndex = -1
                        }
                    }
                }
            }
            if (pSelectionIndex) {
                pSelectionIndex.translator.maximum = Math.max(0, currentIdx - 1)
            }
        }

        ListView {
            id: listView
            anchors.fill: parent
            clip: true
            focus: true
            interactive: selectionDialog.shown
            boundsBehavior: contentHeight > height ? ListView.DragAndOvershootBounds : ListView.StopAtBounds
            model: ServiceFilteredHostModel {
                sourceModel: PlanckGUI.getHostModel()
                requiredServices: ["StateMap", "FileTransfer", "BeatInfo", "TimeSynchronization", "Broadcast"]
            }

            readonly property AIRFont playerFont: AIRFont {
                pointSizeF: 25
                family: root.robotoRegularFontLoader.name
            }

            readonly property AIRFont playerFontCapitalised: AIRFont {
                pointSizeF: 25
                family: root.robotoRegularFontLoader.name
                capitalization: Font.AllUppercase
            }

            header: RemoteDeckPickerPlayer {
                width: listView.width
                itemDataComponent: LocalData {
                    targetDeck: selectionDialog.targetDeck
                    scNoCopies: selectionDialog.scRole !== "" && selectionDialog.context === RemoteDeckPickerContext.InstantDouble
                    scRole: selectionDialog.scRole
                }
                deckCount: selectionDialog.scRole !== "" ? 4 : visibleDeckCount
                onChanged: globalIndexUpdateDelayer.restart()
                playerFont: listView.playerFontCapitalised
                entryFont: listView.playerFontCapitalised
                songTitleFont: listView.playerFont
            }
            delegate: RemoteDeckPickerPlayer {
                width: listView.width
                itemDataComponent: RemoteData {
                    remoteUuid: uuid ? uuid : ""
                    scNoCopies: selectionDialog.scRole !== "" && selectionDialog.context === RemoteDeckPickerContext.InstantDouble
                    scRole: selectionDialog.scRole
                }
                deckCount: 4 // TODO: Replace with proper Property from remote!
                onChanged: globalIndexUpdateDelayer.restart()
                playerFont: listView.playerFontCapitalised
                entryFont: listView.playerFontCapitalised
                songTitleFont: listView.playerFont
            }
        }

        ScrollBar {
            delegate: listView
            anchors.rightMargin: -14
        }
    }
}
