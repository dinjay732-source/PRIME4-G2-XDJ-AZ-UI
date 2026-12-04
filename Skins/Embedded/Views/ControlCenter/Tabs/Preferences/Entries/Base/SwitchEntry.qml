import QtQuick 2.12
import EngineOS.UI.Controls 1.0

PrefsEntry {
    property alias accessory: control.accessory
    property alias accessoryVisible: control.accessoryVisible
    property alias checked: control.checked
    property alias checkedExternally: control.checkedExternally
    signal clicked

    Switch {
        id: control
        objectName: "Entry_Switch"
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
            rightMargin: 36
        }
        Component.onCompleted: if (checked !== checkedExternally) checked = checkedExternally
        onCheckedExternallyChanged: if (checked !== checkedExternally) checked = checkedExternally
        onToggled: {
            parent.clicked()
            if (checked !== checkedExternally) checked = checkedExternally
        }
        opacity: enabled ? 1 : 0.3
    }
}
