import QtQuick
import QtQuick.Controls
import Planck 1.0
import UIKit.Style 1.0

import Common
import "Tabs"

Drawer {
    id: drawer
    objectName: "ControlCenter"
    z: ZValues.ControlCenter
    width: (typeof root !== "undefined" && root && root.transformed ? root.transformed.width : planckQuickView.defaultScreenSize.width)
    height: (typeof root !== "undefined" && root && root.transformed ? root.transformed.height : planckQuickView.defaultScreenSize.height) +
        (planckQuickView.screenRotation === 90 ? 1 : 0) // + 1 so that swiping from the display frame works reliably
    dragMargin: PlanckGUI.views.controlCenter.effectiveDragMargin
    interactive: !root.messageBoxOpen && !keepFlickableInteractive && !PlanckGUI.views.outOfBoxUpdateScreenShowing
    edge: Qt.TopEdge

    readonly property Flickable current: PlanckGUI.views.controlCenter.currentFlickable
    readonly property bool keepFlickableInteractive: current &&
        current.interactive &&
        observer.containsMouse &&
        !current.atYEnd

    ContainsMouseObserver {
        id: observer
        item: drawer.current
    }

    Binding {
        target: PlanckGUI.views.controlCenter
        property: "dragPosition"
        value: drawer.position
    }

    // This connection would ideally be inside PlanckGUI.views.controlCenter
    // but as CurrentOverlay is QML only it cannot go there.
    Connections {
        target: root
        enabled: PlanckGUI.views.controlCenter.isOpen && !PlanckGUI.views.outOfBoxUpdateScreenShowing
        function onCurrentOverlayChanged() {
            PlanckGUI.views.controlCenter.close()
        }
    }

    Connections {
        target: PlanckGUI.views.controlCenter
        enabled: !PlanckGUI.views.outOfBoxUpdateScreenShowing
        function onIsOpenChanged(shouldOpen) {
            if (shouldOpen) {
                forceActiveFocus()
                drawer.open()
            } else {
                drawer.close()
            }
        }
    }

    enter: Transition {
        NumberAnimation {
            property: "position"
            duration: 200
            easing.type: Easing.OutQuad
        }
    }

    exit: Transition {
        NumberAnimation {
            property: "position"
            duration: 200
            easing.type: Easing.OutQuad
        }
    }

    // When the drawer is opened via drag then the controlCenter value
    // must be updated as else the opened state gets out of sync.
    onOpenedChanged: {
        if (PlanckGUI.views.outOfBoxUpdateScreenShowing) {
            return
        }
        if (opened !== PlanckGUI.views.controlCenter.isOpen) {
            if (opened) {
                PlanckGUI.views.controlCenter.open()
            } else {
                PlanckGUI.views.controlCenter.close()
            }
        }
    }

    Connections {
        target: root
        function onIsQuittingChanged() {
            if (root.isQuitting) {
                drawer.visible = false
            }
        }
    }
    background: null
    contentItem: Item {
        Rectangle {
            id: controlCenterBackground
            anchors.left: parent.left
            anchors.right: parent.right
            height: (typeof root !== "undefined" && root && root.transformed ? root.transformed.height : planckQuickView.defaultScreenSize.height)
            color: Style.surface01Color

            ControlCenterTabView {
                id: controlCenter
                objectName: "ControlCenterTabView"
                anchors {
                    fill: parent
                    bottomMargin: PlanckGUI.views.controlCenter
                        .dragMargin // should match actual dragMargin i.e. StatusBar height
                }

                Connections {
                    target: PlanckGUI.views.controlCenter
                    function onSelectTab(name) {
                        controlCenter.selectTab(name)
                    }
                }

                property bool showAdvancedTab: false

                onShowAdvancedTabChanged: {
                    const index = tabIndex(ControlCenterTabNameAdvanced)
                    const exists = index >= 0
                    const add = showAdvancedTab && !exists

                    if (add) {
                        tabs.insert(tabs.count, { display: ControlCenterTabNameAdvanced })

                        const component = Qt.createComponent("Tabs/AdvancedTab.qml")
                        if (component.status === Component.Error) {
                            root.createComponentErrorString = component.errorString()
                            print("\n", "ControlCenter error while creating Component:", component.errorString(), "\n")
                            return
                        }

                        views.insert(views.count, component.createObject(views.contentItem))
                    }
                }

                tabs: ListModel {
                    Component.onCompleted: {
                        append({ display: ControlCenterTabNameControlCenter })
                        append({ display: ControlCenterTabNameLayout })
                        append({ display: ControlCenterTabNameUserProfile })
                        append({ display: ControlCenterTabNameSettings })
                    }
                }
                views: ObjectModel {
                    ControlCenterTab {}
                    LayoutManagerTab {}
                    UserProfileTab {}
                    SettingsTab {}
                }

                readonly property int secretTapsNeeded: 5
                property int secretTaps: secretTapsNeeded

                signal tapSecret()
                onTapSecret: {
                    if (secretTaps > 0) {
                        secretTaps -= 1
                        if (secretTaps === 0) {
                            showAdvancedTab = true
                        }
                    }
                }
            }
        }

        Rectangle {
            anchors {
                top: controlCenterBackground.bottom
                left: controlCenterBackground.left
                right: controlCenterBackground.right
            }
            height: 5
            visible: drawer.position > 0
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Style.surface01Color
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 2
            color: Style.base01Color
            anchors.bottom: parent.bottom
            visible: !drawer.opened
        }
    }

    // Only to reset the GUI state when re-loading the GUI
    Component.onCompleted: {
        PlanckGUI.views.controlCenter.close()
        PlanckGUI.views.controlCenter.dragMargin = 80 // statusBar height
    }
}
