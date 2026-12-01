import QtQuick 2.0
import QtQml 2.15

import EngineOS.UI.Style 1.0
import Planck 1.0

Item {
    id: phaseMeter
    objectName: "PhaseMeter"
    property int deckIndex
    property int numberOfMarkers: 4

    readonly property PhaseMeterViewControllerInterface controller: PlanckGUI.views.getPhaseMeter(deckIndex - 1)

    property double phase: 0
    Binding {
        target: phaseMeter
        when: visible
        property: "phase"
        value: typeof root !== "undefined" && root && root.scShadowHeadOf && typeof root.scShadowHeadOf(deckIndex).phase === "number" ? root.scShadowHeadOf(deckIndex).phase : controller.phaseOffset
        restoreMode: Binding.RestoreNone
    }

    readonly property bool isAligned: (typeof root !== "undefined" && root && root.scShadowHeadOf && typeof root.scShadowHeadOf(deckIndex).aligned === "boolean" ? root.scShadowHeadOf(deckIndex).aligned : (controller.isAligned))
    readonly property bool isActive: (typeof root !== "undefined" && root && root.scShadowHeadOf && typeof root.scShadowHeadOf(deckIndex).phaseActive === "boolean" ? root.scShadowHeadOf(deckIndex).phaseActive : (controller.active))

    readonly property double negativePhase: phase > 0 ? Math.abs(phase) : 0
    readonly property double positivePhase: phase < 0 ? Math.abs(phase) : 0

    Rectangle {
        id: phaseLineBackground

        width: parent.width
        height: parent.height * 0.62
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter

        color: "#090C10"
    }

    Rectangle {
        id: phaseLineLeft

        width: phaseMeter.negativePhase * phaseMeter.width
        height: phaseLineBackground.height

        anchors.right: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        color: "#FF5500"
    }

    Rectangle {
        id: phaseLineRight

        width: phaseMeter.positivePhase * phaseMeter.width
        height: phaseLineBackground.height

        anchors.left: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        color: "#FF5500"
    }

    Rectangle {
        id: phaseIndicator
        objectName: "PhaseMeter_PhaseIndicator"
        width: 1
        height: phaseLineBackground.height
        anchors.verticalCenter: parent.verticalCenter
        x: -phaseMeter.phase * phaseMeter.width + parent.width / 2
        color: phaseLineBackground.color
    }

    Repeater {
        model: phaseMeter.numberOfMarkers + 1

        Rectangle {
            x: index * (phaseLineBackground.width / phaseMeter.numberOfMarkers) - width / 2
            width: 2
            height: phaseLineBackground.height
            anchors.verticalCenter: parent.verticalCenter

            color: "#FF5500"
        }
    }

    Rectangle {
        id: centreLine

        width: 3
        height: parent.height - 8
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#FF5500"
    }

    states: [
        State {
            name: "Active And Aligned"
            when: isActive && isAligned
            PropertyChanges {
                target: phaseLineBackground
                color: "#00B8FF"
            }
            PropertyChanges {
                target: phaseIndicator
                color: "#00B8FF"
            }
            PropertyChanges {
                target: centreLine
                color: "#FFFFFF"
            }
            PropertyChanges {
                target: phaseIndicator
                width: 0
            }
        },
        State {
            name: "Inactive"
            when: !isActive
            PropertyChanges {
                target: phaseLineLeft
                width: 0
            }
            PropertyChanges {
                target: phaseLineRight
                width: 0
            }
            PropertyChanges {
                target: phaseIndicator
                width: 0
            }
        }
    ]
}
