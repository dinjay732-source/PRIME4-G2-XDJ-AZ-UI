import QtQuick 2.9
import StateMap 1.0
import Planck 1.0
import QtQuick.Controls 2.12
import EngineOS.UI.Style 1.0

import Embedded
import "Views"

EmbeddedMain {
    id: root
    productLayoutComponent: EmbeddedView {}

    // Receives the C++ pointer of PlanckQuickView
    readonly property var planckQuickView: null

    // Player (JP07) properties
    readonly property int activeDeck: root.scFourDeckRole !== ""
        ? parseInt(root.scFourDeckRole[activeDeckLayer === "B" ? root.scFourDeckRole.length - 1 : 0])
        : parseInt(root.activeDecks[0])
    readonly property QObjProperty pActiveDeckSongLoaded: Planck.getProperty(
        "/Engine/Deck%1/Track/SongLoaded".arg(activeDeck)
    )
    readonly property bool activeDeckLoaded: pActiveDeckSongLoaded && pActiveDeckSongLoaded.translator
        ? pActiveDeckSongLoaded.translator.state
        : false
    readonly property int passiveDeck: root.scFourDeckRole !== ""
        ? (root.scFourDeckRole.length > 1 ? parseInt(root.scFourDeckRole[activeDeckLayer === "B" ? 0 : root.scFourDeckRole.length - 1]) : -1)
        : (root.passiveDecks.length > 0 ? parseInt(root.passiveDecks[0]) : -1)
    readonly property QObjProperty pPassiveDeckSongLoaded: Planck.getProperty(
        "/Engine/Deck%1/Track/SongLoaded".arg(passiveDeck)
    )
    readonly property bool passiveDeckLoaded: pPassiveDeckSongLoaded && pPassiveDeckSongLoaded.translator
        ? pPassiveDeckSongLoaded.translator.state
        : false
    readonly property QObjProperty pActiveDeckLayer: Planck.getProperty(
        root.scFourDeckRole === "24" || root.scFourDeckRole === "2"
            ? "/GUI/Decks/DeckRight/Layer"
            : root.scFourDeckRole !== ""
              ? "/GUI/Decks/DeckLeft/Layer"
              : "/GUI/Decks/Deck/Layer"
    )
    readonly property string activeDeckLayer: pActiveDeckLayer && pActiveDeckLayer.translator
        ? (pActiveDeckLayer.translator.index === 1 ? "B" : "A")
        : "A"
    readonly property int activeLayerIndex: activeDeckLayer === "A" ? 1 : 2
    readonly property QObjProperty pDeckColor: Planck.getProperty("/Engine/Deck%1/Color".arg(root.scFourDeckRole !== "" ? activeDeck : activeLayerIndex))
    readonly property color activeDeckColor: pDeckColor.translator ? pDeckColor.translator.color : Style.icon02Color

    // Console (JC11) properties
    readonly property bool hasRightDeck: root.activeDecks.length > 1
    readonly property int activeDeckLeft: parseInt(root.activeDecks[0])
    readonly property int activeDeckRight: root.hasRightDeck ? parseInt(root.activeDecks[1]) : -1

    readonly property bool inGridEditMode: {
        var left = Planck.getProperty("/GUI/TrackDeckEditBPM%1".arg(activeDeckLeft))
        var right = root.hasRightDeck ? Planck.getProperty("/GUI/TrackDeckEditBPM%1".arg(activeDeckRight)) : null
        return (
            (left && left.translator && left.translator.state) || (right && right.translator && right.translator.state)
        )
    }

    readonly property bool hasFourDecks: Config.audio.numberOfDecks === 4

    readonly property bool hasHwFxSelectButtons: Config.device.hasHardwareFxSelectButtons
    readonly property bool hasSendStyleFx: Config.audio.fx.sendEffectSlots > 0

    readonly property bool hasMainFx: Config.audio.fx.hasDJFx || Config.audio.fx.hasNHFx

    readonly property bool leftLine: {
        const lineInProp = Planck.getProperty(`/Engine/Mixer/Channel${activeDeckLeft}/Line`)
        return lineInProp.translator ? lineInProp.translator.state : false
    }
    readonly property bool rightLine: {
        if (!root.hasRightDeck) {
            return false
        }
        const lineInProp = Planck.getProperty(`/Engine/Mixer/Channel${activeDeckRight}/Line`)
        return lineInProp.translator ? lineInProp.translator.state : false
    }

    useFakeAC: Config.device.isJP11 && !Planck.isRadxa()

    Action {
        shortcut: "SPACE"
        enabled: !Config.device.isPlayer
        onTriggered: Planck.getProperty("/Engine/Deck%1/Play".arg(activeDeckLeft)).translator.state =
            !Planck.getProperty("/Engine/Deck%1/Play".arg(activeDeckLeft)).translator.state
    }

    Action {
        shortcut: "SPACE"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/Engine/Deck%1/Play".arg(activeDeck)).translator.state = !Planck.getProperty(
            "/Engine/Deck%1/Play".arg(activeDeck)
        ).translator.state
    }

    Action {
        shortcut: Qt.platform.os == "osx" ? "ALT+SPACE" : "CTRL+SPACE"
        enabled: root.hasRightDeck
        onTriggered: Planck.getProperty("/Engine/Deck%1/Play".arg(activeDeckRight)).translator.state =
            !Planck.getProperty("/Engine/Deck%1/Play".arg(activeDeckRight)).translator.state
    }

    Action {
        shortcut: "L"
        enabled: !Config.device.isPlayer
        onTriggered: Planck.getProperty("/GUI/Decks/DeckLeft/Layer").translator.state =
            !Planck.getProperty("/GUI/Decks/DeckLeft/Layer").translator.state
    }

    Action {
        shortcut: "L"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/GUI/Decks/Deck/Layer").translator.incValue(0, 1, 0, true)
    }

    Action {
        shortcut: Qt.platform.os == "osx" ? "ALT+L" : "CTRL+L"
        enabled: root.hasRightDeck
        onTriggered: Planck.getProperty("/GUI/Decks/DeckRight/Layer").translator.state =
            !Planck.getProperty("/GUI/Decks/DeckRight/Layer").translator.state
    }

    Action {
        shortcut: "ALT+S"
        enabled: Config.ui.hasSweepFxSelectionPopup
        onTriggered: Planck.getProperty("/Engine/Mixer/Channel1/SweepFx/Selecting").translator.state = true
    }

    Action {
        shortcut: "LEFT"
        onTriggered: Planck.getProperty("/Client/Librarian/LoadToDeck%1".arg(root.activeDeckLeft)).translator.state =
            true
        enabled: !leftLine && Planck.getProperty("/Qml/ControlFocus/FocusArea").translator.string === FocusAreaTracklist
    }

    Action {
        shortcut: "Right"
        onTriggered: Planck.getProperty("/Client/Librarian/LoadToDeck%1".arg(root.activeDeckRight)).translator.state =
            true
        enabled: root.hasRightDeck &&
            !rightLine &&
            Planck.getProperty("/Qml/ControlFocus/FocusArea").translator.string === FocusAreaTracklist
    }

    Action {
        shortcut: "Shift+LEFT"
        onTriggered: Planck.getProperty("/Engine/Deck%1/Unload".arg(root.activeDeckLeft)).translator.state = true
    }

    Action {
        shortcut: "Shift+Right"
        enabled: root.hasRightDeck
        onTriggered: Planck.getProperty("/Engine/Deck%1/Unload".arg(root.activeDeckRight)).translator.state = true
    }

    Action {
        shortcut: "N"
        onTriggered: Planck.getProperty("/Engine/Deck%1/Track/NextTrack".arg(root.activeDeckLeft)).translator.state =
            true
    }

    Action {
        shortcut: "Shift+N"
        onTriggered: Planck.getProperty(
            "/Engine/Deck%1/Track/PreviousTrack".arg(root.activeDeckLeft)
        ).translator.state = true
    }

    Action {
        shortcut: "Ctrl+N"
        enabled: root.hasRightDeck
        onTriggered: Planck.getProperty("/Engine/Deck%1/Track/NextTrack".arg(root.activeDeckRight)).translator.state =
            true
    }

    Action {
        shortcut: "Ctrl+Shift+N"
        enabled: root.hasRightDeck
        onTriggered: Planck.getProperty(
            "/Engine/Deck%1/Track/PreviousTrack".arg(root.activeDeckRight)
        ).translator.state = true
    }

    // JC11/S is the only unit with a hardware toggle for Line Input
    Action {
        shortcut: "Shift+L"
        enabled: Config.device.isJC11
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Mixer/Channel%1/Line".arg(root.activeDeckLeft)).translator
            translator.state = !translator.state
        }
    }

    Action {
        shortcut: "Ctrl+Shift+L"
        enabled: Config.device.isJC11
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Mixer/Channel%1/Line".arg(root.activeDeckRight)).translator
            translator.state = !translator.state
        }
    }

    // Instant double
    Action {
        shortcut: "I"
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Deck%1/InstantDouble/Sync".arg(root.activeDeckLeft)).translator
            translator.state = true
        }
    }

    Action {
        shortcut: "Ctrl+I"
        enabled: root.hasRightDeck
        onTriggered: {
            var translator = Planck.getProperty(
                "/Engine/Deck%1/InstantDouble/Sync".arg(root.activeDeckRight)
            ).translator
            translator.state = true
        }
    }

    Action {
        shortcut: "Ctrl+B"
        enabled: useFakeAC
        onTriggered: {
            if (root.useFakeAC) {
                root.fakeAC.isOnACPower = !root.fakeAC.isOnACPower
            }
        }
    }

    Action {
        shortcut: "R"
        onTriggered: {
            var translator = Planck.getProperty(`/Engine/Deck${root.activeDeckLeft}/Track/Direction`).translator
            translator.state = !translator.state
        }
    }

    Action {
        shortcut: "Ctrl+R"
        enabled: root.hasRightDeck
        onTriggered: {
            var translator = Planck.getProperty(`/Engine/Deck${root.activeDeckRight}/Track/Direction`).translator
            translator.state = !translator.state
        }
    }

    Action {
        shortcut: Qt.platform.os == "osx" ? "ALT+C" : "CTRL+C"
        enabled: true
        onTriggered: {
            var pControlCenter = Planck.getProperty("/GUI/ShowControlCenterTabOrClose")
            pControlCenter.translator.state = !pControlCenter.translator.state
        }
    }

    Action {
        shortcut: Qt.platform.os == "osx" ? "ALT+M" : "CTRL+M"
        enabled: true
        onTriggered: {
            var pMixerMenu = Planck.getProperty("/GUI/MixerMenuShown")
            pMixerMenu.translator.state = !pMixerMenu.translator.state
        }
    }

    Action {
        shortcut: Qt.platform.os == "osx" ? "ALT+Shift+R" : "CTRL+Shift+R"
        enabled: true
        onTriggered: {
            var pRecordMenu = Planck.getProperty("/GUI/RecordingView")
            pRecordMenu.translator.state = !pRecordMenu.translator.state
        }
    }

    Action {
        shortcut: Qt.platform.os == "osx" ? "ALT+Q" : "CTRL+Q"
        enabled: true
        onTriggered: {
            var pQuantize = Planck.getProperty("/Engine/Master/QuantizeEnabled")
            pQuantize.translator.state = !pQuantize.translator.state
        }
    }

    Action {
        shortcut: "Shift+E"
        enabled: hasMainFx && !hasHwFxSelectButtons && Config.audio.fx.sendEffectSlots === 0
        onTriggered: {
            for (const deckIndex of decks) {
                var pActive = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Active`)
                pActive.translator.state = !pActive.translator.state
            }
        }
    }

    Action {
        shortcut: "Shift+1"
        enabled: hasMainFx && !hasHwFxSelectButtons
        onTriggered: {
            var pAssigned = Planck.getProperty("/Engine/Mixer/Channel1/DJFx/Assigned")
            pAssigned.translator.state = !pAssigned.translator.state
        }
    }

    Action {
        shortcut: "Shift+2"
        enabled: hasMainFx && !hasHwFxSelectButtons
        onTriggered: {
            var pAssigned = Planck.getProperty("/Engine/Mixer/Channel2/DJFx/Assigned")
            pAssigned.translator.state = !pAssigned.translator.state
        }
    }

    Action {
        shortcut: "Shift+3"
        enabled: hasMainFx && !hasHwFxSelectButtons && hasFourDecks
        onTriggered: {
            var pAssigned = Planck.getProperty("/Engine/Mixer/Channel3/DJFx/Assigned")
            pAssigned.translator.state = !pAssigned.translator.state
        }
    }

    Action {
        shortcut: "Shift+4"
        enabled: hasMainFx && !hasHwFxSelectButtons && hasFourDecks
        onTriggered: {
            var pAssigned = Planck.getProperty("/Engine/Mixer/Channel4/DJFx/Assigned")
            pAssigned.translator.state = !pAssigned.translator.state
        }
    }

    Action {
        shortcut: "Shift+M"
        enabled: hasMainFx && !hasHwFxSelectButtons
        onTriggered: {
            var pAssigned = Planck.getProperty("/Engine/Mixer/Main/DJFx/Assigned")
            pAssigned.translator.state = !pAssigned.translator.state
        }
    }

    Action {
        shortcut: "Shift+E"
        enabled: hasHwFxSelectButtons
        onTriggered: {
            for (const deckIndex of decks) {
                var pActive = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Active`)
                pActive.translator.state = !pActive.translator.state

                var pMix = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Mix`)
                pMix.translator.unnormalized = 1.0
            }
        }
    }

    EffectNames {
        id: effectNames
    }

    Action {
        shortcut: "Shift+1"
        enabled: hasHwFxSelectButtons
        onTriggered: {
            for (const deckIndex of decks) {
                var pType = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Type`)
                pType.translator.string = effectNames.kEcho
            }
        }
    }

    Action {
        shortcut: "Shift+2"
        enabled: hasHwFxSelectButtons
        onTriggered: {
            for (const deckIndex of decks) {
                var pType = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Type`)
                pType.translator.string = effectNames.kDelay
            }
        }
    }

    Action {
        shortcut: "Shift+3"
        enabled: hasHwFxSelectButtons
        onTriggered: {
            for (const deckIndex of decks) {
                var pType = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Type`)
                pType.translator.string = effectNames.kFlanger
            }
        }
    }

    Action {
        shortcut: "Shift+4"
        enabled: hasHwFxSelectButtons
        onTriggered: {
            for (const deckIndex of decks) {
                var pType = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Type`)
                pType.translator.string = effectNames.kPhaser
            }
        }
    }

    Action {
        shortcut: "Shift+5"
        enabled: hasHwFxSelectButtons
        onTriggered: {
            for (const deckIndex of decks) {
                var pType = Planck.getProperty(`/Engine/Mixer/Channel${deckIndex}/DJFx/Type`)
                pType.translator.string = effectNames.kRecycler
            }
        }
    }

    Action {
        shortcut: "Alt+1"
        enabled: Config.device.isNH09 || Config.device.isJP11
        onTriggered: {
            Planck.getProperty("/Engine/Mixer/Channel1/SweepFx/Type").translator.unnormalized = 1
        }
    }

    Action {
        shortcut: "Alt+2"
        enabled: Config.device.isNH09 || Config.device.isJP11
        onTriggered: {
            Planck.getProperty("/Engine/Mixer/Channel1/SweepFx/Type").translator.unnormalized = 2
        }
    }

    Action {
        shortcut: "Alt+3"
        enabled: Config.device.isNH09
        onTriggered: {
            Planck.getProperty("/Engine/Mixer/Channel1/SweepFx/Type").translator.unnormalized = 3
        }
    }

    Action {
        shortcut: "Alt+4"
        enabled: Config.device.isNH09
        onTriggered: {
            Planck.getProperty("/Engine/Mixer/Channel1/SweepFx/Type").translator.unnormalized = 4
        }
    }

    Action {
        shortcut: "Alt+Right"
        enabled: Config.audio.fx.hasSweepFx
        onTriggered: {
            var t = Planck.getProperty("/Engine/Mixer/Channel1/SweepFx/Value").translator
            let oldVal = t.value
            t.value = Math.min(oldVal + 0.1, 1.0)
            console.log("Sweep knob:", t.value)
        }
    }

    Action {
        shortcut: "Alt+Left"
        enabled: Config.audio.fx.hasSweepFx
        onTriggered: {
            var t = Planck.getProperty("/Engine/Mixer/Channel1/SweepFx/Value").translator
            let oldVal = t.value
            t.value = Math.max(oldVal - 0.1, 0.0)
            console.log("Sweep knob:", t.value)
        }
    }

    Action {
        shortcut: "ALT+K"
        onTriggered: {
            Planck.getProperty("/Client/Librarian/DevicesController/RemoteDeckPickerContext").translator.unnormalized =
                RemoteDeckPickerContext.KeySync
            Planck.getProperty("/GUI/ShowRemoteDeckPicker").translator.state =
                !Planck.getProperty("/GUI/ShowRemoteDeckPicker").translator.state
        }
    }

    Action {
        shortcut: "S"
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Deck%1/Sync".arg(root.activeDeckLeft)).translator
            translator.state = true
        }
    }

    Action {
        shortcut: "Ctrl+S"
        enabled: root.hasRightDeck
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Deck%1/Sync".arg(root.activeDeckRight)).translator
            translator.state = true
        }
    }

    Action {
        shortcut: "Shift+S"
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Deck%1/UnSync".arg(root.activeDeckLeft)).translator
            translator.state = true
        }
    }

    Action {
        shortcut: "Ctrl+Shift+S"
        enabled: root.hasRightDeck
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Deck%1/UnSync".arg(root.activeDeckRight)).translator
            translator.state = true
        }
    }

    Action {
        shortcut: "X"
        enabled: !Config.device.isPlayer
        onTriggered: {
            Planck.getProperty("/Engine/Mixer/CrossfaderPosition").translator.value = 1.0
        }
    }

    Action {
        shortcut: "X"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/Engine/Deck%1/Unload".arg(activeDeck)).translator.state = true
    }

    Action {
        shortcut: "Shift+X"
        onTriggered: {
            Planck.getProperty("/Engine/Mixer/CrossfaderPosition").translator.value = 0.0
        }
    }

    // Player (JP07) specific actions
    Action {
        shortcut: "ALT+1"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/GUI/TrackDeckEditBPM%1".arg(activeDeck)).translator.state = true
    }

    Action {
        shortcut: "ALT+2"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/GUI/ShowCueEdit%1".arg(activeDeck)).translator.state = true
    }

    Action {
        shortcut: "I"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/Engine/Deck%1/Track/LoopIn".arg(activeDeck)).translator.state = true
    }

    Action {
        shortcut: "O"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/Engine/Deck%1/Track/LoopOut".arg(activeDeck)).translator.state = true
    }

    Action {
        shortcut: "F7"
        enabled: Config.device.isPlayer
        onTriggered: Planck.getProperty("/Engine/Deck%1/Track/PreviousTrack".arg(activeDeck)).translator.state = true
    }

    Action {
        shortcut: "D"
        enabled: Config.device.isPlayer
        onTriggered: {
            var translator = Planck.getProperty("/Engine/Deck%1/InstantDouble/Sync".arg(activeDeck)).translator
            translator.state = true
        }
    }

    Action {
        shortcut: "0"
        enabled: Config.device.isPlayer
        onTriggered: {
            Planck.getProperty("/Engine/Deck%1/SpeedRange".arg(activeDeck)).translator.value = 1.0
            Planck.getProperty("/Engine/Deck%1/Speed".arg(activeDeck)).translator.value = 0.0
        }
    }

    property bool azBootGuardActive: true
    readonly property QObjProperty pBootCurDev: Planck.getProperty("/Client/Librarian/DevicesController/CurrentDevice")
    readonly property string bootCurDev: pBootCurDev && pBootCurDev.translator ? pBootCurDev.translator.string : ""
    onBootCurDevChanged: {
        if (azBootGuardActive && bootCurDev !== "") {
            azBootGuardActive = false
            azBootSourceTimer.restart()
        }
    }
    Timer {
        id: azBootGuardExpire
        interval: 9000
        repeat: false
        running: true
        onTriggered: root.azBootGuardActive = false
    }
    Timer {
        id: azBootSourceTimer
        interval: 350
        repeat: false
        running: false
        onTriggered: {
            if (typeof PlanckGUI !== "undefined" && PlanckGUI.views && PlanckGUI.views.sourceScreenView) {
                PlanckGUI.views.sourceScreenView.onQuickSourceButtonClicked()
            }
        }
    }

    Component.onCompleted: {
        if (Config.ui.skin[0] === "Embedded") {
            Planck.createProperty("CalibratePlatter", false, 3)
        }

        if (Config.device.unlockToBoot) {
            PlanckGUI.views.splashScreenController.activateTimers()
        }
    }
}
