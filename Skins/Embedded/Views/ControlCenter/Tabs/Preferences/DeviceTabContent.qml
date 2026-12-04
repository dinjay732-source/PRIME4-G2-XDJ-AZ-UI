import QtQuick 2.12
import QtQuick.Layouts 1.12
import "Entries"
import "Entries/Base" as EntryBase
import Planck 1.0
import "Base"

FlickableTabContent {
    content: [

		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Language") : "Language")
			readonly property var ids: ["en", "zh-Hans", "zh-Hant", "es"]
			values: ["English", "简体中文", "繁體中文", "Español"]
			currentValue: values[Math.max(0, ids.indexOf(root.scLang))]
			onSelected: function(index) {
				if (ids[index] !== root.scLang) root.scCall("lang=" + ids[index])
			}
		},

		EntryBase.ListEntry {
			text: (Math.scI18n ? Math.scI18n.t("Pad LED Brightness") : "Pad LED Brightness")
			readonly property var ids: [100, 80, 60, 40, 20]
			values: ["100%", "80%", "60%", "40%", "20%"]
			currentValue: values[Math.max(0, ids.indexOf(root.scLedBrightness))]
			onSelected: function(index) { root.scCall("ledBrightness=" + ids[index]) }
		},

		EntryBase.PrefsButtonEntry {
			text: (Math.scI18n ? Math.scI18n.t("Power") : "Power")
			buttonText: (Math.scI18n ? Math.scI18n.t("Turn Off") : "Turn Off")
			onClicked: Planck.quit(QuitReasons.Poweroff, false)
		},

        EntryBase.ListEntry {
            text: (Math.scI18n ? Math.scI18n.t("Copy settings from another deck") : "Copy settings from another deck")
            objectName: "EngineX_CopySettings"
            values: ["Select a deck"].concat(root.scCopyState.peers || [])
            currentValue: values[0]
            onSelected: function(index) { if (index > 0) root.scCopyBegin(values[index]) }
        },
        EntryBase.PrefsButtonEntry {
            text: (Math.scI18n ? Math.scI18n.t("Undo last copy") : "Undo last copy")
            objectName: "EngineX_UndoSettings"
            buttonText: "Undo"
            enabled: !!root.scCopyState.undo || !!root.scCopyState.rollback
            onClicked: root.scCopyUndo()
        },
        EntryBase.ListEntry {
            text: (Math.scI18n ? Math.scI18n.t("Copy logins from another deck") : "Copy logins from another deck")
            objectName: "EngineX_DeckShare"
            values: ["Select a deck"].concat(root.scShareState.peers || [])
            currentValue: values[0]
            onSelected: function(index) { if (index > 0) root.scShareBegin(values[index]) }
        },
        EntryBase.PrefsButtonEntry {
            text: (Math.scI18n ? Math.scI18n.t("Undo copied logins") : "Undo copied logins")
            objectName: "EngineX_UndoDeckShare"
            buttonText: "Undo"
            enabled: !!root.scShareState.undo
            onClicked: root.scShareUndo()
        },

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("High-speed SD card") : "High-speed SD card")
			objectName: "EngineX_SdHighSpeed"
			visible: !root.scIsAZ04
			checkedExternally: !!root.scSdHighSpeed
			onClicked: root.scCall("sdHighSpeed=" + (root.scSdHighSpeed ? 0 : 1))
		},
		Text {
			objectName: "EngineX_SdHighSpeedHint"
			visible: !root.scIsAZ04
			Layout.fillWidth: true
			Layout.preferredHeight: implicitHeight
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			color: "#9a9a9a"
			font.pixelSize: 16
			text: (Math.scI18n ? Math.scI18n.t("Experimental: faster SD card reading (about 2x). Turn off if the SD card is not recognised.") : "Experimental: faster SD card reading (about 2x). Turn off if the SD card is not recognised.")
		},
		Text {
			objectName: "EngineX_SdHighSpeedPending"
			visible: !root.scIsAZ04 && root.scSdHighSpeedPending
			Layout.fillWidth: true
			Layout.preferredHeight: implicitHeight
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			color: "#ffb74d"
			font.pixelSize: 16
			text: (Math.scI18n ? Math.scI18n.t("Applies at next start or SD insert") : "Applies at next start or SD insert")
		},

		EntryBase.SwitchEntry {
			id: scRemoteAccessRow
			objectName: "EngineX_RemoteAccess"
			text: (Math.scI18n ? Math.scI18n.t("Remote access") : "Remote access")
			checkedExternally: !!root.scRemoteAccess
			onClicked: root.scTunnelToggle(!root.scRemoteAccess)
		},
		Text {
			objectName: "EngineX_RemoteAccessStatus"
			Layout.fillWidth: true
			Layout.preferredHeight: implicitHeight
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			color: root.scRemoteAccessStatus === "error" ? "#ff6b6b" : "#9a9a9a"
			font.pixelSize: 16
			text: root.scRemoteAccessLine()
			textFormat: Text.PlainText
		},
		Text {
			objectName: "EngineX_RemoteAccessHint"
			Layout.fillWidth: true
			Layout.preferredHeight: implicitHeight
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			color: "#9a9a9a"
			font.pixelSize: 16
			text: (Math.scI18n ? Math.scI18n.t("Scan the QR code at the bottom of About / Update to open the console") : "Scan the QR code at the bottom of About / Update to open the console")
		},
		PlayerNumber { },
        WiFi {},
        Bluetooth {},
        StemsDownload {},
        Time {},
        ClockFormat {},
        TimeZone {},
        TimeZoneAutoset {},
        HotCueCountdown {},
        ScratchMode {},
        PlatterCalibration {},

		EntryBase.ListEntry {
			objectName: "EngineX_JogInvertLeft"
			text: root.scIsPlayerBoard ? (Math.scI18n ? Math.scI18n.t("Reverse Jog Wheel") : "Reverse Jog Wheel") : (Math.scI18n ? Math.scI18n.t("Reverse Left Jog Wheel") : "Reverse Left Jog Wheel")
			visible: root.scHasJogWheel
			values: ["Off", "On"]
			currentValue: values[root.scReverseJogLeft ? 1 : 0]
			onSelected: function(index) { root.scCall("jogInvertLeft=" + index) }
		},
		EntryBase.ListEntry {
			objectName: "EngineX_JogInvertRight"
			text: (Math.scI18n ? Math.scI18n.t("Reverse Right Jog Wheel") : "Reverse Right Jog Wheel")
			visible: root.scHasJogWheel && !root.scIsPlayerBoard
			values: ["Off", "On"]
			currentValue: values[root.scReverseJogRight ? 1 : 0]
			onSelected: function(index) { root.scCall("jogInvertRight=" + index) }
		},
        PlayheadPosition {},
        HideTitleArtist {},
        TrackPreview {},
        PreviewVolume {},
        ScreensaverEntry {},
        ScreenBrightness {},
        ScreenBrightnessOnBattery {},
        BrowseEncoderBehavior {},
        MPCeLEDBloom {}
    ]
}
