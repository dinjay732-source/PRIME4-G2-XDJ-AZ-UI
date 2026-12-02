import QtQuick 2.0
import StateMap 1.0
import Planck 1.0

State {
    name: "SourceScreenView"
    when: PlanckGUI.views.sourceScreenView.visible

    property alias target: propertyChange.target

    PropertyChanges {
        id: propertyChange
		index: "/Qml/ControlFocus/ScSourceIndex"
		action: "/Qml/ControlFocus/ScSourceSelect"
		back: "/GUI/CloseDialogs"
		forward: "/GUI/CloseDialogs"
    }
}
