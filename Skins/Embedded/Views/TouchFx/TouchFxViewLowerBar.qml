import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0
import Planck 1.0

import "../MainView/Fx"

Rectangle {
    id: touchFxViewLowerBar

    implicitWidth: 300
    implicitHeight: 72

    color: Style.surface01Color

    property int buttonWidth: 140
    readonly property var azBeatFxPresets: [
        { name: "Delay (AZ)",          targets: ["Delay", "Echo"],                                      rate: 0.5,  p1: 0.45, p2: 0.50, mod: "" },
        { name: "Echo (AZ)",           targets: ["Echo", "Delay"],                                      rate: 0.75, p1: 0.55, p2: 0.50, mod: "" },
        { name: "Ping Pong (AZ)",      targets: ["Ping Pong", "Delay", "Echo"],                         rate: 0.5,  p1: 0.52, p2: 0.50, mod: "" },
        { name: "Spiral (AZ)",         targets: ["Echo", "Delay", "Ping Pong"],                         rate: 0.75, p1: 0.88, p2: 0.72, mod: "spiral" },
        { name: "Reverb (AZ)",         targets: ["Reverb", "Hall Reverb", "Arena Reverb"],              rate: 1.0,  p1: 0.68, p2: 0.60, mod: "" },
        { name: "Trans (AZ)",          targets: ["Auto Gate", "Gate", "Flex Gate", "BeatBreak"],        rate: 0.125,p1: 0.92, p2: 0.50, mod: "" },
        { name: "Filter (AZ)",         targets: ["LFO Filter", "Filter", "Auto Filter", "Phaser"],      rate: 4.0,  p1: 0.62, p2: 0.50, mod: "" },
        { name: "Triplet Filter (AZ)", targets: ["LFO Filter", "Filter", "Auto Filter", "Phaser"],      rate: 0.75, p1: 0.68, p2: 0.50, mod: "" },
        { name: "Flanger (AZ)",        targets: ["Flanger", "Flanger (–)", "Phaser"],              rate: 4.0,  p1: 0.72, p2: 0.55, mod: "" },
        { name: "Phaser (AZ)",         targets: ["Phaser", "Flanger"],                                  rate: 4.0,  p1: 0.68, p2: 0.50, mod: "" },
        { name: "Roll (AZ)",           targets: ["Roll", "BeatBreak", "Delay"],                         rate: 0.5,  p1: 0.75, p2: 0.50, mod: "" },
        { name: "Triplet Roll (AZ)",   targets: ["Roll", "BeatBreak", "Delay"],                         rate: 0.75, p1: 0.75, p2: 0.50, mod: "" },
        { name: "Helix (AZ)",          targets: ["Swell Verb", "Reverse Verb", "Reverb", "Hall Reverb"],rate: 1.0,  p1: 0.86, p2: 0.78, mod: "helix" },
        { name: "Mobius (AZ)",         targets: ["Phaser", "Flanger", "Riser", "Pitch Down"],           rate: 0.25, p1: 0.88, p2: 0.80, mod: "mobius" }
    ]
    property string azSelectedFxName: ""
    property string azActiveMod: ""
    property real azModPhase: 0.0
    function azResolveStockIndex(stockList, targets) {
        if (!stockList || !stockList.length) return 0
        for (let t = 0; t < targets.length; t++) {
            const want = targets[t].toLowerCase()
            for (let i = 0; i < stockList.length; i++) if (String(stockList[i]).toLowerCase() === want) return i
        }
        for (let t = 0; t < targets.length; t++) {
            const want = targets[t].toLowerCase()
            for (let i = 0; i < stockList.length; i++) if (String(stockList[i]).toLowerCase().indexOf(want) >= 0) return i
        }
        return 0
    }
    function azSetParamNorm(param, norm) {
        if (!param) return
        const s = (param.rangeStart !== undefined) ? param.rangeStart : 0.0
        const e = (param.rangeEnd !== undefined) ? param.rangeEnd : 1.0
        param.value = s + (e - s) * Math.max(0.0, Math.min(1.0, norm))
    }
    function azApplyParams(params, preset) {
        if (!params || !preset) return
        try {
            if (params.length > 0 && params[0]) {
                const lbl0 = String(params[0].label || "").toLowerCase()
                if (lbl0.indexOf("beat") >= 0 || lbl0.indexOf("rate") >= 0 || lbl0.indexOf("time") >= 0) params[0].value = preset.rate
                else azSetParamNorm(params[0], preset.p1)
            }
            if (params.length > 1 && params[1]) azSetParamNorm(params[1], preset.p1)
            if (params.length > 2 && params[2]) azSetParamNorm(params[2], preset.p2)
        } catch (e) {}
    }
    function azStepMod(params) {
        if (!params || azActiveMod === "") return
        azModPhase += 0.035
        if (azActiveMod === "mobius") {
            const saw = azModPhase - Math.floor(azModPhase)
            if (params.length > 1 && params[1]) azSetParamNorm(params[1], 0.15 + saw * 0.80)
            if (params.length > 2 && params[2]) azSetParamNorm(params[2], 0.85)
        } else if (azActiveMod === "helix") {
            const rise = Math.min(1.0, azModPhase * 0.45)
            if (params.length > 1 && params[1]) azSetParamNorm(params[1], 0.65 + rise * 0.32)
            if (params.length > 2 && params[2]) azSetParamNorm(params[2], 0.50 + rise * 0.45)
        } else if (azActiveMod === "spiral") {
            const wave = 0.5 + 0.5 * Math.sin(azModPhase * 3.14159)
            if (params.length > 1 && params[1]) azSetParamNorm(params[1], 0.84 + wave * 0.10)
            if (params.length > 2 && params[2]) azSetParamNorm(params[2], 0.40 + wave * 0.45)
        }
    }
    Timer { interval: 45; repeat: true; running: touchFxViewLowerBar.azActiveMod !== "" && (PlanckGUI.views.touchFxView.showDot || PlanckGUI.views.touchFxView.latched); onRunningChanged: if (running) touchFxViewLowerBar.azModPhase = 0.0; onTriggered: touchFxViewLowerBar.azStepMod(PlanckGUI.views.touchFxView.parameters) }
    readonly property var tfxStockList: Array.from(PlanckGUI.views.touchFxView.fxList)
    readonly property var tfxCombinedModel: tfxStockList.concat(azBeatFxPresets.map(p => p.name))

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Button {
            Layout.minimumWidth: 190
            Layout.maximumWidth: 190

            Layout.fillHeight: true
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            topPadding: 10
            bottomPadding: 10
            onClicked: popup.visible = true

            contentItem: DJFxTextParameter {
                objectName: "TouchFxComboBox"
                headerText: "FX Select"
                headerColor: Style.font01Color
                text: touchFxViewLowerBar.azSelectedFxName !== "" ? touchFxViewLowerBar.azSelectedFxName : PlanckGUI.views.touchFxView.loadedEffectName
                textColor: Style.font02Color

                DJFxSelectCarousel {
                    id: popup
                    objectName: "TouchFxComboBoxPopup"
                    model: touchFxViewLowerBar.tfxCombinedModel
                    index: touchFxViewLowerBar.azSelectedFxName !== "" ? model.indexOf(touchFxViewLowerBar.azSelectedFxName) : model.indexOf(PlanckGUI.views.touchFxView.loadedEffectName)
                    onAccepted: result => {
                        popup.visible = false
                        if (result >= touchFxViewLowerBar.tfxStockList.length) { const preset = touchFxViewLowerBar.azBeatFxPresets[result - touchFxViewLowerBar.tfxStockList.length]; if (preset) { touchFxViewLowerBar.azSelectedFxName = preset.name; touchFxViewLowerBar.azActiveMod = preset.mod || ""; touchFxViewLowerBar.azModPhase = 0.0; PlanckGUI.views.touchFxView.selectEffect(touchFxViewLowerBar.azResolveStockIndex(touchFxViewLowerBar.tfxStockList, preset.targets)); touchFxViewLowerBar.azApplyParams(PlanckGUI.views.touchFxView.parameters, preset) } } else { touchFxViewLowerBar.azSelectedFxName = ""; touchFxViewLowerBar.azActiveMod = ""; PlanckGUI.views.touchFxView.selectEffect(result) }
                    }
                    onRejected: popup.visible = false
                }
            }
        }

        Item {
            Layout.fillWidth: true
        }

        FxParameters {
            Layout.fillWidth: true
            model: PlanckGUI.views.touchFxView.parameters
            focused: PlanckGUI.views.touchFxView.showDot
            indicator: "0"
        }

        FlatButton {
            id: muteButton
            objectName: "Mute"
            Layout.fillHeight: true
            Layout.preferredWidth: buttonWidth
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            topInset: 10
            bottomInset: 10

            text: (Math.scI18n ? Math.scI18n.t("MUTE") : "MUTE")
            visible: (Config.device.isPlayer || (typeof root !== "undefined" && root && root.scIsPlayerBoard) || ["JP07", "JP08", "JP13", "JP14"].indexOf(Config.device.name) >= 0) && PlanckGUI.views.touchFxView.hasMute

            onDownChanged: PlanckGUI.views.touchFxView.mutePressed = down

            background: Rectangle {
                color: muteButton.down ? Style.active01Color : Style.surface02Color
                Behavior on color {
                    ColorAnimation {
                        duration: Style.colorAnimationDuration
                    }
                }
            }
            icon.color: down ? Style.surface01Color : Style.icon01Color
        }

        FlatButton {
            id: latchButton
            objectName: "Latch"
            Layout.fillHeight: true
            Layout.preferredWidth: buttonWidth
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            topInset: 10
            bottomInset: 10

            text: (Math.scI18n ? Math.scI18n.t("LATCH") : "LATCH")
            checked: PlanckGUI.views.touchFxView.latched
            onClicked: PlanckGUI.views.touchFxView.latched = !PlanckGUI.views.touchFxView.latched

            background: Rectangle {
                color: latchButton.checked ? Style.active01Color : Style.surface02Color
                Behavior on color {
                    ColorAnimation {
                        duration: Style.colorAnimationDuration
                    }
                }
            }
            icon.color: {
                if (down) {
                    Style.active02Color
                } else if (checked) {
                    Style.surface01Color
                } else {
                    upColor
                }
            }
        }
    }
}
