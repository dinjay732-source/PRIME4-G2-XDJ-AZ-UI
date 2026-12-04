import QtQuick 2.0
import StateMap 1.0
import Planck 1.0

Item {
    id: remoteData

    property string remoteUuid
    property int deckIndex

    property string songTitle: songRetriever.result ? songRetriever.result : ""
    JsonRetriever {
        id: songRetriever
        path: "/Engine/Deck%1/Track/SongName".arg(deckIndex)
        type: "string"
        remoteUuid: remoteData.remoteUuid
    }

    property string songKey: keyRetriever.result ? keyRetriever.result : ""
    JsonRetriever {
        id: keyRetriever
        path: "/Engine/Deck%1/Track/CurrentKey".arg(deckIndex)
        type: "string"
        remoteUuid: remoteData.remoteUuid
    }

    property color deckColor: deckColorRetriever.result ? deckColorRetriever.result : "red"
    JsonRetriever {
        id: deckColorRetriever
        path: "/Engine/Deck%1/Color".arg(deckIndex)
        type: "color"
        remoteUuid: remoteData.remoteUuid
    }

    property string playerNumber: playerNumberRetriever.result ? playerNumberRetriever.result : 1
    JsonRetriever {
        id: playerNumberRetriever
        path: "/Client/Preferences/Player"
        type: "string"
        remoteUuid: remoteData.remoteUuid
    }

    property bool isPlaying: isPlayingRetriever.result ? isPlayingRetriever.result : false
    JsonRetriever {
        id: isPlayingRetriever
        path: "/Engine/Deck%1/PlayState".arg(deckIndex)
        type: "state"
        remoteUuid: remoteData.remoteUuid
    }

    property bool isAnalyzed: isAnalyzedRetriever.result ? isAnalyzedRetriever.result : false
    JsonRetriever {
        id: isAnalyzedRetriever
        path: "/Engine/Deck%1/Track/SongAnalyzed".arg(deckIndex)
        type: "state"
        remoteUuid: remoteData.remoteUuid
    }

    JsonRetriever {
        id: trackNetworkPathRetriever
        path: "/Engine/Deck%1/Track/TrackNetworkPath".arg(deckIndex)
        type: "string"
        remoteUuid: remoteData.remoteUuid
    }
    property string trackNetworkPath: trackNetworkPathRetriever.result ? trackNetworkPathRetriever.result : ""
    property string trackDevice: trackNetworkPath.substring(0, trackNetworkPath.indexOf("/", 44))

    property QObjProperty pCurrentDeviceNetworkPath: Planck.getProperty(
        "/Client/Librarian/DevicesController/CurrentDeviceNetworkPath"
    )
    property string localSourceDevice: pCurrentDeviceNetworkPath && pCurrentDeviceNetworkPath.translator
        ? pCurrentDeviceNetworkPath.translator.string
        : ""

    property string sourceDevice: sourceDeviceRetriever.result ? sourceDeviceRetriever.result : ""
    JsonRetriever {
        id: sourceDeviceRetriever
        path: "/Client/Librarian/DevicesController/CurrentDeviceNetworkPath"
        type: "string"
        remoteUuid: remoteData.remoteUuid
    }

    JsonRetriever {
        id: trackNameRetriever
        path: "/Engine/Deck%1/Track/TrackName".arg(deckIndex)
        type: "string"
        remoteUuid: remoteData.remoteUuid
    }
    property string trackName: trackNameRetriever.result ? trackNameRetriever.result : ""

    property bool scNoCopies: false
    property string scRole: ""
    property bool scBlocked: scBlockedRetriever.result ? scBlockedRetriever.result : false
    JsonRetriever {
        id: scBlockedRetriever
        path: "/Engine/Deck%1/Track/InstantDoubleBlocked".arg(deckIndex)
        type: "state"
        remoteUuid: remoteData.remoteUuid
    }
    readonly property bool scOurSlot: scRole !== "" && scRole.indexOf(String(deckIndex)) >= 0
    readonly property QObjProperty pScOurLoaded: scOurSlot ? Planck.getProperty("/Engine/Deck%1/Track/SongLoaded".arg(deckIndex)) : null
    readonly property QObjProperty pScOurPath: scOurSlot ? Planck.getProperty("/Engine/Deck%1/Track/TrackNetworkPath".arg(deckIndex)) : null
    function scFile(p) {
        let f = String(p || "")
        f = f.slice(f.lastIndexOf("/") + 1)
        try { f = decodeURIComponent(f) } catch (e) {}
        return f.normalize ? f.normalize("NFC") : f
    }
    readonly property bool scMirror: !!(pScOurLoaded && pScOurLoaded.translator && pScOurLoaded.translator.state
        && pScOurPath && pScOurPath.translator) && scFile(trackNetworkPath) !== "" && scFile(trackNetworkPath) === scFile(pScOurPath.translator.string)
    readonly property bool scCopy: scRole !== "" && (scBlocked || scMirror)
    // The state the rule reads, not arrived yet (JsonRetriever.scRefill asks for it again).
    readonly property bool scUnfilled: [isAnalyzedRetriever, trackNetworkPathRetriever, trackNameRetriever, scBlockedRetriever]
        .some(r => !!r.pRemoteProperty && r.value === "")
    function scRefill() {
        for (const r of [isAnalyzedRetriever, trackNetworkPathRetriever, trackNameRetriever, scBlockedRetriever]) r.scRefill()
    }
    property bool isValid: {
        let streamingOK = false
        if (trackName.startsWith("streaming://")) {
            streamingOK = true
        }
        !(scNoCopies && scCopy) && isAnalyzed && (trackDevice === localSourceDevice || streamingOK)
    }
}
