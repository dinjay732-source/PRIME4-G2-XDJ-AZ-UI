import QtQuick 2.0
import StateMap 1.0
import Planck 1.0

Item {
    property QObjProperty pRemoteUuid: Planck.getProperty("/Network/NetworkId")
    property string remoteUuid: pRemoteUuid && pRemoteUuid.translator ? pRemoteUuid.translator.string : ""

    property int deckIndex
    property int targetDeck

    property QObjProperty pSongTitle: Planck.getProperty("/Engine/Deck%1/Track/SongName".arg(deckIndex))
    property string songTitle: pSongTitle && pSongTitle.translator ? pSongTitle.translator.string : ""

    property QObjProperty pSongKey: Planck.getProperty("/Engine/Deck%1/Track/CurrentKey".arg(deckIndex))
    property string songKey: pSongKey && pSongKey.translator ? pSongKey.translator.string : ""

    property QObjProperty pDeckColor: Planck.getProperty("/Engine/Deck%1/Color".arg(deckIndex))
    property color deckColor: pDeckColor && pDeckColor.translator ? pDeckColor.translator.string : "red"

    property QObjProperty pPlayerNumber: Planck.getProperty("/Client/Preferences/Player")
    property string playerNumber: pPlayerNumber && pPlayerNumber.translator ? pPlayerNumber.translator.string : "1"

    property QObjProperty pIsPlaying: Planck.getProperty("/Engine/Deck%1/PlayState".arg(deckIndex))
    property bool isPlaying: pIsPlaying && pIsPlaying.translator ? pIsPlaying.translator.state : false

    property QObjProperty pIsAnalyzed: Planck.getProperty("/Engine/Deck%1/Track/SongAnalyzed".arg(deckIndex))
    property bool isAnalyzed: pIsAnalyzed && pIsAnalyzed.translator ? pIsAnalyzed.translator.state : false

    property QObjProperty pTrackNetworkPath: Planck.getProperty("/Engine/Deck%1/Track/TrackNetworkPath".arg(deckIndex))
    property string trackNetworkPath: pTrackNetworkPath && pTrackNetworkPath.translator
        ? pTrackNetworkPath.translator.string
        : ""
    property string trackDevice: trackNetworkPath.substring(0, trackNetworkPath.indexOf("/", 44))

    property QObjProperty pCurrentDeviceNetworkPath: Planck.getProperty(
        "/Client/Librarian/DevicesController/CurrentDeviceNetworkPath"
    )
    property string sourceDevice: pCurrentDeviceNetworkPath && pCurrentDeviceNetworkPath.translator
        ? pCurrentDeviceNetworkPath.translator.string
        : ""

    property QObjProperty pTrackName: Planck.getProperty("/Engine/Deck%1/Track/TrackName".arg(deckIndex))
    property string trackName: pTrackName && pTrackName.translator ? pTrackName.translator.string : ""

    property bool isStreamingValid: trackName.startsWith("streaming://")

    // Published by TrackDeckControl from airNfs::isNetworkPath(), so the rule
    // lives in airNfs and is named once rather than copied here.
    property QObjProperty pTrackOnNetworkShare: Planck.getProperty(
        "/Engine/Deck%1/Track/TrackOnNetworkShare".arg(deckIndex)
    )
    property bool isOnOwnDrive: pTrackOnNetworkShare && pTrackOnNetworkShare.translator
        ? !pTrackOnNetworkShare.translator.state
        : false

    // A deck of ours may be doubled from whatever the selected source happens to
    // be, as long as this player can reach the track without consulting that
    // selection - the same rule InstantDoubleControl::decksPlayingOurSource()
    // applies to a local deck.
    //
    // A track on one of our own drives is reloaded by path and comes back out of
    // LibrarianTrackDataFactory's cache as the very track data the source deck is
    // still holding, so no library is consulted and the selected source has
    // nothing to do with it. Requiring the two devices to match hid the deck as
    // soon as the DJ browsed elsewhere, and hid it always for a track loaded
    // through the new library UI, which drives its own source list and never
    // writes CurrentDeviceNetworkPath.
    //
    // A track on another player's share does get its path resolved afresh, so
    // that one still needs its source selected. Streaming needs no drive at all.
    property bool scNoCopies: false
    property string scRole: ""
    readonly property bool scCopy: scRole !== "" && scRole.indexOf(String(deckIndex)) < 0
    property bool isValid: !(scNoCopies && scCopy) && isAnalyzed &&
        deckIndex !== targetDeck &&
        (isOnOwnDrive || trackDevice === sourceDevice || isStreamingValid)
}
