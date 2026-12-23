import QtQuick 2.0
import Planck 1.0
import airQuick 1.0
import EngineOS.UI.Style 1.0
import UIKit.Icons 1.0 as Icons
import UIKit.Elements 1.0
import "../../../../Items"

AIRTouchListDelegate {
    id: delegate
    onClicked: mouse => {
        forceActiveFocus()
        if (delegate.hasChildren) {
            push()
        } else {
            var pBeh = Planck.getProperty("/Client/Preferences/Profile/Application/CollectionBrowseBehavior")
            var isOpen = pBeh && pBeh.translator ? (pBeh.translator.index === 1 || String(pBeh.translator.string).toLowerCase() === "open") : false
            if (isOpen) {
                var p = delegate.parent
                while (p && p.objectName !== "Browser") p = p.parent
                if (p && p.azOpenFullScreenPlaylist) {
                    Qt.callLater(p.azOpenFullScreenPlaylist)
                }
            }
        }
    }

    readonly property bool isCurrent: isCurrentRow

    readonly property int rowIndex: delegate.index

    property bool hasChildren: false
    readonly property bool isFetching: childModel && childModel.isFetching
    property bool isSmartlist: false
    property bool isStemslist: false
    property bool isTidalOfflinePlaylist: false
    property int bankTag: 0
    property string iconImage: ""
    property bool iconAdjustsForDayMode: false

    property var childModel
    property real spinnerRotation: 0

    property bool isInFocus: false
    property bool isDragged: false
    property int specialFlags: 0
    property string subText: ""
    property alias titleFont: titleScrollableText.font
    property alias title: titleScrollableText.text
    property alias background: backgroundRect

    property bool animateBackground: true

    property bool isCurrentTrackCollection: false

    signal push()

    onSubTextChanged: {
        subTextScrollableText.text = subText
    }

    acceptedDropType: {
        var result = AIRTouchEnums.None
        if (!isDragged && passingDragInfo.matchingKeys) {
            passingDragInfo.matchingKeys.forEach(function (key) {
                if (key === TouchDragReorderLists) {
                    result |= AIRTouchEnums.Above | AIRTouchEnums.Below
                } else if (key === TouchDragTracksToList ||
                    key === TouchDragListToList ||
                    key === TouchDragListToStemsList ||
                    key === TouchDragTracksToStemsList) {
                    result |= AIRTouchEnums.Inside
                }
            })
        }
        return result
    }

    color: Style.surface01Color

    opacity: isDragged ? 0.3 : 1
    Behavior on opacity {
        NumberAnimation {
            duration: 300
        }
    }
    Item {
        visible: delegate.specialFlags && delegate.specialFlags & SpecialCategoryFlags.Fetching
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins: 10
        Text {
            anchors {
                horizontalCenter: parent.horizontalCenter
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: -20
            }
            wrapMode: Text.NoWrap
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: (Math.scI18n ? Math.scI18n.t("Fetching more content..") : "Fetching more content..")
            font: fetchingFont.font
            color: Style.font02Color

            AIRFont {
                id: fetchingFont
                family: root.robotoLightFontLoader.name
                pointSizeF: 15
            }
        }
        Spinner {
            anchors {
                horizontalCenter: parent.horizontalCenter
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: 20
            }
            width: 40
            height: 40
            running: true
            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }
            }
        }
    }
    Item {
        visible: !delegate.specialFlags || delegate.specialFlags & (SpecialCategoryFlags.Fetching === 0)
        anchors {
            fill: parent
        }
        Rectangle {
            id: backgroundRect
            anchors {
                topMargin: 0
                fill: parent
            }
            border.color: delegate.isInFocus ? "#38BDF8" : "#007ACC"
            Behavior on border.color {
                enabled: delegate.animateBackground
                ColorAnimation {
                    duration: Style.animationDuration
                }
            }
            border.width: delegate.isCurrentRow ? 1.5 : 0
            color: {
                if (delegate.isCurrentRow && delegate.isInFocus) {
                    "#007ACC"
                } else if (isCurrentTrackCollection || delegate.isCurrentRow) {
                    "#0C2E4E"
                } else {
                    delegate.index % 2 === 0 ? "#000000" : "#14171D"
                }
            }
            Behavior on color {
                enabled: delegate.animateBackground
                ColorAnimation {
                    duration: Style.animationDuration
                }
            }

            // Sottile linea divisoria orizzontale e bordo verticale destro tra albero cartelle e lista tracce
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: "#222630"
                visible: !delegate.isCurrentRow
            }
            Rectangle {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                width: 1
                color: "#2A2F3A"
            }
        }

        // Barra laterale sinistra ciano Rekordbox sulla voce attiva
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 3
            color: "#38BDF8"
            visible: delegate.isCurrentRow || isCurrentTrackCollection
        }

        // Riquadro badge Rekordbox bianco (#FFFFFF) per Playlist e Cartelle
        Rectangle {
            id: rkDefaultBadge
            visible: delegate.bankTag <= 0 && !delegate.iconImage && !(delegate.specialFlags && (delegate.specialFlags & SpecialCategoryFlags.Fetching))
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 20
            radius: 3
            color: (delegate.isCurrentRow || isCurrentTrackCollection) ? "#2AFFFFFF" : "#16FFFFFF"
            border.width: 1
            border.color: "#FFFFFF"

            // Icona vettoriale Playlist (3 linee orizzontali bianche)
            Column {
                visible: !delegate.hasChildren
                anchors.centerIn: parent
                spacing: 2.5
                Repeater {
                    model: 3
                    Rectangle {
                        width: 12
                        height: 1.8
                        radius: 0.5
                        color: "#FFFFFF"
                    }
                }
            }

            // Icona vettoriale Cartella (linguetta + corpo bianco)
            Item {
                visible: delegate.hasChildren
                anchors.centerIn: parent
                width: 14
                height: 11
                Rectangle {
                    x: 0; y: 0; width: 6; height: 2.5; radius: 0.5
                    color: "#FFFFFF"
                }
                Rectangle {
                    x: 0; y: 2; width: 14; height: 9; radius: 1
                    color: "#FFFFFF"
                }
            }
        }

        BankTag {
            id: breadcrumbTag
            index: delegate.bankTag

            anchors {
                leftMargin: 17
                verticalCenter: parent.verticalCenter
                left: parent.left
            }
            inFocus: isCurrent
            width: 32
            visible: delegate.bankTag > 0
        }

        Icons.ColoredImage {
            id: breadcrumbIconImage
            anchors {
                leftMargin: 17
                verticalCenter: parent.verticalCenter
                left: parent.left
            }
            width: 22
            height: 22
            source: delegate.iconImage
            visible: delegate.iconImage
            color: delegate.isCurrentRow ? "#FFFFFF" : (delegate.hasChildren ? "#F59E0B" : "#38BDF8")
            useOriginal: !delegate.iconAdjustsForDayMode
        }

        Column {
            id: textColumn
            property alias textContentWidth: titleScrollableText.contentWidth

            anchors {
                left: (delegate.bankTag > 0 || delegate.iconImage) ? breadcrumbTag.right : rkDefaultBadge.right
                right: arrow.visible ? arrow.left : parent.right
                margins: 10
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: subTextScrollableText.text ? Math.abs(spacing) / 2 : 0
            }
            spacing: -8

            ScrollableText {
                id: titleScrollableText
                objectName: "BreadcrumbViewDelegateScrollableTitle"

                anchors {
                    left: parent.left
                    right: parent.right
                }
                height: delegate.height / 2 + 2

                color: (delegate.isCurrentRow || isCurrentTrackCollection) ? "#FFFFFF" : "#E2E8F0"
                scroll: delegate.isCurrentRow && delegate.isInFocus
            }

            AIRFont {
                id: subTextFont
                pointSizeF: 12
                family: root.robotoRegularFontLoader.name
            }

            ScrollableText {
                id: subTextScrollableText
                visible: text !== ""
                anchors {
                    left: parent.left
                    right: parent.right
                }
                height: delegate.height / 2 + 2
                font: subTextFont.font
                text: ""
                color: Style.font02Color
                scroll: delegate.isCurrentRow && delegate.isInFocus
            }
        }

        Icons.ColoredImage {
            objectName: "TidalIcon"
            anchors {
                verticalCenter: parent.verticalCenter
                left: textColumn.left
                leftMargin: textColumn.textContentWidth + 12
            }
            width: 30
            height: 30
            source: "qrc:/Skins/UIKit/Icons/SourceTIDAL.png"
            color: delegate.isCurrentRow ? Style.icon02Color : Style.font01Color
            visible: !delegate.isFetching && delegate.isTidalOfflinePlaylist
        }

        Item {
            id: arrow

            anchors {
                top: parent.top
                bottom: parent.bottom
                right: parent.right
            }

            width: 80
            visible: delegate.hasChildren || delegate.isFetching || delegate.isSmartlist || delegate.isStemslist

            Icons.ColoredImage {
                objectName: "arrow"
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -2
                source: Qt.resolvedUrl("img/arrow.png")
                rotation: 180
                color: delegate.isCurrentRow ? Style.icon02Color : Style.font01Color

                visible: !spinner.visible && delegate.hasChildren

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }
            }

            Spinner {
                id: spinner
                anchors.centerIn: parent
                width: 32
                height: 32
                visible: delegate.isFetching
                rotation: delegate.isFetching ? delegate.spinnerRotation : 0
                spinnerAnimation: null
            }

            Icons.ColoredImage {
                objectName: "SmartlistCog"
                anchors.centerIn: parent
                source: Qt.resolvedUrl("img/settings.png")
                color: delegate.isCurrentRow ? Style.icon02Color : Style.font01Color
                visible: !delegate.isFetching && delegate.isSmartlist

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }
            }

            Icons.ColoredImage {
                objectName: "StemsIcon"
                id: stemsIcon
                anchors.centerIn: parent
                source: "qrc:/Skins/UIKit/Icons/Stems30x30.png"
                color: delegate.isCurrentRow ? Style.icon02Color : Style.font01Color
                visible: !delegate.isFetching && delegate.isStemslist

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }

                PulseAnimation {
                    id: pulseAnimation

                    readonly property StemsQueueManager manager: Planck.librarianController.stemsQueueManager || null
                    running: manager && manager.totalRenderStemsQueueCount > 0
                    target: stemsIcon
                    property: "opacity"
                }
            }
        }
    }
}
