import QtQuick
import QtQuick.Layouts

import EngineOS.UI.Controls
import EngineOS.UI.Style
import Planck

Item {
    id: availableSourceDelegate
    objectName: "AvailableSourceDelegate"

    readonly property var modelIndex: Planck.librarianController.browserSourceControllerPtr().availableSourceModel().index(model.index, 0)
    readonly property bool isSelected: (availableSource.scFocusRow >= 0 ? availableSource.scFocusRow === model.index : availableSource.currentIndex === model.index) || cellContent.pressed

    property alias cellContentWidth: cellContent.width
    property alias cellCcontentHeight: cellContent.height

    Rectangle {
        anchors.centerIn: parent
        width: cellContent.width
        height: cellContent.height
        color: availableSourceDelegate.isSelected ? Style.focus02Color : Style.surface03Color
        radius: 24
    }

    MouseArea {
        id: cellContent
        anchors.centerIn: parent
        width: 160
        height: 160

        enabled: model.isEnabled

        ColumnLayout {
            anchors {
                fill: parent
                margins: 8
            }
            spacing: 0

            ColoredImage {
                objectName: "AvailableSourceDelegateColoredImage"
                Layout.topMargin: cellContent.height / 4
                Layout.alignment: Qt.AlignCenter
                Layout.minimumWidth: 48
                Layout.maximumWidth: 48
                Layout.maximumHeight: 48
                Layout.minimumHeight: 48
                source: model.iconUrl
                color: model.isEnabled ? Style.icon02Color : Style.disabled01Color
                useOriginal: !model.colorizeIcon
            }

            Text {
                objectName: "AvailableSourceDelegateText"
                Layout.fillWidth: true
                Layout.fillHeight: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: model.name
                color: model.isEnabled ? Style.font02Color : Style.disabled01Color
                font: Style.fontH1
                elide: Text.ElideRight
                wrapMode: Text.WordWrap
                maximumLineCount: 2
            }
        }

        onClicked: Planck.librarianController.browserSourceControllerPtr().select(availableSourceDelegate.modelIndex)
    }
}
