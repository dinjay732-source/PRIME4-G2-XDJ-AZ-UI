import QtQuick 2.12
import "Base"

EqSection {
    active: Config.audio.hasInputEqualizer &&
        (Config.audio.mic.hasMic2 || Config.audio.mic.hasAuxMic2) &&
        !Config.device.hasHardwareMicEqControl
    label: (Math.scI18n ? Math.scI18n.t("Mic 2 EQ") : "Mic 2 EQ")
    path: "Mic2"
}
