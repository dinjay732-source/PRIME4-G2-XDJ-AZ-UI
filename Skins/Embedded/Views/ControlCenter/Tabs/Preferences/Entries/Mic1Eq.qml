import QtQuick 2.12
import "Base"

EqSection {
    active: Config.audio.hasInputEqualizer && Config.audio.mic.hasMic1 && !Config.device.hasHardwareMicEqControl
    label: Config.audio.mic.hasMic2 || Config.audio.mic.hasAuxMic2 ? (Math.scI18n ? Math.scI18n.t("Mic 1 EQ") : "Mic 1 EQ") : (Math.scI18n ? Math.scI18n.t("EQ") : "EQ")
    path: "Mic1"
}
