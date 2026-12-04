import QtQuick 2.12
import "Base"

SectionWithModel {
	label: (Math.scI18n ? Math.scI18n.t("Cloud") : "Cloud")

	labelVisible: true
	SwitchEntry {
		text: "NAS"
		objectName: "EngineX_NASSwitch"
		visible: !root.scOff("gateway")
		icon.source: root.scIcon("nas")
		icon.useOriginal: true
		checkedExternally: root.scNasOn
		onClicked: root.scSwitchServers("nas", !root.scNasOn)
	}
	PrefsButtonEntry {
		text: (Math.scI18n ? Math.scI18n.t("NAS Servers") : "NAS Servers")
		objectName: "EngineX_NASServers"
		buttonText: (Math.scI18n ? Math.scI18n.t("Edit") : "Edit")
		visible: !root.scOff("gateway") && root.scNasOn
		onClicked: { root.scLoginOpen = ""; root.scLoginBegin("nas") }
	}
	SwitchEntry {
		text: "WebDAV"
		objectName: "EngineX_WebDAVSwitch"
		visible: !root.scOff("gateway")
		icon.source: root.scIcon("webdav")
		icon.useOriginal: true
		checkedExternally: root.scWebdavOn
		onClicked: root.scSwitchServers("webdav", !root.scWebdavOn)
	}
	PrefsButtonEntry {
		text: (Math.scI18n ? Math.scI18n.t("WebDAV Servers") : "WebDAV Servers")
		objectName: "EngineX_WebDAVServers"
		buttonText: (Math.scI18n ? Math.scI18n.t("Edit") : "Edit")
		visible: !root.scOff("gateway") && root.scWebdavOn
		onClicked: { root.scLoginOpen = ""; root.scLoginBegin("webdav") }
	}
    model: Planck.librarianController.streamingInterfaceController.providerModel
    delegate: SwitchEntry {
        text: provider.displayName
        icon {
            source: isEaasService ? "" : `qrc:/Skins/UIKit/Icons/Source${provider.name}.png`
        }
        visible: isCloudService
        checked: provider.integrated
        onClicked: provider.integrated = !provider.integrated
    }
}
