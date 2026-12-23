import QtQuick 2.12
import StateMap 1.0
import Planck 1.0
import "Base"
ListEntry {
	text: "Waveform Style"
			scEngineXStepper: true
	readonly property var ids: ["denon", "rgb", "3band", "blue"]
	values: ["Denon", "RGB", "3-Band", "Pioneer Blue"]
	currentValue: values[Math.max(0, ids.indexOf(root.scWave))]
	onSelected: function(index) { root.scSetWave(ids[index]) }
}
