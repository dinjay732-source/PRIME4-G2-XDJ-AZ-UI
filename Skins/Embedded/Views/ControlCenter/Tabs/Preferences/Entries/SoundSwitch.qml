import QtQuick 2.12
import Planck 1.0
import StateMap 1.0
import "Base"

PrefsConditionalEntry {
    readonly property QObjProperty pSoundSwitchView: Planck.getProperty("/GUI/SoundSwitchView")

    active: pSoundSwitchView.translator
    sourceComponent: ButtonSwitchEntry {
        readonly property QObjProperty pSoundSwitchEnabled: Planck.getProperty("/GUI/SoundSwitchViewEnabled")

        text: (Math.scI18n ? Math.scI18n.t("Engine Lighting") : "Engine Lighting")
        icon {
            source: Qt.resolvedUrl("img/icon_lighting.png")
            width: 54
        }
        checked: pSoundSwitchEnabled.translator.state
        property bool scLightingChoice: false
        function scSaveLighting(retry) {
            const next = scLightingChoice
            const req = new XMLHttpRequest()
            req.onreadystatechange = function() {
                if (req.readyState !== 4 || next !== scLightingChoice) return
                if (req.status !== 200 && !retry) scLightingRetry.restart()
            }
            req.open("POST", "http://127.0.0.1:8080/v1/enginex/ui?engineLighting=" + (next ? "1" : "0"))
            req.send()
        }
        Timer { id: scLightingRetry; interval: 1500; onTriggered: scSaveLighting(true) }
        onClicked: {
            const next = !pSoundSwitchEnabled.translator.state
            pSoundSwitchEnabled.translator.state = next
            const SoundSwitch = root.scLightingBackend
            if (!next && typeof SoundSwitch !== "undefined" && SoundSwitch && typeof SoundSwitch.stopBackend === "function")
                SoundSwitch.stopBackend()
            scLightingRetry.stop()
            scLightingChoice = next
            scSaveLighting(false)
        }
        buttonUrl: Qt.resolvedUrl("img/icon_settings.png")
        accessoryVisible: checked
        onButtonClicked: {
            PlanckGUI.views.controlCenter.close()
            pSoundSwitchView.translator.state = true
        }
    }
}
