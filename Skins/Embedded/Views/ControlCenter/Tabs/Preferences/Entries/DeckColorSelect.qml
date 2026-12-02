import QtQuick 2.0
import StateMap 1.0

Loader {
    readonly property string colorSelectEntry: (Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0) ? "PlayerColorSelect" : "ConsoleColorSelect"
    source: Qt.resolvedUrl(`private/${colorSelectEntry}.qml`)
}
