import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import EngineOS.UI.Controls
import EngineOS.UI.Style

Popup {
    id: selectionPopup

    property string title
    property bool hasCloseButton: true
    property var model
    property string textRole
    property int index
    property int current: index
    property Component bottomContentItem

    readonly property color activeColor: Style.active01Color // only for AT purposes

    signal accepted(int result)
    signal rejected()

    Connections {
        target: root
        enabled: selectionPopup.visible
        function onCurrentOverlayChanged() {
            selectionPopup.rejected()
        }
    }

    Connections {
        target: root.foreground
        enabled: selectionPopup.visible
        function onChildrenChanged() {
            selectionPopup.rejected()
        }
    }

    Connections {
        target: Planck.getProperty("/GUI/CloseDialogs").translator
        enabled: visible
        function onStateChanged() {
            selectionPopup.rejected()
        }
    }

    Connections {
        target: Planck.getProperty("/Qml/CloseCurrentDialog").translator
        enabled: visible
        function onStateChanged() {
            selectionPopup.rejected()
        }
    }

    parent: root
    width: (typeof root !== "undefined" && root && root.transformed ? root.transformed.width : planckQuickView.defaultScreenSize.width)
    height: (typeof root !== "undefined" && root && root.transformed ? root.transformed.height : planckQuickView.defaultScreenSize.height)
    anchors.centerIn: parent
    topPadding: 0
    leftPadding: 0
    rightPadding: 0
    bottomPadding: 0
    closePolicy: Popup.NoAutoClose
    modal: true
    dim: false
    onVisibleChanged: if (visible) forceActiveFocus()
    enter: Transition {
        NumberAnimation {
            property: "opacity"
            to: 1.0
            duration: 150
        }
    }
    exit: Transition {
        NumberAnimation {
            property: "opacity"
            to: 0.0
            duration: 150
        }
    }
    background: Rectangle {
        color: Style.surface01Color
    }
    contentItem: Item {
        TapHandler {
            onTapped: selectionPopup.rejected()
            enabled: !!!selectionPopup.bottomContentItem
        }

        RowLayout {
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                leftMargin: 16
                rightMargin: 8
                topMargin: 9
            }

            Text {
                id: titleItem
                Layout.alignment: Qt.AlignVCenter
                text: selectionPopup.title
                font: Style.fontTitle
                color: Style.font02Color
            }

            Item {
                Layout.fillWidth: true
            }

            // Handling this manually as I could not get closePolicy to work properly
            // Note: Requires the inset of the Popup to be 0 as mouse events outside of
            // the background are not registered otherwise.
            FlatButton {
                objectName: "DJFx_Select_Close_Button"
                implicitWidth: 72
                implicitHeight: 72
                icon {
                    color: pressed ? Style.active01Color : Style.icon02Color
                    source: Qt.resolvedUrl("qrc:/Skins/UIKit/Icons/Close.png")
                }
                visible: selectionPopup.hasCloseButton
                background: null
                onClicked: selectionPopup.rejected()
            }
        }

        ColumnLayout {
            anchors {
                fill: parent
                bottomMargin: bottomSectionLoader.item ? bottomSectionLoader.item.height : 0
            }

            Item {
                Layout.fillHeight: true
            }

            GridView {
                id: layout
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                readonly property bool largeTiles: count <= 12
                readonly property int numColumns: largeTiles
                    ? Math.min(count, PlanckGUI.views.isPortrait ? 2 : 4)
                    : Math.min(count, PlanckGUI.views.isPortrait ? 4 : 6)
                readonly property int numRows: Math.ceil(count / numColumns)

                width: numColumns * cellWidth
                height: Math.min(numRows * cellHeight, selectionPopup.height - 96)
                clip: true
                focus: true

                flow: !PlanckGUI.views.isPortrait && numRows > 2 ? GridView.FlowLeftToRight : GridView.FlowTopToBottom

                cellWidth: largeTiles ? 208 : 197
                cellHeight: largeTiles ? 208 : (count > 30 ? 92 : (count > 24 ? 104 : 124))
                currentIndex: selectionPopup.index
                model: selectionPopup.model
                interactive: (numRows * cellHeight) > height
                delegate: Button {
                    // should actually be UIKit.Elements.TileButton but when used index is always 0 and modelData becomes undefined
                    id: button

                    readonly property bool isActiveEntry: selectionPopup.current === index

                    width: GridView.view.cellWidth
                    height: GridView.view.cellHeight
                    onPressed: forceActiveFocus()
                    onClicked: selectionPopup.accepted(index)
                    onPressAndHold: selectionPopup.accepted(index)
                    background: Rectangle {
                        objectName: "DJFx_Select_Carousel_Entry_Background"
                        anchors {
                            fill: parent
                            margins: layout.largeTiles ? 16 : 4
                        }
                        radius: 24
                        color: {
                            if (button.pressed || button.GridView.isCurrentItem) {
                                selectionPopup.activeColor
                            } else if (button.isActiveEntry) {
                                Style.surface04Color
                            } else {
                                Style.surface02Color
                            }
                        }
                        Behavior on color {
                            enabled: selectionPopup.visible
                            ColorAnimation {
                                duration: Style.colorAnimationDuration
                            }
                        }
                    }
                    contentItem: Text {
                        objectName: "DJFx_Select_Carousel_Entry_Label"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: button.GridView.isCurrentItem ? Style.surface01Color : Style.font01Color
                        Behavior on color {
                            enabled: selectionPopup.visible
                            ColorAnimation {
                                duration: Style.colorAnimationDuration
                            }
                        }
                        text: selectionPopup.textRole
                            ? Array.isArray(selectionPopup.model)
                                ? modelData[selectionPopup.textRole]
                                : model[selectionPopup.textRole]
                            : modelData
                        font: Style.fontH1
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }

        Loader {
            id: bottomSectionLoader
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            width: parent.width
            sourceComponent: selectionPopup.bottomContentItem
        }
    }
}
