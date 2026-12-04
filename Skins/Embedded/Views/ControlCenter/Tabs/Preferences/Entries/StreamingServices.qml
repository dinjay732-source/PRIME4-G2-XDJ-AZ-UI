import QtQuick 2.12
import QtQuick.Layouts 1.12
import "Base"

SectionWithModel {
	label: (Math.scI18n ? Math.scI18n.t("Streaming") : "Streaming")

	Repeater {
		model: root.scServices.filter(s => s.id !== "rekordbox").filter(s => s.id !== "nas").filter(s => s.id !== "webdav") // libraries, not services to switch
		SwitchEntry {
			text: modelData.name
			visible: !root.scOff("gateway")
			icon.source: root.scIcon(modelData.id)
			icon.useOriginal: true
			checkedExternally: root.scSources.indexOf(modelData.id) >= 0
			onClicked: root.scSetSource(modelData.id, !(root.scSources.indexOf(modelData.id) >= 0))
		}
	}
    model: Planck.librarianController.streamingInterfaceController.providerModel
    delegate: SwitchEntry {
        text: provider.displayName
        icon {
            objectName: "StreamingDelegateIcon"
            source: {
                if (isEaasService) {
                    return ""
                } else if (isCloudService) {
                    return `qrc:/Skins/UIKit/Icons/Source${provider.name}.png`
                } else {
                    return `qrc:/Skins/UIKit/Icons/Source${provider.name}Colored.png`
                }
            }
            useOriginal: true
        }
		visible: !isCloudService && !isEaasService && ["TIDAL", "Tidal", "SoundCloud", "Beatport LINK"].indexOf(provider.name) < 0
        checked: provider.integrated
        onClicked: provider.integrated = !provider.integrated
    }
}
