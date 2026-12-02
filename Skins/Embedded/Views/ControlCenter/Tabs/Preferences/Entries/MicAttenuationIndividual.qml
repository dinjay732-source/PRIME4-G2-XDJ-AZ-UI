import QtQuick 2.12
import QtQuick.Layouts 1.12
import "Base"

PrefsConditionalEntry {
    active: Config.audio.mic.attenuation === "Individual"
    sourceComponent: ColumnLayout {
        spacing: PrefsComponentSizes.ColumnSpacings.Default

        Repeater {
            model: 2

            PrefsSliderEntry {
                text: root.scT(`Mic ${index + 1} Attenuation`)
                prop: Planck.getProperty(`/Client/Preferences/Mic${index + 1}Attenuation`)
            }
        }
    }
}
