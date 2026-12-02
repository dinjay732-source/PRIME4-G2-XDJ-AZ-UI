import QtQuick 2.0
import QtQuick.Controls as T
import QtQml 2.7
import airQuick 1.0
import Planck 1.0
import StateMap 1.0
import QtQml 2.15
import EngineOS.UI.Style 1.0
import "../../../../../../Items/Base"

T.Popup {
    id: colorWheelDialog
    parent: root
    anchors.centerIn: parent
    width: (typeof root !== "undefined" && root && root.transformed ? root.transformed.width : planckQuickView.defaultScreenSize.width)
    height: (typeof root !== "undefined" && root && root.transformed ? root.transformed.height : planckQuickView.defaultScreenSize.height)
    z: ZValues.Modal
    modal: true
    dim: true

    signal closeWithReason(var reason)
    onCloseWithReason: close()

    property bool singleLayer: false
    property int playerIndex: 0

    property bool layerASelected: root.activeDeckLayer === "A"
    property alias selectedColor: wheel.selectedColor

    signal colorSelected(color color)

    Connections {
        target: root
        function onCurrentOverlayChanged() {
            colorWheelDialog.closeWithReason(-1)
        }
    }

    background: Rectangle {
        color: Style.opaqueBase01Color

        AIRMouseEventBlocker {} // QTBUG-134545
    }

    contentItem: Item {
        z: 5
        anchors {
            right: parent.right
            top: parent.top
        }

        width: 218
        height: 130

        Rectangle {
            anchors.centerIn: parent
            width: 45
            height: 4
            rotation: 45
            antialiasing: true
            radius: 2
            color: Style.icon01Color
        }

        Rectangle {
            anchors.centerIn: parent
            width: 45
            height: 4
            rotation: -45
            antialiasing: true
            radius: 2
            color: Style.icon01Color
        }

        ColorWheel {
            id: wheel
            anchors.fill: parent
            property color selectedColor
            property var colors: [
                Style.deckPurpleColor,
                Style.deckRedColor,
                Style.deckOrangeColor,
                Style.deckYellowColor,
                Style.deckLightGreenColor,
                Style.deckGreenColor,
                Style.deckLightBlueColor,
                Style.deckBlueColor,
            ]

            onSelectedColorWidthIndex: index => {
                colorSelected(colors[index])
            }

            onSelectionDone: index => {
                if (singleLayer) {
                    colorWheelDialog.closeWithReason(colors[index])
                } else {
                    colorSelected(colors[index])
                }
            }

            onNothingSelected: {
                colorWheelDialog.closeWithReason(-1)
            }

            alwaysShowSelection: true
            index: indexOfColor(selectedColor, colors)

            Loader {
                id: selectionLoader
                anchors.centerIn: parent
                source: singleLayer
                    ? Qt.resolvedUrl("PrefsColorWheelText.qml")
                    : Qt.resolvedUrl("ColorWheelLayerSelector.qml")
            }

            Binding {
                when: !singleLayer
                target: selectionLoader.item
                property: "layerASelected"
                value: colorWheelDialog.layerASelected
                restoreMode: Binding.RestoreBinding
            }

            Connections {
                enabled: !singleLayer
                target: selectionLoader.item
                function onLayerSelectionChanged(layerAIsSelected) {
                    colorWheelDialog.layerASelected = layerAIsSelected
                }
            }

            Connections {
                target: colorWheelDialog
                function onLayerASelectedChanged() {
                    colorWheelDialog.layerASelected = colorWheelDialog.layerASelected
                }
            }
        }
    }

    function indexOfColor(color, colorList) {
        var index = -1
        for (var i = 0; i < colorList.length; ++i) {
            if (colorList[i] == color) {
                index = i
                break
            }
        }
        return index
    }
}
