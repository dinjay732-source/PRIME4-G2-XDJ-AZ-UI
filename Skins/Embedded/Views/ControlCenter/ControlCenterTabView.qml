import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0
import Planck 1.0
import "Base"

FocusScope {
    id: tabView

    property alias tabs: tabBarRepeater.model
    property alias views: stackRepeater.model

    readonly property bool narrow: PlanckGUI.views.controlCenter.narrow
    readonly property int tabButtonFlow: narrow ? GridLayout.TopToBottom : GridLayout.LeftToRight
    readonly property bool hideTabButtonLabel: narrow && tabBarRepeater.count > 4

    function tabIndex(name) {
        for (let index = 0; index < tabs.count; ++index) {
            const tab = tabs.get(index)
            if (tab.display === name) {
                return index
            }
        }

        return -1
    }

    function selectTab(name) {
        const index = tabIndex(name)
        console.assert(index >= 0, `${name} does not exist as a tab.`)
        tabBar.currentIndex = index
    }

    TabBar {
        id: tabBar
        objectName: "ControlCenter_TabBar"

        readonly property real openProgressInverted: 1.0 - PlanckGUI.views.controlCenter.dragPosition
        readonly property real endPosition: ((typeof root !== "undefined" && root && root.transformed ? root.transformed.height : planckQuickView.defaultScreenSize.height) - height) * openProgressInverted
        readonly property real fade: height * Math.pow(openProgressInverted, 2)

        z: 2
        y: endPosition - fade
        width: parent.width
        height: tabView.tabButtonFlow === GridLayout.LeftToRight ? 80 : 120
        spacing: tabView.tabButtonFlow === GridLayout.LeftToRight ? 0 : 8
        background: Rectangle {
            color: Style.surface02Color
        }
        leftPadding: (width - implicitContentWidth) / 2

        Repeater {
            id: tabBarRepeater
            model: tabView.tabs

            ControlCenterBaseTab {
                anchors.verticalCenter: parent.verticalCenter
                text: tabView.hideTabButtonLabel ? "" : root.scT(modelData)
                flow: tabView.tabButtonFlow
                spacing: flow === GridLayout.LeftToRight ? 8 : -2
                icon.source: Qt.resolvedUrl(`Base/img/${modelData.toLowerCase()}.png`)
            }
        }
    }

    ControlCenterCloseButton {
        anchors.right: parent.right
        z: tabBar.z
        y: tabBar.y

        width: 80
        height: 80
    }

    Rectangle {
        id: dropShadow
        anchors {
            left: tabBar.left
            right: tabBar.right
            top: tabBar.bottom
        }
        z: tabBar.z
        height: 4
        opacity: 0.25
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

    StackLayout {
        id: stackLayout
        anchors {
            left: parent.left
            right: parent.right
        }
        y: tabBar.height
        height: parent.height - y
        currentIndex: tabBar.currentIndex

        Repeater {
            id: stackRepeater
        }
    }
}
