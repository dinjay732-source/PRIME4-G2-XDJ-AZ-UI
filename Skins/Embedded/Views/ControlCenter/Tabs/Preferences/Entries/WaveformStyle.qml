import QtQuick 2.12
import StateMap 1.0
import Planck 1.0
import "Base"
ListEntry {
	text: (Math.scI18n ? Math.scI18n.t("Waveform Style") : "Waveform Style")
	readonly property var ids: ["denon", "rgb", "3band", "blue"]
	values: ["Denon", "RGB", "3-Band", "Blue"]
	currentValue: values[Math.max(0, ids.indexOf(root.scWave))]
	onSelected: function(index) { const w = ids[index]; if (w === "blue") { Math.azBlueWaveLocked = true; root.scWave = "blue" } else { Math.azBlueWaveLocked = false; root.scSetWave(w) } }
}
