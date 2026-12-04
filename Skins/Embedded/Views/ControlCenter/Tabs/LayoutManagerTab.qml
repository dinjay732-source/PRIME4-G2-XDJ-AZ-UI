import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQml.Models 2.12

import EngineOS.UI.Controls 1.0

import Planck 1.0
import "Preferences"
import "Preferences/Entries"
import "Preferences/Entries/Base"
import "Preferences/Entries/Base" as EntryBase
import "Preferences/Base"

ColumnLayout {
    id: layourManagerTab

    readonly property ControlCenterInterface controlCenter: PlanckGUI.views.controlCenter

    Item {
        Layout.preferredHeight: 32
    }

    LayoutViewTab {
        Layout.maximumHeight: 80
        Layout.leftMargin: layourManagerTab.controlCenter.narrow ? 24 : 88
        Layout.rightMargin: layourManagerTab.controlCenter.narrow ? 24 : 88
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.leftMargin: layourManagerTab.controlCenter.narrow ? 24 : 88
        Layout.rightMargin: layourManagerTab.controlCenter.narrow ? 24 : 88

        FlickableTabContent {
            id: flickable
            anchors.fill: parent
            content: [
                PrefsHeadline {
                    text: (Math.scI18n ? Math.scI18n.t("PERFORMANCE LAYOUT") : "PERFORMANCE LAYOUT")
                },
                DeckStyle {},
                DeckLayout {},
                DeckCount {},
                WaveformCount {},
                WaveformOrientation {},
                PadsViewEnable {},
                PerformanceLibraryEnable {},
                DisplayAlbumArt {},
                DJFxEnable {},
                PrefsHeadline {
                    text: (Math.scI18n ? Math.scI18n.t("DECK BEHAVIOR") : "DECK BEHAVIOR")
                    visible: deckSwap.visible || showLayerB.visible
                },
                ShowLayerB {
                    id: showLayerB
                },
                DeckSwap { id: deckSwap },
		PrefsHeadline {
			text: (Math.scI18n ? Math.scI18n.t("ENGINEX VIEW PRESET") : "ENGINEX VIEW PRESET")
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Cue Countdown") : "Cue Countdown")
			checkedExternally: !!root.scCueCountdown
			onClicked: root.scCall("cueCountdown=" + (root.scCueCountdown ? 0 : 1))
		},

		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("UI Scale") : "UI Scale")
			entryWidth: narrow ? 104 : 88
			readonly property var ids: ["110", "105", "100", "95", "90", "85", "80", "75"]
			values: ["110%", "105%", "100%", "95%", "90%", "85%", "80%", "75%"]
			currentValue: values[Math.max(0, ids.indexOf(String(root.scUIScale)))]
			onSelected: function(index) { if (ids[index] !== String(root.scUIScale)) root.scCall("uiScale=" + ids[index]) }
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Dual-Column Browser") : "Dual-Column Browser")
			checkedExternally: !!root.scDualColumn
			onClicked: root.scCall("browserDualColumn=" + (root.scDualColumn ? 0 : 1))
		},

		PrefsHeadline {
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("Track lists show Genre for every sort, or Year, Date Added or Comment when sorted by it") : "Track lists show Genre for every sort, or Year, Date Added or Comment when sorted by it")
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Beat Jump Pad Bank") : "Beat Jump Pad Bank")
			checkedExternally: !!root.scBeatJumpPads
			onClicked: root.scCall("beatJumpPads=" + (root.scBeatJumpPads ? 0 : 1))
		},

		PrefsHeadline {
			visible: !root.scIsMixstream
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("Shift + LOOP: Pad 1 jumps back, Pad 2 jumps forward") : "Shift + LOOP: Pad 1 jumps back, Pad 2 jumps forward")
		},
		PrefsHeadline {
			visible: root.scIsMixstream
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("On-screen pads: Jump −, Jump +, ½ and ×2") : "On-screen pads: Jump −, Jump +, ½ and ×2")
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Pitch Bend → Beat Jump") : "Pitch Bend → Beat Jump")
			visible: root.scIsMixstream
			checkedExternally: !!root.scPitchBendBeatJump
			onClicked: root.scCall("pitchBendBeatJump=" + (root.scPitchBendBeatJump ? 0 : 1))
		},

			EntryBase.ListEntry {
				visible: root.scIsMixstream
				text: (Math.scI18n ? Math.scI18n.t("Deck Bar Quick Action") : "Deck Bar Quick Action")
				readonly property var ids: ["slip", "beatjump", "off"]
				values: ["Slip", "Beat Jump ×1/2 ×2", "Off"]
				currentValue: values[Math.max(0, ids.indexOf(root.scDeckBarAction))]
				onSelected: function(index) { root.scCall("deckBarAction=" + ids[index]) }
			},
			EntryBase.ListEntry {
				visible: root.scIsMixstream
				text: (Math.scI18n ? Math.scI18n.t("FX Slot 1") : "FX Slot 1")
				values: ["Echo", "Echo Out", "Swell Verb", "Delay", "Flanger", "Phaser", "Hold Echo", "Ping Pong", "Recycler", "Roll", "Stutter Out", "Riser", "Pitch Down", "Scale Down", "Reverb", "LFO Verb", "Reverb Drop", "Reverse Verb", "Reverb Rise", "Flanger (-)", "Flex Gate", "BeatBreak", "LFO Filter", "Backspin", "Brake", "Crush"]
				currentValue: (root.scMixstreamFx && root.scMixstreamFx[0]) || "Echo"
				onSelected: function(index) { root.scCall("mixstreamFx1=" + encodeURIComponent(values[index])) }
			},
			EntryBase.ListEntry {
				visible: root.scIsMixstream
				text: (Math.scI18n ? Math.scI18n.t("FX Slot 2") : "FX Slot 2")
				values: ["Echo", "Echo Out", "Swell Verb", "Delay", "Flanger", "Phaser", "Hold Echo", "Ping Pong", "Recycler", "Roll", "Stutter Out", "Riser", "Pitch Down", "Scale Down", "Reverb", "LFO Verb", "Reverb Drop", "Reverse Verb", "Reverb Rise", "Flanger (-)", "Flex Gate", "BeatBreak", "LFO Filter", "Backspin", "Brake", "Crush"]
				currentValue: (root.scMixstreamFx && root.scMixstreamFx[1]) || "Flanger"
				onSelected: function(index) { root.scCall("mixstreamFx2=" + encodeURIComponent(values[index])) }
			},
			EntryBase.ListEntry {
				visible: root.scIsMixstream
				text: (Math.scI18n ? Math.scI18n.t("FX Slot 3") : "FX Slot 3")
				values: ["Echo", "Echo Out", "Swell Verb", "Delay", "Flanger", "Phaser", "Hold Echo", "Ping Pong", "Recycler", "Roll", "Stutter Out", "Riser", "Pitch Down", "Scale Down", "Reverb", "LFO Verb", "Reverb Drop", "Reverse Verb", "Reverb Rise", "Flanger (-)", "Flex Gate", "BeatBreak", "LFO Filter", "Backspin", "Brake", "Crush"]
				currentValue: (root.scMixstreamFx && root.scMixstreamFx[2]) || "Delay"
				onSelected: function(index) { root.scCall("mixstreamFx3=" + encodeURIComponent(values[index])) }
			},
			EntryBase.ListEntry {
				visible: root.scIsMixstream
				text: (Math.scI18n ? Math.scI18n.t("FX Slot 4") : "FX Slot 4")
				values: ["Echo", "Echo Out", "Swell Verb", "Delay", "Flanger", "Phaser", "Hold Echo", "Ping Pong", "Recycler", "Roll", "Stutter Out", "Riser", "Pitch Down", "Scale Down", "Reverb", "LFO Verb", "Reverb Drop", "Reverse Verb", "Reverb Rise", "Flanger (-)", "Flex Gate", "BeatBreak", "LFO Filter", "Backspin", "Brake", "Crush"]
				currentValue: (root.scMixstreamFx && root.scMixstreamFx[3]) || "Phaser"
				onSelected: function(index) { root.scCall("mixstreamFx4=" + encodeURIComponent(values[index])) }
			},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Hide Roll Triplets (1/4T, 1/2T)") : "Hide Roll Triplets (1/4T, 1/2T)")
			checkedExternally: !!root.scRollHideTriplets
			onClicked: root.scCall("rollHideTriplets=" + (root.scRollHideTriplets ? 0 : 1))
		},

		PrefsHeadline {
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("Roll pads show straight 1/32 to 4 beats after restart") : "Roll pads show straight 1/32 to 4 beats after restart")
		},
			EntryBase.ListEntry {
				text: (Math.scI18n ? Math.scI18n.t("Pad Mode Button 1") : "Pad Mode Button 1")
				readonly property var ids: ["Default", "CUES", "LOOPS", "AUTO", "ROLL", "SLICER", "FIXED", "SAMPLER", "STEMS", "BEAT_JUMP"]
				values: ["Default", "Hot Cue", "Saved Loop", "Auto Loop", "Roll", "Slicer", "Slicer Loop", "Sampler", "Stems", "Beat Jump"]
				currentValue: values[Math.max(0, ids.indexOf((root.scPadModeSlots && root.scPadModeSlots[0]) || "Default"))]
				onSelected: function(index) { root.scCall("padModeSlot1=" + ids[index]) }
			},
			EntryBase.ListEntry {
				text: (Math.scI18n ? Math.scI18n.t("Pad Mode Button 2") : "Pad Mode Button 2")
				readonly property var ids: ["Default", "CUES", "LOOPS", "AUTO", "ROLL", "SLICER", "FIXED", "SAMPLER", "STEMS", "BEAT_JUMP"]
				values: ["Default", "Hot Cue", "Saved Loop", "Auto Loop", "Roll", "Slicer", "Slicer Loop", "Sampler", "Stems", "Beat Jump"]
				currentValue: values[Math.max(0, ids.indexOf((root.scPadModeSlots && root.scPadModeSlots[1]) || "Default"))]
				onSelected: function(index) { root.scCall("padModeSlot2=" + ids[index]) }
			},
			EntryBase.ListEntry {
				text: (Math.scI18n ? Math.scI18n.t("Pad Mode Button 3") : "Pad Mode Button 3")
				readonly property var ids: ["Default", "CUES", "LOOPS", "AUTO", "ROLL", "SLICER", "FIXED", "SAMPLER", "STEMS", "BEAT_JUMP"]
				values: ["Default", "Hot Cue", "Saved Loop", "Auto Loop", "Roll", "Slicer", "Slicer Loop", "Sampler", "Stems", "Beat Jump"]
				currentValue: values[Math.max(0, ids.indexOf((root.scPadModeSlots && root.scPadModeSlots[2]) || "Default"))]
				onSelected: function(index) { root.scCall("padModeSlot3=" + ids[index]) }
			},
			EntryBase.ListEntry {
				text: (Math.scI18n ? Math.scI18n.t("Pad Mode Button 4") : "Pad Mode Button 4")
				readonly property var ids: ["Default", "CUES", "LOOPS", "AUTO", "ROLL", "SLICER", "FIXED", "SAMPLER", "STEMS", "BEAT_JUMP"]
				values: ["Default", "Hot Cue", "Saved Loop", "Auto Loop", "Roll", "Slicer", "Slicer Loop", "Sampler", "Stems", "Beat Jump"]
				currentValue: values[Math.max(0, ids.indexOf((root.scPadModeSlots && root.scPadModeSlots[3]) || "Default"))]
				onSelected: function(index) { root.scCall("padModeSlot4=" + ids[index]) }
			},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Swap Loop / Beat Jump") : "Swap Loop / Beat Jump")
			visible: root.scHasAutoLoopKnob
			checkedExternally: !!root.scSwapLoopOrder
			onClicked: root.scCall("swapLoopOrder=" + (root.scSwapLoopOrder ? 0 : 1))
		},

		EntryBase.SwitchEntry { // #201 Show Linked Player: Off = stock player layouts (restart), On = linked 4-deck layout (Waveforms switches Paired <-> 4 Decks live)
			id: scLinkedViewEntry
			objectName: "EngineX_ShowLinkedPlayer"
			text: (Math.scI18n ? Math.scI18n.t("Show Linked Player") : "Show Linked Player")
			visible: root.scIsPlayerBoard
			checkedExternally: !!root.scFourDeckOn
			onClicked: root.scRestartCall("fourDeckWaveform=" + (root.scFourDeckOn ? 0 : 1))
		},
		PrefsHeadline { // Stock on a player: its single / dual layer views are stock's own switches
			visible: root.scIsPlayerBoard && !root.scFourDeckOn
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("Single / Dual layer: Shift + Layer, or Layout > PERFORMANCE LAYOUT > Deck Layout") : "Single / Dual layer: Shift + Layer, or Layout > PERFORMANCE LAYOUT > Deck Layout")
		},
		PrefsHeadline { // #201: one short line on the active layout + this player's deck(s), plus Deck Role note when a role cannot pair
			id: scLinkedViewNote
			objectName: "EngineX_ShowLinkedPlayerNote"
			visible: root.scIsPlayerBoard && root.scFourDeckOn
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			// translate() leaves lines with comparisons alone: pick by index.
			text: [(Math.scI18n ? Math.scI18n.t("4 waveforms: all four decks") : "4 waveforms: all four decks"), (Math.scI18n ? Math.scI18n.t("2 decks: your deck and the other player's deck") : "2 decks: your deck and the other player's deck"), (Math.scI18n ? Math.scI18n.t("4 decks, 2 waveforms") : "4 decks, 2 waveforms"), (Math.scI18n ? Math.scI18n.t("2 decks: needs Deck Role Auto, 1 or 2") : "2 decks: needs Deck Role Auto, 1 or 2")][root.scLinkedViewNoteIndex] + (root.scOwnDeckLabel ? " · " + (Math.scI18n ? Math.scI18n.t("This player: Deck %1") : "This player: Deck %1").arg(root.scOwnDeckLabel) : "")
		},
		EntryBase.ListEntry {
			id: scFourDeckRoleEntry
			objectName: "EngineX_FourDeckRole"
			text: (Math.scI18n ? Math.scI18n.t("Deck Role") : "Deck Role")
			entryWidth: 104
			visible: root.scIsPlayerBoard && root.scFourDeckOn
			readonly property var ids: root.scDecksTwo ? ["auto", "1", "2"] : ["auto", "13", "24", "12", "34", "1", "2"]
			readonly property string roleChoice: root.scDecksTwo ? (root.scFourDeckRoleSetting === "13" ? "1" : root.scFourDeckRoleSetting === "24" ? "2" : root.scFourDeckRoleSetting) : root.scFourDeckRoleSetting
			readonly property int roleIdx: ids.indexOf(roleChoice)
			values: root.scDecksTwo ? ["Auto", "1", "2"] : ["Auto", "1+3", "2+4", "1+2", "3+4", "1", "2"]
			currentValue: roleIdx >= 0 ? values[roleIdx] : ""
			onSelected: function(index) { if (ids[index] !== roleChoice) root.scRestartCall("fourDeckRole=" + ids[index]) }
		},
		PrefsHeadline { // #201: warn plainly on both units when two linked players control the same deck
			id: scFourDeckRoleNote
			objectName: "EngineX_FourDeckRoleConflictNote"
			visible: root.scIsPlayerBoard && root.scFourDeckOn && root.scRoleConflict !== 0
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#ffb74d"
			text: (Math.scI18n ? Math.scI18n.t("Both players are on Deck %1 — change Deck Role on one player") : "Both players are on Deck %1 — change Deck Role on one player").arg(root.scRoleConflictLabel)
		},
		EntryBase.ListEntry {
			id: scShadowModeEntry
			readonly property var ids: ["auto", "engine", "cdj"]
			readonly property int at: Math.max(0, ids.indexOf(root.scShadowMode))
			text: (Math.scI18n ? Math.scI18n.t("Shadow Deck Mode") : "Shadow Deck Mode")
			visible: root.scIsPlayerBoard && root.scFourDeckOn
			entryWidth: 176 // "All Engine Mode" does not fit the stock 136
			values: ["Auto", "All Engine Mode", "All CDJ Mode"]
			currentValue: values[at]
			// Live (#201): stream-sync reads the mode per request and the QML follows each slot's path.
			onSelected: function(index) { if (index !== at) root.scCall("shadowMode=" + ids[index]) }
		},
		PrefsHeadline { // one sentence on the selected mode; too long for the row itself
			visible: root.scIsPlayerBoard && root.scFourDeckOn
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: [(Math.scI18n ? Math.scI18n.t("Auto: copyable tracks load locally like a local deck; uncopyable CDJ tracks show CDJ waveforms") : "Auto: copyable tracks load locally like a local deck; uncopyable CDJ tracks show CDJ waveforms"), (Math.scI18n ? Math.scI18n.t("All Engine Mode: Engine loads every source and shows it exactly like a local deck") : "All Engine Mode: Engine loads every source and shows it exactly like a local deck"), (Math.scI18n ? Math.scI18n.t("All CDJ Mode: no track is loaded for any source (CDJ / Pro DJ Link view)") : "All CDJ Mode: no track is loaded for any source (CDJ / Pro DJ Link view)")][scShadowModeEntry.at]
		},

		EntryBase.ListEntry { // a linked player on a channel while its input is Line / AUX (console_line_view)
			id: scConsoleLineEntry
			text: (Math.scI18n ? Math.scI18n.t("Linked View") : "Linked View")
			entryWidth: 176
			visible: root.scConsoleLineBoard
			readonly property int at: root.scConsoleLine ? 1 : 0
			values: ["Stock", "Line In"]
			currentValue: values[at]
			onSelected: function(index) { if (index !== at) root.scCall("consoleLineView=" + index) }
		},
		PrefsHeadline {
			visible: root.scConsoleLineBoard
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("Line In: a linked player is shown on a channel while its input is Line or AUX; nothing is loaded and no deck is taken") : "Line In: a linked player is shown on a channel while its input is Line or AUX; nothing is loaded and no deck is taken")
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Show Console") : "Show Console")
			visible: root.scIsPlayerBoard && root.scFourDeckOn
			checkedExternally: !!root.scShowConsole
			onClicked: root.scCall("consoleDecks=" + (root.scShowConsole ? 0 : 1))
		},

		PrefsHeadline {
			visible: root.scIsPlayerBoard && root.scFourDeckOn
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("Show Console: the loaded decks of a linked console appear in this player's free lanes; display only") : "Show Console: the loaded decks of a linked console appear in this player's free lanes; display only")
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Share Decks") : "Share Decks")
			visible: root.scIsPlayerBoard && !root.scFourDeckOn
			checkedExternally: !!root.scShareDecks
			onClicked: root.scCall("shareDecks=" + (root.scShareDecks ? 0 : 1))
		},

		PrefsHeadline {
			visible: root.scIsPlayerBoard && !root.scFourDeckOn
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			Layout.preferredHeight: implicitHeight
			color: "#9a9a9a"
			text: (Math.scI18n ? Math.scI18n.t("Share Decks: a linked console set to Line In shows this player's deck on a channel whose input is Line or AUX; display only, sent only while it asks") : "Share Decks: a linked console set to Line In shows this player's deck on a channel whose input is Line or AUX; display only, sent only while it asks")
		}
            ]
        }
    }
}
