import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import EngineOS.UI.Style
import EngineOS.UI.Controls
import UIKit.Icons

import Planck

RowLayout {
    id: beatJump

    required property BeatJumpViewInterface view
    property int deckIndex: 1
    function scOpenBjPopup() {
        if (typeof root === "undefined" || !root) {
            const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/BeatJumpIndex")
            if (p && p.translator) p.translator.incValue(0, 1, 0, true)
            return
        }
        if (scBjPopup.opened) { scBjPopup.close(); return }
        const pt = beatJumpText.mapToItem(root, beatJumpText.width / 2, beatJumpText.height)
        const pw = scBjPopup.implicitWidth > 0 ? scBjPopup.implicitWidth : 138
        const ph = scBjPopup.implicitHeight > 0 ? scBjPopup.implicitHeight : 60
        const rw = root.width > 0 ? root.width : 1280
        const rh = root.height > 0 ? root.height : 800
        const px = Math.max(8, Math.min(rw - pw - 8, Math.round(pt.x - pw / 2)))
        const py = Math.max(8, Math.min(rh - ph - 8, Math.round(pt.y + 4)))
        scBjPopup.x = px
        scBjPopup.y = py
        scBjPopup.scCaretX = Math.max(14, Math.min(pw - 14, Math.round(pt.x - px)))
        scBjPopup.open()
        scBjPopupTimer.restart()
    }
    Timer {
        id: scBjPopupTimer
        interval: 5000
        repeat: false
        onTriggered: scBjPopup.close()
    }
    Connections {
        target: Planck.getProperty("/GUI/ShowBrowseView") ? Planck.getProperty("/GUI/ShowBrowseView").translator : null
        enabled: scBjPopup.opened
        function onStateChanged() { scBjPopup.close() }
    }
    Connections {
        target: Planck.getProperty("/GUI/CloseDialogs") ? Planck.getProperty("/GUI/CloseDialogs").translator : null
        enabled: scBjPopup.opened
        function onStateChanged() { scBjPopup.close() }
    }
    Connections {
        target: typeof root !== "undefined" ? root : null
        enabled: scBjPopup.opened
        ignoreUnknownSignals: true
        function onCurrentOverlayChanged() { scBjPopup.close() }
    }
    Popup {
        id: scBjPopup
        objectName: "EngineX_BeatJumpPopup_" + beatJump.deckIndex
        property real scCaretX: 69
        parent: typeof root !== "undefined" && root ? root : beatJump
        modal: false
        dim: false
        padding: 0
        closePolicy: Popup.CloseOnPressOutside | Popup.CloseOnEscape
        onClosed: scBjPopupTimer.stop()
        background: Item {}
        contentItem: Item {
            implicitWidth: scBjBox.implicitWidth
            implicitHeight: scBjBox.implicitHeight + 6
            Rectangle {
                x: scBjPopup.scCaretX - 5
                y: 1
                width: 10
                height: 10
                rotation: 45
                color: "#22252a"
                border.width: 1
                border.color: "#e0e0e0"
            }
            Rectangle {
                id: scBjBox
                y: 6
                implicitWidth: scBjRow.implicitWidth + 12
                implicitHeight: scBjRow.implicitHeight + 12
                radius: 6
                color: "#22252a"
                border.width: 1
                border.color: "#e0e0e0"
                Rectangle {
                    x: scBjPopup.scCaretX - 6
                    y: -1
                    width: 12
                    height: 3
                    color: "#22252a"
                }
                Row {
                    id: scBjRow
                    anchors.centerIn: parent
                    spacing: 8
                    Rectangle {
                        objectName: "EngineX_BeatJumpHalvePopup_" + beatJump.deckIndex
                        width: 58
                        height: 40
                        radius: 6
                        color: scBjHalveMa.pressed ? "#3d434e" : "#2c3038"
                        border.width: 2
                        border.color: "#f0f0f0"
                        Text {
                            anchors.centerIn: parent
                            text: "\u00d71/2"
                            color: "#ffffff"
                            font.pixelSize: 15
                            font.bold: true
                        }
                        MouseArea {
                            id: scBjHalveMa
                            anchors.fill: parent
                            onClicked: {
                                const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/BeatJumpHalve")
                                if (p && p.translator) p.translator.state = true
                                scBjPopupTimer.restart()
                            }
                        }
                    }
                    Rectangle {
                        objectName: "EngineX_BeatJumpDoublePopup_" + beatJump.deckIndex
                        width: 58
                        height: 40
                        radius: 6
                        color: scBjDoubleMa.pressed ? "#3d434e" : "#2c3038"
                        border.width: 2
                        border.color: "#f0f0f0"
                        Text {
                            anchors.centerIn: parent
                            text: "\u00d72"
                            color: "#ffffff"
                            font.pixelSize: 15
                            font.bold: true
                        }
                        MouseArea {
                            id: scBjDoubleMa
                            anchors.fill: parent
                            onClicked: {
                                const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/BeatJumpDouble")
                                if (p && p.translator) p.translator.state = true
                                scBjPopupTimer.restart()
                            }
                        }
                    }
                }
            }
        }
    }

    property alias textFont: beatJumpText.font
    property alias iconWidth: beatJumpImage.implicitWidth
    property alias iconHeight: beatJumpImage.implicitHeight
    property alias textHorizontalAlignment: beatJumpText.horizontalAlignment

    readonly property string beatJumpLabel: view ? view.beatJumpLabel : ""

    spacing: 6

    Connections {
        enabled: view
        target: view
        function onBeatJumpActiveTriggered() {
            beatJumpImageAnimation.running = true
            beatJumpTextAnimation.running = true
        }
    }

    BeatJumpSize {
        id: beatJumpImage
        objectName: "Deck_BeatJump_Icon"
        implicitWidth: 48
        implicitHeight: 25

        color: Style.icon01Color

        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: 0
            anchors.topMargin: -6
            anchors.bottomMargin: -6
            onClicked: { const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/JumpBack"); if (p && p.translator) p.translator.state = true }
        }

        SequentialAnimation {
            id: beatJumpImageAnimation

            PropertyAnimation {
                target: beatJumpImage
                property: "color"
                to: Style.active01Color
                duration: Style.colorAnimationDuration
            }

            PropertyAnimation {
                target: beatJumpImage
                property: "color"
                to: Style.icon01Color
                duration: Style.colorAnimationDuration
            }
        }
    }

    Text {
        id: beatJumpText
        Layout.fillWidth: parent.Layout.preferredWidth > 0 && parent.Layout.preferredWidth <= 64
        Layout.minimumWidth: parent.Layout.preferredWidth > 0 && parent.Layout.preferredWidth <= 64 ? 0 : -1
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 14
        rightPadding: 14
        objectName: "Deck_BeatJump_Text"

        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.StyledText

        Layout.alignment: Qt.AlignHCenter | Qt.AlignLeft
        Layout.preferredWidth: parent.Layout.preferredWidth
            ? parent.Layout.preferredWidth - parent.spacing - beatJumpImage.width
            : -1

        font: Style.fontH0
        color: Style.font01Color

        text: beatJump.beatJumpLabel

        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: 14
            anchors.topMargin: -6
            anchors.bottomMargin: -6
            onClicked: beatJump.scOpenBjPopup()
        }
        Text {
            objectName: "Deck_BeatJump_Forward"
            anchors.right: parent.right
            height: parent.height
            width: 14
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
            font: beatJumpText.font
            color: Style.font01Color
            text: "\u00bb"
        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: 0
            anchors.topMargin: -6
            anchors.bottomMargin: -6
            onClicked: { const p = Planck.getProperty("/Engine/Deck" + beatJump.deckIndex + "/Track/BeatJump/JumpForward"); if (p && p.translator) p.translator.state = true }
        }
        }

        SequentialAnimation {
            id: beatJumpTextAnimation

            PropertyAnimation {
                target: beatJumpText
                property: "color"
                to: Style.active01Color
                duration: Style.colorAnimationDuration
            }

            PropertyAnimation {
                target: beatJumpText
                property: "color"
                to: Style.font01Color
                duration: Style.colorAnimationDuration
            }
        }
    }
}
