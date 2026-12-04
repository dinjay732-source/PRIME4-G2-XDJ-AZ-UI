import QtQuick 2.12
import QtQuick.Layouts 1.12
import "Entries"
import "Entries/Base" as EntryBase
import Planck 1.0
import "Base"

FlickableTabContent {
    content: [LightingServices {}, SyncServices {}, StreamingServices {}, CloudServices {}, SpotifyEnable {},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Streaming Quality") : "Streaming Quality")
			visible: !root.scOff("gateway")
			readonly property var ids: ["flac", "320k"]
			values: ["Lossless", "320kbps"]
			currentValue: values[Math.max(0, ids.indexOf(root.scQuality))]
			onSelected: function(index) { root.scCall("quality=" + ids[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("NetEase Download") : "NetEase Download")
			visible: !root.scOff("gateway")
			readonly property var ids: ["official", "deemix"]
			values: ["Official", "Deemix First"]
			currentValue: values[Math.max(0, ids.indexOf(root.scNeteaseMode))]
			onSelected: function(index) { root.scCall("neteaseMode=" + ids[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Spotify Audio Source") : "Spotify Audio Source")
			visible: !root.scOff("gateway")
			readonly property var ids: ["auto", "deezer", "netease", "beatport", "applemusic", "soundcloud"]
			values: ["Auto", "Deezer", "NetEase", "Beatport", "Apple Music", "SoundCloud"]
			currentValue: values[Math.max(0, ids.indexOf(root.scSpotifySource))]
			onSelected: function(index) { root.scCall("spotifySource=" + ids[index]) }
		},
		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Stems Processing") : "Stems Processing")
			visible: !root.scIsAZ04
			readonly property var ids: ["auto", "lan", "server", "local"]
			values: ["Auto", "LAN Computer", "Server", "On Deck"]
			currentValue: values[Math.max(0, ids.indexOf(root.scStemsTarget))]
			onSelected: function(index) { root.scCall("stemsTarget=" + ids[index]) }
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Live Stream") : "Live Stream")
			objectName: "ControlCenter_LiveStream"
			visible: !root.scOff("dsp-guards")
			checkedExternally: !!root.scBroadcastOn
			onClicked: root.scCall("broadcast=" + (root.scBroadcastOn ? 0 : 1))
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Pro DJ Link") : "Pro DJ Link")
			visible: !root.scOff("rb-bridge")
			checkedExternally: !!root.scProlinkShare
			onClicked: root.scCall("prolinkShare=" + (root.scProlinkShare ? 0 : 1))
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Remote Load (LAN API)") : "Remote Load (LAN API)")
			checkedExternally: !!root.scRemoteLoad
			onClicked: root.scCall("remoteLoad=" + (root.scRemoteLoad ? 0 : 1))
		}]
}
