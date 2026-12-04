import QtQuick 2.12
import QtQuick.Layouts 1.12
import "Entries"
import "Entries/Base" as EntryBase
import Planck 1.0
import "Base"

FlickableTabContent {
    content: [
        MotorizedPlatterStart {},
        MotorizedPlatterTorque {},
        TrackSpeed {},
        TurntableMode {},
        TrackStartPosition {},
        MaintainPlayState {},
        CensorBehavior {},
        StemFxBehavior {},
        DefaultSpeedRange {},
        NudgeSensitivity {},
        SyncMode {},
        SyncButtonAction {},
        PitchControlType {},
        PitchBendBehavior {},
        KeySyncMode {},
		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Restore BPM on Sync Off") : "Restore BPM on Sync Off")
			checkedExternally: !!root.scRestoreBpmOnUnsync
			onClicked: root.scCall("restoreBpmOnUnsync=" + (root.scRestoreBpmOnUnsync ? 0 : 1))
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Master Soft Clipper") : "Master Soft Clipper")
			visible: !root.scOff("dsp-guards")
			checkedExternally: !!root.scMasterLimiter
			onClicked: root.scCall("masterLimiter=" + (root.scMasterLimiter ? 0 : 1))
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Auto-Gain") : "Auto-Gain")
			visible: !root.scOff("dsp-guards")
			checkedExternally: !!root.scAutoGain
			onClicked: root.scCall("autoGain=" + (root.scAutoGain ? 0 : 1))
		},

		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Layer A Output") : "Layer A Output")
			visible: root.scIsPlayerBoard && !root.scOff("dsp-guards") && !root.scOff("phono-out")
			readonly property var ids: ["line", "2mv", "5mv", "10mv", "20mv"]
			values: ["Line", "Phono 2 mV", "Phono 5 mV", "Phono 10 mV", "Phono 20 mV"]
			currentValue: values[Math.max(0, ids.indexOf(root.scPhonoA))]
			onSelected: function(index) { root.scConfirmPhono("A", ids[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Layer B Output") : "Layer B Output")
			visible: root.scIsPlayerBoard && !root.scOff("dsp-guards") && !root.scOff("phono-out")
			readonly property var ids: ["line", "2mv", "5mv", "10mv", "20mv"]
			values: ["Line", "Phono 2 mV", "Phono 5 mV", "Phono 10 mV", "Phono 20 mV"]
			currentValue: values[Math.max(0, ids.indexOf(root.scPhonoB))]
			onSelected: function(index) { root.scConfirmPhono("B", ids[index]) }
		},
		Text {
			visible: root.scIsPlayerBoard && !root.scOff("dsp-guards") && !root.scOff("phono-out")
			Layout.fillWidth: true
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			color: (root.scPhonoA !== "line" || root.scPhonoB !== "line") ? "#f0a030" : "#9a9a9a"
			font.pixelSize: 16
			text: (Math.scI18n ? Math.scI18n.t("Connect RCA to mixer PHONO input with amplifier muted first; Safe Mode or stock firmware restores full 2 Vrms Line level!") : "Connect RCA to mixer PHONO input with amplifier muted first; Safe Mode or stock firmware restores full 2 Vrms Line level!")
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Fader Echo") : "Fader Echo")
			visible: root.scHasMixer && !root.scHasStockTransitionTile && !root.scHasHardwareFaderFxButtons && !root.scOff("dsp-guards")
			checkedExternally: !!root.scUpfaderEcho
			onClicked: root.scCall("upfaderEcho=" + (root.scUpfaderEcho ? 0 : 1))
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Stems EQ Mode") : "Stems EQ Mode")
			visible: root.scHasStemsEq && !root.scOff("stems-eq")
			checkedExternally: !!root.scStemsEqMode
			onClicked: root.scCall("stemsEqMode=" + (root.scStemsEqMode ? 0 : 1))
		},

		EntryBase.PrefsConditionalEntry {
			active: root.scIsMixstream && root.scHasStemsEq
			sourceComponent: EntryBase.ListEntry {
				objectName: "EngineX_StemsEqDecks"
				text: (Math.scI18n ? Math.scI18n.t("Stems EQ") : "Stems EQ")
				values: ["Deck 1", "Deck 2"]
				readonly property var modes: [1, 2].map(ch => Planck.getProperty("/Engine/Mixer/Channel" + ch + "/ChannelStrip/Mode").translator)
				currentValue: values.filter((name, i) => modes[i].index === 1)
				onSelected: function(index) { modes[index].index = modes[index].index === 1 ? 0 : 1 }
			}
		},

		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Color FX Style") : "Color FX Style")
			// Played by each channel's filter knob; shown only where the hook installed that (its ready marker).
			visible: root.scColorFxAvailable && !root.scOff("dsp-guards")
			readonly property var ids: ["off", "spiral", "pitch_echo", "slip_roll", "dub_echo", "space", "filter"]
			values: ["Off", "Spiral", "Pitch Echo", "Slip Roll", "Dub Echo", "Space", "Filter"]
			currentValue: values[Math.max(0, ids.indexOf(root.scPioneerFx))]
			onSelected: function(index) { root.scCall("pioneerFx=" + ids[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Color FX Button") : "Color FX Button")
			visible: root.scColorFxAvailable && root.scPioneerFx !== "off" && !root.scOff("dsp-guards")
			readonly property var ids: ["all", "filter", "echo", "wash", "noise", "reverb"]
			values: ["All", "Filter", "Echo", "Wash", "Noise", "Reverb"]
			currentValue: values[Math.max(0, ids.indexOf(root.scColorFxSlot))]
			onSelected: function(index) { root.scCall("colorFxSlot=" + ids[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("PX Delay Time Mode") : "PX Delay Time Mode")
			visible: root.scHasPxDelay && !root.scOff("dsp-guards")
			entryWidth: 232 // two long labels in every language ("Predeterminado (desactivado)"): the 136 px default made them run into each other
			values: ["Default (Off)", "Milliseconds (ms)"]
			currentValue: values[root.scFxTimeMode === "ms" ? 1 : 0]
			onSelected: function(index) { root.scCall("fxTimeMode=" + (index === 1 ? "ms" : "beats")) }
		},
		Text {
			visible: root.scHasPxDelay && !root.scOff("dsp-guards")
			Layout.fillWidth: true
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			color: "#9a9a9a"
			font.pixelSize: 16
			text: (Math.scI18n ? Math.scI18n.t("Spiral / Pitch Echo / Dub Echo only; stock Beat FX stay in beats") : "Spiral / Pitch Echo / Dub Echo only; stock Beat FX stay in beats")
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("PX Delay Time (ms)") : "PX Delay Time (ms)")
			visible: root.scHasPxDelay && root.scFxTimeMode === "ms" && !root.scOff("dsp-guards")
			readonly property var times: [10, 18, 33, 60, 110, 200, 364, 500, 663, 1207, 2197, 4000]
			values: times.map(n => String(n))
			currentValue: String(root.scFxTimeMs)
			onSelected: function(index) { root.scCall("fxTimeMs=" + times[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("FX Select Popup") : "FX Select Popup")
			visible: root.scFxSelectorAvailable && !root.scOff("dsp-guards")
			readonly property var ids: [0, 1500, 3000, 5000, 8000]
			values: ["Manual", "1.5 s", "3 s", "5 s", "8 s"]
			currentValue: values[Math.max(0, ids.indexOf(root.scFxSelectTimeoutMs))]
			onSelected: function(index) { root.scCall("fxSelectTimeoutMs=" + ids[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("FX Knob Sensitivity") : "FX Knob Sensitivity")
			visible: root.scFxSelectorAvailable && !root.scOff("dsp-guards")
			readonly property var ids: [6, 4, 3, 2, 1]
			values: ["Slowest", "Slow", "Normal", "Fast", "Fastest"]
			currentValue: values[Math.max(0, ids.indexOf(root.scFxKnobStep))]
			onSelected: function(index) { root.scCall("fxKnobStep=" + ids[index]) }
		}
    ]
}
