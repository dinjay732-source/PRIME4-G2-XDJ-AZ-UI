import QtQuick
import QtQuick.Layouts
import Planck
import UIKit.Style

Item {
    id: control

    property bool activeDeck: deckView && deckView.deckData.activeDeck
    property color backgroundColor: "#05070A"
    required property int deckIndex
    readonly property PerformanceViewDeckInterface deckView: deckIndex > 0
        ? PlanckGUI.views.performanceViewController.deckController.deckViews[deckIndex - 1]
        : null
    readonly property bool beatGridEdit: {
        const editor = PlanckGUI.views.beatGridEditor(planckQuickView.screenLocation)
        return editor && editor.isOpen
    }
    property bool fill: false
    property bool greyOut: false
    property bool selected: false
    property bool inFocus: beatGridEdit ? selected : activeDeck
    readonly property color scOwnColor: deckView ? deckView.deckData.deckColor : "transparent"
    readonly property bool scPlayerFourDeck: typeof root !== "undefined" && !!root && !!root.scFourDeckRole && (!!root.scIsPlayerBoard || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0)
    function scPref(n) { const p = Planck.getProperty("/Client/Preferences/Profile/Application/PlayerColor" + n); return p && p.translator ? p.translator.color : "transparent" }
    function scLayerPref(n) {
        const pp = Planck.getProperty("/Client/Preferences/Player")
        const pn = (pp && pp.translator && parseInt(pp.translator.string)) || 1
        const role = typeof root !== "undefined" && root && root.scFourDeckRole ? root.scFourDeckRole : (pn === 2 ? "24" : "13")
        const tags = {1: "1A", 2: "2A", 3: "1B", 4: "2B"}
        const dA = parseInt(role[0]), dB = role.length > 1 ? parseInt(role[1]) : 0
        if (dA >= 1 && dA <= 4) tags[dA] = pn + "A"
        if (dB >= 1 && dB <= 4) tags[dB] = pn + "B"
        return scPref(tags[n] || n)
    }
    function scBlank(c) { return c.a === 0 || (c.r === c.g && c.g === c.b && (c.r === 0 || c.r === 1)) }
    readonly property var scAzColors: ["#0088EE", "#FF4400", "#00CC66", "#FFAA00"]
    readonly property color playerColor: deckIndex >= 1 && deckIndex <= 4 ? scAzColors[deckIndex - 1] : scOwnColor

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        DeckColorGradient {
            id: topColorGradient

            Layout.fillHeight: control.fill
            Layout.fillWidth: true
            Layout.preferredHeight: 4
            deckColorBase: playerColor
            dimColor: !inFocus
            visible: control.activeDeck && !control.greyOut
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 4
            color: Style.surface04Color
            visible: (!control.fill && !control.activeDeck) || control.greyOut
        }

        Rectangle {
            Layout.fillHeight: true
            Layout.fillWidth: true
            color: control.backgroundColor
            gradient: control.activeDeck && !control.greyOut && inFocus ? deckGradient : undefined
            visible: !control.fill || !topColorGradient.visible

            Gradient {
                id: deckGradient

                GradientStop {
                    color: Style.alpha(control.playerColor, 0.14)
                    position: 0
                }

                GradientStop {
                    color: control.backgroundColor
                    position: 50 / control.height
                }
            }
        }
    }
}
