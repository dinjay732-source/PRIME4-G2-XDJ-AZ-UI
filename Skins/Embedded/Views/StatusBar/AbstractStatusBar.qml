import QtQuick 2.12
import QtQuick.Controls 2.12
import airQuick 1.0
import Planck 1.0
import EngineOS.UI.Style 1.0
import QtQml 2.15

import Common

FocusScope {
    id: statusBar
    height: 80

    property alias leftComponent: leftLoader.sourceComponent
    property alias centerComponent: centerLoader.sourceComponent
    property alias rightComponent: rightLoader.sourceComponent

    property bool showGrabHandle: false
    property bool borderVisible: true

    Rectangle {
        id: background
        width: parent.width
        height: statusBar.height
        color: Style.surface01Color
        y: PlanckGUI.views.controlCenter.dragPosition * (typeof root !== "undefined" && root && root.transformed ? root.transformed.height : planckQuickView.defaultScreenSize.height)
        opacity: 1 - PlanckGUI.views.controlCenter.dragPosition
        layer.enabled: true
        layer.smooth: true

        Loader {
            id: leftLoader
            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
            }
            z: 1
            height: parent.height
            enabled: !PlanckGUI.views.controlCenter.isOpen
        }

        Loader {
            id: centerLoader
            anchors.centerIn: parent
        }

        Loader {
            id: rightLoader
            anchors {
                verticalCenter: parent.verticalCenter
                right: parent.right
            }
            height: parent.height
            enabled: !PlanckGUI.views.controlCenter.isOpen
        }

        Rectangle {
            id: grabHandle
            color: Style.icon01Color
            opacity: 0.5
            visible: showGrabHandle
            anchors.top: parent.top
            anchors.topMargin: 12
            anchors.horizontalCenter: parent.horizontalCenter
            width: 80
            height: 4
            radius: 2
        }

        Rectangle {
            anchors.fill: parent
            opacity: PlanckGUI.views.controlCenter.dragPosition
            color: Style.surface01Color
        }
    }

    Rectangle {
        width: parent.width
        height: 2
        color: Style.base01Color
        anchors.bottom: parent.bottom
        visible: statusBar.borderVisible && PlanckGUI.views.controlCenter.dragPosition === 0.0
    }
}
