import QtQuick
import QtQml
import airQuick
import Planck

import EngineOS.UI.Style

Item {
    id: control
    objectName: "Deck_TimeInfo"

    implicitHeight: flipable.implicitHeight
    implicitWidth: flipable.implicitWidth

    readonly property TimeInfoInterface timeInfo: deckIndex > 0
        ? PlanckGUI.views.timeInfoViewController.timeInfoViews[deckIndex - 1]
        : null

    property int deckIndex: 1
    property real infinitySignScale: 1
    readonly property bool showInfinity: control.timeInfo && control.timeInfo.showInfinity
    readonly property bool showNegative: control.timeInfo && !control.timeInfo.flipped
    property int textAligned: Text.AlignRight
    property bool showMilliseconds: true
    property int extraTouchHeight: 0

    AIRFont {
        id: timeAirFont
        pointSizeF: 57
        family: root.robotoRegularFontLoader.name
    }
    property font timeFont: timeAirFont.font
    property alias timeFontSize: timeAirFont.pointSizeF

    AIRFont {
        id: floatAirFont
        pointSizeF: 40
        family: root.robotoRegularFontLoader.name
    }
    property font floatFont: floatAirFont.font
    property alias floatFontSize: floatAirFont.pointSizeF

    property real floatBottomMargin: floatAirFont.descent / 2

    property color timeColor: Style.font02Color
    property color unloadedColor: Style.font01Color
    property color floatColor: timeColor

    Flipable {
        id: flipable
        objectName: "TimeInfo_Flipable"
        anchors.fill: parent
        implicitHeight: front.implicitHeight
        implicitWidth: front.implicitWidth

        onSideChanged: {
            front.item.showing = !front.item.showing
            back.item.showing = !back.item.showing
            implicitHeight = Qt.binding(_ => (front.item.showing ? front.implicitHeight : back.implicitHeight))
            implicitWidth = Qt.binding(_ => (front.item.showing ? front.implicitWidth : back.implicitWidth))
        }

        property bool completed: false
        Component.onCompleted: completed = true

        transform: Rotation {
            id: rotation
            origin.x: flipable.width / 2
            origin.y: flipable.height / 2
            axis.x: 1
            axis.y: 0
            axis.z: 0
            angle: 0
        }
        states: State {
            id: flipState
            name: "back"
            when: !showNegative
            PropertyChanges {
                target: rotation
                angle: 180
            }
        }
        transitions: Transition {
            NumberAnimation {
                target: rotation
                property: "angle"
                duration: control.timeInfo && control.timeInfo.enabled && flipable.completed ? 500 : 0
                easing.type: Easing.OutQuint
            }
        }
        front: Loader {
            anchors.centerIn: parent
            sourceComponent: contentComponent
            onItemChanged: if (item) item.showing = true
        }
        back: Loader {
            anchors.centerIn: parent
            sourceComponent: contentComponent
            onItemChanged: if (item) item.showing = false
        }
    }

    enabled: timeInfo && timeInfo.enabled

    Component {
        id: contentComponent

        Item {
            id: content
            property bool showing

            implicitHeight: timeTextItem.contentHeight
            implicitWidth: timeTextItem.contentWidth + (floatText.visible ? floatText.width : 0)

            Text {
                id: timeTextItem
                objectName: "Deck_TimeInfo_TextItem"
                anchors {
                    fill: parent
                    rightMargin: floatText.visible ? floatText.width : 0
                }
                horizontalAlignment: control.textAligned
                textFormat: Text.PlainText
                color: control.timeInfo && control.timeInfo.enabled ? control.timeColor : control.unloadedColor
                font.family: Style.fontH3.family
                font.pixelSize: control.height > 26 ? 30 : 22
                font.weight: Font.Light
                verticalAlignment: Text.AlignVCenter
                visible: !showInfinity

                Binding {
                    target: timeTextItem
                    property: "text"
                    value: control.timeInfo ? control.timeInfo.time : ""
                    when: control.visible && showing
                    restoreMode: Binding.RestoreNone
                }

                Loader {
                    id: floatText
                    anchors {
                        left: parent.right
                        bottom: parent.bottom
                        bottomMargin: control.floatBottomMargin
                    }
                    active: control.showMilliseconds && showing
                    visible: active && control.visible
                    sourceComponent: Text {
                        id: floatTextItem
                        objectName: "Deck_TimeInfo_FloatTextItem"
                        textFormat: Text.PlainText
                        color: control.floatColor
                        font: control.floatFont

                        Binding {
                            target: floatTextItem
                            property: "text"
                            value: control.timeInfo ? ".%1".arg(control.timeInfo.milliseconds) : ""
                            when: control.visible && showing
                            restoreMode: Binding.RestoreNone
                        }
                    }
                }
            }

            AIRMouseArea {
                anchors.centerIn: parent
                height: parent.height + extraTouchHeight
                width: parent.width
                onPressed: control.timeInfo.flip()
            }

            Row {
                anchors {
                    centerIn: control.textAligned === Text.AlignLeft ? timeTextItem : parent
                    horizontalCenterOffset: {
                        //leave a space for the minus sign when it's not shown
                        if (showInfinity && !showNegative) {
                            return (minusInf.implicitWidth * control.infinitySignScale) / 2
                        }

                        if (!showInfinity && control.textAligned !== Text.AlignLeft) {
                            return showNegative ? 12 : 20
                        }

                        return 0
                    }
                }
                scale: control.infinitySignScale
                visible: showInfinity
                ColoredImage {
                    id: minusInf
                    source: Qt.resolvedUrl("./img/mininf.png")
                    visible: showNegative
                    color: Style.icon02Color
                }
                ColoredImage {
                    source: Qt.resolvedUrl("./img/infinity.png")
                    color: Style.icon02Color
                }
            }
        }
    }

    // Slip Mode Red Jog LED Ring (Pioneer CDJ-3000 / XDJ-AZ behavior)
    property var slipSavedColors: ({})
    function updateSlipJogLed(deckNum, isSlip) {
        var tagMap = {1: "1A", 2: "2A", 3: "1B", 4: "2B"}
        var tag = tagMap[deckNum]
        if (!tag || typeof Planck === "undefined") return
        var prefProp = Planck.getProperty("/Client/Preferences/Profile/Application/PlayerColor" + tag)
        var deckProp = Planck.getProperty("/Engine/Deck" + deckNum + "/Color")
        var pref4Prop = Planck.getProperty("/Client/Preferences/Profile/Application/PlayerColor" + deckNum)
        if (!prefProp || !prefProp.translator) return
        var cur = String(prefProp.translator.color)
        if (isSlip) {
            if (!slipSavedColors[tag] && cur.toLowerCase() !== "#ff0000") {
                var next = Object.assign({}, slipSavedColors)
                next[tag] = cur
                slipSavedColors = next
            }
            if (cur.toLowerCase() !== "#ff0000") prefProp.translator.color = "#ff0000"
            if (deckProp && deckProp.translator && String(deckProp.translator.color).toLowerCase() !== "#ff0000") deckProp.translator.color = "#ff0000"
            if (pref4Prop && pref4Prop.translator && String(pref4Prop.translator.color).toLowerCase() !== "#ff0000") pref4Prop.translator.color = "#ff0000"
        } else if (slipSavedColors[tag]) {
            var orig = slipSavedColors[tag]
            var next2 = Object.assign({}, slipSavedColors)
            delete next2[tag]
            slipSavedColors = next2
            prefProp.translator.color = orig
            if (deckProp && deckProp.translator) deckProp.translator.color = orig
            if (pref4Prop && pref4Prop.translator) pref4Prop.translator.color = orig
        }
    }
    Repeater {
        model: 4
        Item {
            readonly property int dNum: index + 1
            readonly property var slipProp: (typeof Planck !== "undefined") ? Planck.getProperty("/Engine/Deck" + dNum + "/Track/SlipModeActive") : null
            readonly property bool slipOn: !!(slipProp && slipProp.translator && slipProp.translator.state)
            onSlipOnChanged: control.updateSlipJogLed(dNum, slipOn)
            Component.onCompleted: if (slipOn) control.updateSlipJogLed(dNum, true)
        }
    }
}
