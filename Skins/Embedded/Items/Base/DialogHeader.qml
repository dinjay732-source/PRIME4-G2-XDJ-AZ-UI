import QtQuick 2.5
import airQuick 1.0
import Planck 1.0
import EngineOS.UI.Style 1.0
import EngineOS.UI.Controls 1.0

Column {
    id: dialogHeader
    property alias headline: headlineText.text
    property alias decoratorComponent: decoratorLoader.sourceComponent
    property alias decoratorVisible: decoratorLoader.visible
    property alias decoratorHeight: decoratorLoader.height
    property color decoratorColor: Style.active01Color
    property string decorator: {
        if ((Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0)) {
            "PLAYER %1".arg(Planck.getProperty("/Client/Preferences/Player").translator.string)
        } else {
            ;("")
        }
    }
    property alias iconSource: icon.source
    property string info: infoText.text
    property bool infoVisible: infoText.visible
    property alias portraitViewInfo: portraitViewInfoText.text
    readonly property bool isPortraitView: PlanckGUI.views.isPortrait
    readonly property bool isLandscapeView: !isPortraitView

    Loader {
        id: decoratorLoader
        active: dialogHeader.decorator
        width: 155
        height: 50
        sourceComponent: Column {
            Text {
                id: headerText
                text: dialogHeader.decorator
                color: dialogHeader.decoratorColor
                font: playerFont.font

                property AIRFont playerFont: AIRFont {
                    pointSizeF: 25
                    family: root.robotoRegularFontLoader.name
                    capitalization: Font.Capitalize
                }

                readonly property real underlineWidth: headerTextMetrics.advanceWidth + 2

                TextMetrics {
                    id: headerTextMetrics
                    font: headerText.playerFont.font
                    readonly property int colonPos: headerText.text.indexOf(":")
                    text: colonPos < 0 ? headerText.text : headerText.text.substring(0, colonPos + 1)
                }
            }

            Rectangle {
                id: decoratorUnderline
                width: headerText.underlineWidth
                height: 4
                color: dialogHeader.decoratorColor
            }

            Item {
                width: 1
                height: 6
            }
        }
    }

    Item {
        id: textItemContainer
        width: parent.width
        height: isPortraitView ? headlineText.height + portraitViewInfoText.height : headlineText.height

        Row {
            id: headlinetextRowContainer
            spacing: 11

            ColoredImage {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                color: Style.icon02Color
            }

            Text {
                id: headlineText
                color: Style.font02Color
                font: labelFont.font
                elide: Text.ElideMiddle

                property AIRFont labelFont: AIRFont {
                    pointSizeF: 57
                    family: root.robotoRegularFontLoader.name
                }
            }
        }

        property AIRFont infoFont: AIRFont {
            pointSizeF: 25
            family: root.robotoRegularFontLoader.name
        }

        Text {
            id: infoText
            visible: isLandscapeView && infoVisible
            anchors.centerIn: parent
            color: Style.font02Color
            font: parent.infoFont.font
            text: info
        }

        Row {
            anchors.top: headlinetextRowContainer.bottom
            visible: isPortraitView && infoVisible
            Text {
                id: portraitViewInfoText
                anchors.verticalCenter: parent.verticalCenter
                color: Style.font02Color
                font: textItemContainer.infoFont.font
                text: info
            }
        }
    }
}
