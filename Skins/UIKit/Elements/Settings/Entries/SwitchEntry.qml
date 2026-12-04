import QtQuick 2.15
import UIKit.Elements 1.0 as Elements
import UIKit.Elements.Settings 1.0 as ElementsSettings

ElementsSettings.Entry {
    property alias accessory: control.accessory
    property alias accessoryVisible: control.accessoryVisible
    property alias checked: control.checked
    property alias checkedExternally: control.checkedExternally
    property alias backgroundColor: control.backgroundColor

    signal clicked

    Elements.Switch {
        id: control
        objectName: "Entry_Switch"
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        Component.onCompleted: if (checked !== checkedExternally) checked = checkedExternally
        onCheckedExternallyChanged: if (checked !== checkedExternally) checked = checkedExternally
        onToggled: {
            parent.clicked()
            if (checked !== checkedExternally) checked = checkedExternally
        }
    }
}
