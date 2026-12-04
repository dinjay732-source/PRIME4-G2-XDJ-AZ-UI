import QtQuick 2.12
import QtQuick.Layouts 1.12
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0
import Planck 1.0
import "../"

FocusScope {
    id: entry
    objectName: "Preferences_Entry"

    readonly property bool narrow: PlanckGUI.views.controlCenter.narrow

    property alias icon: iconItem
    property alias text: textItem.text
    property alias textColor: textItem.color
    property alias spacing: layout.spacing
    property real iconMaxVerticalFill: 0.75 // Max icon height as fraction of element's total height
    readonly property real scLabelWidth: textItem.implicitWidth + (iconItem.source != "" ? 64 : 0)
    property real scRightReserve: 0

    Layout.fillWidth: true
    Layout.preferredWidth: PrefsComponentSizes.Widths.Default
    Layout.preferredHeight: PrefsComponentSizes.Heights.Default

    MouseArea {
        anchors.fill: parent
    } // Allows to drag the control center

    Rectangle {
        anchors.fill: parent
        color: Style.surface02Color
    }

    Row {
        id: layout
        anchors {
            verticalCenter: parent.verticalCenter
            left: parent.left
            right: parent.right
            margins: 24
        }
        spacing: 10

        Item {
            // Only to wrap the icon so we can set a fixed width and also be able to tweak the icon height
            width: 54
            height: iconItem.height
            visible: iconItem.source != "" // != intended as source is an url

            ColoredImage {
                id: iconItem
                anchors.centerIn: parent
                width: (height * implicitWidth) / implicitHeight
                height: Math.min(implicitHeight, entry.height * iconMaxVerticalFill)
                color: Style.icon02Color
            }
        }

        Text {
            id: textItem
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(80, parent.width - x - entry.scRightReserve)
            elide: Text.ElideRight
            font: Style.fontH2
            opacity: enabled ? 1.0 : 0.3
            color: Style.font01Color
            verticalAlignment: Text.AlignVCenter
        }
    }
}
