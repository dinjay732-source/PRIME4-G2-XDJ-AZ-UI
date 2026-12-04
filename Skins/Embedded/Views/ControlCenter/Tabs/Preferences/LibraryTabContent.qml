import QtQuick 2.12
import QtQuick.Layouts 1.12
import "Entries"
import "Entries/Base" as EntryBase
import Planck 1.0
import "Base"

FlickableTabContent {
    content: [
        StemsList {},
		Text {
			visible: !(typeof root !== "undefined" && root && root.scIsAZ04)
			Layout.fillWidth: true
			leftPadding: 24; rightPadding: 24
			wrapMode: Text.WordWrap
			color: "#9a9a9a"
			font.pixelSize: 16
			text: root.scLanStemsLine(root.scLanStemsInfo, root.scLang)
		},
        KeyNotation {},
        KeyFilter {},
        BPMRange {},
        BPMFilterTolerance {},
        CollectionBrowseBehavior {},
		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("OmniSource (Drives in Streaming)") : "OmniSource (Drives in Streaming)")
			checkedExternally: !!root.scOmniSource
			onClicked: root.scCall("omniSource=" + (root.scOmniSource ? 0 : 1))
		},

		EntryBase.SwitchEntry {
			text: (Math.scI18n ? Math.scI18n.t("Tracklist Waveform") : "Tracklist Waveform")
			checkedExternally: !!root.scTracklistWaveform
			onClicked: root.scCall("tracklistWaveform=" + (root.scTracklistWaveform ? 0 : 1))
		},

			EntryBase.ListEntry {
				id: scRbLibraryViewEntry
				readonly property var ids: ["folders", "merged", "device", "onelibrary"]
				readonly property int at: Math.max(0, ids.indexOf(root.scRbLibraryView))
				text: (Math.scI18n ? Math.scI18n.t("rekordbox Library View") : "rekordbox Library View")
				entryWidth: 176
				values: ["Three Folders", "Merged", "Device Library", "OneLibrary"]
				currentValue: values[at]
				onSelected: function(index) { if (index !== at) root.scCall("rbLibraryView=" + ids[index]) }
			},
			Text {
				Layout.fillWidth: true
				Layout.preferredHeight: implicitHeight
				leftPadding: 24; rightPadding: 24
				wrapMode: Text.WordWrap
				color: "#9a9a9a"
				font.pixelSize: 16
				text: (Math.scI18n ? Math.scI18n.t("Applies at next insert") : "Applies at next insert")
			}
    ]
}
