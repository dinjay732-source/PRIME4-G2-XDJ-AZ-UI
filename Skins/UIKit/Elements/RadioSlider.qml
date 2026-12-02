import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Templates 2.12 as T
import UIKit.Style 1.0

T.Slider {
    id: control
    objectName: "RadioSlider"

    property var values: []
    property string currentValue
    signal valueSelected(string selectedValue)
    property real valueWidth: 102
    property color activeColor: Style.surface04Color
    property color activeTextColor: Style.font02Color

    implicitWidth: values.length * valueWidth
    implicitHeight: 56
    stepSize: 1 / (values.length - 1)
    snapMode: T.Slider.SnapAlways
    value: values.indexOf(currentValue) / (values.length - 1)
    onMoved: valueSelected(values[Math.round(value * (values.length - 1))])

    Rectangle {
        z: 1
        anchors.fill: parent
        radius: height / 2
        color: Style.surface03Color
    }
    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width + 1)
        Behavior on x {
            NumberAnimation {
                duration: 120
            }
        }
        y: control.topPadding + control.availableHeight / 2 - height / 2
        z: 2
        implicitWidth: parent.width / values.length
        implicitHeight: parent.height
        radius: height / 2
        color: control.activeColor
    }
    background: Item {
        z: 3

        RowLayout {
            anchors.fill: parent

            Repeater {
                model: control.values

                Text {
                    objectName: "Label"
                    Layout.preferredWidth: control.valueWidth
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: Math.scI18n ? Math.scI18n.t(modelData) : modelData
                    font: Style.fontH1
                    color: control.currentValue === modelData ? control.activeTextColor : Style.font01Color
                    Behavior on color {
                        ColorAnimation {
                            duration: Style.animationDuration
                        }
                    }
                }
            }
        }
    }
}
