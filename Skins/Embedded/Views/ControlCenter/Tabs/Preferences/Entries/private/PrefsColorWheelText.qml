import QtQuick 2.0
import EngineOS.UI.Style 1.0

Text {
    id: colorWheelText

    signal layerSelectionChanged(bool layerAIsSelected)

    anchors.centerIn: parent
    text: (Math.scI18n ? Math.scI18n.t("Select") : "Select")
    color: Style.font02Color
    font: Style.fontH1
}
