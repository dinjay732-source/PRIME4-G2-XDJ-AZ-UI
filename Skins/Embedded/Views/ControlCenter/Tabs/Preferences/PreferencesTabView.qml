import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import EngineOS.UI.Style 1.0
import "Base"

FocusScope {
    id: tabView
    Layout.fillWidth: true
    Layout.fillHeight: true

    property alias tabs: tabBarRepeater.model
    property alias views: stackRepeater.model
    readonly property bool narrow: PlanckGUI.views.controlCenter.narrow
    property bool spreadHeader: narrow

    Connections {
        target: PlanckGUI.views.controlCenter
        function onSelectSubTab(name) {
            selectTab(name)
        }
    }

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
        if (index >= 0) {
            tabBar.currentIndex = index
        }
    }

    TabBar {
        id: tabBar
        objectName: "ControlCenter_SubTabBar"
        z: 2
        anchors {
            left: parent.left
            leftMargin: tabView.narrow ? 24 : 88
            right: parent.right
            rightMargin: tabView.narrow ? 24 : 88
        }

        currentIndex: 0
        height: 64
        background: Rectangle {
            color: Style.surface02Color

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 4
                color: Style.surface03Color
            }
        }

        ButtonGroup {
            // ensures a checked Tab can't be unchecked
            buttons: tabBar.contentItem.children
        }

        contentItem: RowLayout {
            spacing: 0

            Repeater {
                id: tabBarRepeater
                objectName: "ControlCenter_SubTabBarRepeater"

                PreferencesTab {
                    id: tab
                    Layout.fillWidth: tabView.spreadHeader
                    Layout.fillHeight: true
                    checked: tabBar.currentIndex === index
                    onClicked: tabBar.currentIndex = index
					text: root.scT(modelData)
                }
            }
            Item {
                Layout.fillWidth: true
                height: 1
                visible: !tabView.spreadHeader
            }
        }
    }

    StackLayout {
        anchors {
            left: parent.left
            leftMargin: tabView.narrow ? 24 : 88
            right: parent.right
            rightMargin: tabView.narrow ? 24 : 88
            top: tabBar.bottom
            topMargin: 4
            bottom: parent.bottom
            bottomMargin: 29
        }
        currentIndex: tabBar.currentIndex

        Repeater {
            id: stackRepeater
        }
    }
}
