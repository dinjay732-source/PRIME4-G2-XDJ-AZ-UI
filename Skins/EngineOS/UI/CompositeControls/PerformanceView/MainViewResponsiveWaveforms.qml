import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

import EngineOS.UI.Style 1.0
import Embedded
import EngineOS.UI.CompositeControls 1.0
import Planck 1.0

Control {
    id: responsiveWaveform
    objectName: "MainViewResponsiveWaveforms"

    required property bool suppressFxPopups

    required property bool hasFullScreenGradient

    required property PerformanceViewControllerInterface control
    readonly property PerformanceViewDeckControllerInterface deckControl: control.deckController
    readonly property PadViewControllerInterface padViewController: control.padViewController

    readonly property int deckGroupMode: deckControl.deckGroupMode
    readonly property bool padsVisible: padViewController && padViewController.visible

    readonly property bool gradientVisible: responsiveWaveform.hasFullScreenGradient &&
        (topDecks.visible || bottomDecks.visible)

    readonly property bool flushSections: Config.device.isPlayer && deckControl.useLayoutProxyDeck

    readonly property bool transparentDeckBackgrounds: responsiveWaveform.gradientVisible ||
        [PerformanceViewDeckInterface.Wave, PerformanceViewDeckInterface.Art].includes(deckControl.deckStyle)

    readonly property bool isWaveDualDeck: topDecks.visible &&
        bottomDecks.visible &&
        deckControl.deckStyle === PerformanceViewDeckInterface.Wave

    readonly property bool isArtDeck: deckControl.deckStyle === PerformanceViewDeckInterface.Art

    readonly property bool isStackedDeckPair: responsiveWaveform.deckControl.useLayoutProxyDeck &&
        topDecks.visible &&
        bottomDecks.visible

    readonly property int stackedWaveformTopMargin: Config.device.isPlayer ? -4 : -2

    property bool padModeSelectVisible: false
    Connections {
        target: padViewController ?? null
        function onPadModeSelectVisibleChanged() {
            responsiveWaveform.padModeSelectVisible = padViewController.isPadModeSelectVisible(
                planckQuickView.screenLocation
            )
        }
    }

    contentItem: ColumnLayout {
        spacing: responsiveWaveform.flushSections ? 0 : 2

        // Barra superiore touch stile AlphaTheta XDJ-AZ (sempre visibile in Performance View)
        Rectangle {
            id: xdjWaveformTopBar
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            Layout.minimumHeight: 34
            Layout.maximumHeight: 34
            visible: !responsiveWaveform.isArtDeck
            z: 50
            color: "#090E18"
            border.color: "#1B2536"
            border.width: 1

            property int activeViewSlot: (typeof root !== "undefined" && root && root.scViewActive) ? root.scViewActive : 1
            property var pAutoPlay: Planck.getProperty("/Client/Preferences/Profile/Application/AutoPlay")
            property bool isContinue: pAutoPlay && pAutoPlay.translator ? Boolean(pAutoPlay.translator.state) : false
            property var pQuantGrid: Planck.getProperty("/Client/Preferences/Profile/Application/QuantizeToGrid")
            property bool isAutoHotCue: pQuantGrid && pQuantGrid.translator ? (Number(pQuantGrid.translator.index) > 0) : false
            property var pQuantMaster: Planck.getProperty("/Engine/Master/QuantizeEnabled")
            property bool isAutoCue: pQuantMaster && pQuantMaster.translator ? Boolean(pQuantMaster.translator.state) : false
            property bool isSmartCue: false

            Component.onCompleted: {
                var xhr = new XMLHttpRequest()
                xhr.open("GET", "http://127.0.0.1:8080/v1/enginex/views")
                xhr.onreadystatechange = function() {
                    if (xhr.readyState === 4 && xhr.status === 200) {
                        try {
                            var d = JSON.parse(xhr.responseText)
                            if (d && d.active) xdjWaveformTopBar.activeViewSlot = Number(d.active)
                        } catch (e) {}
                    }
                }
                xhr.send()
            }

            function selectView(slot) {
                if (typeof root !== "undefined" && root) {
                    if (root.scViewActive === slot) {
                        if (root.scViewSave) root.scViewSave()
                        return
                    }
                    if (root.scViewSave) root.scViewSave()
                    activeViewSlot = slot
                    if (root.scViewSelect) {
                        root.scViewSelect(slot)
                        return
                    }
                }
                activeViewSlot = slot
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                    text: "WAVEFORM"
                    color: "#F2F6FC"
                    font.pixelSize: 15
                    font.bold: true
                    Layout.rightMargin: 6
                }

                // Gruppo 1: 2 DECK | 2/4 DECK | 4 DECK (View 1 | View 3 | View 4)
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: deckRow.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Row {
                        id: deckRow
                        anchors.centerIn: parent
                        spacing: 7
                        Text {
                            text: "2 DECK"
                            color: xdjWaveformTopBar.activeViewSlot === 1 ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: xdjWaveformTopBar.selectView(1) }
                        }
                        Text { text: "|"; color: "#5C6A82"; font.pixelSize: 11 }
                        Text {
                            text: "2/4 DECK"
                            color: xdjWaveformTopBar.activeViewSlot === 3 ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: xdjWaveformTopBar.selectView(3) }
                        }
                        Text { text: "|"; color: "#5C6A82"; font.pixelSize: 11 }
                        Text {
                            text: "4 DECK"
                            color: xdjWaveformTopBar.activeViewSlot === 4 ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: xdjWaveformTopBar.selectView(4) }
                        }
                    }
                }

                Text { text: "|"; color: "#49566E"; font.pixelSize: 13 }

                // Gruppo 2: SINGLE | CONTINUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: contRow.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Row {
                        id: contRow
                        anchors.centerIn: parent
                        spacing: 7
                        Text {
                            text: "SINGLE"
                            color: !xdjWaveformTopBar.isContinue ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: if (xdjWaveformTopBar.pAutoPlay && xdjWaveformTopBar.pAutoPlay.translator) xdjWaveformTopBar.pAutoPlay.translator.state = false }
                        }
                        Text { text: "|"; color: "#5C6A82"; font.pixelSize: 11 }
                        Text {
                            text: "CONTINUE"
                            color: xdjWaveformTopBar.isContinue ? "#2E9BFF" : "#D4DCE8"
                            font.pixelSize: 11; font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: if (xdjWaveformTopBar.pAutoPlay && xdjWaveformTopBar.pAutoPlay.translator) xdjWaveformTopBar.pAutoPlay.translator.state = true }
                        }
                    }
                }

                // Gruppo 3: SMART CUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: smartCueTxt.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Text {
                        id: smartCueTxt
                        anchors.centerIn: parent
                        text: "SMART CUE"
                        color: xdjWaveformTopBar.isSmartCue ? "#2E9BFF" : "#D4DCE8"
                        font.pixelSize: 11; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            xdjWaveformTopBar.isSmartCue = !xdjWaveformTopBar.isSmartCue
                            if (typeof PlanckGUI !== "undefined" && PlanckGUI && PlanckGUI.views && PlanckGUI.views.preferencesView) {
                                PlanckGUI.views.preferencesView.smartHeadphoneCueClicked()
                            }
                        }
                    }
                }

                // Gruppo 4: A. HOT CUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: aHotCueTxt.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Text {
                        id: aHotCueTxt
                        anchors.centerIn: parent
                        text: "A. HOT CUE"
                        color: xdjWaveformTopBar.isAutoHotCue ? "#2E9BFF" : "#D4DCE8"
                        font.pixelSize: 11; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (xdjWaveformTopBar.pQuantGrid && xdjWaveformTopBar.pQuantGrid.translator) {
                                xdjWaveformTopBar.pQuantGrid.translator.index = xdjWaveformTopBar.isAutoHotCue ? 0 : 1
                            }
                        }
                    }
                }

                // Gruppo 5: A. CUE
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: aCueTxt.implicitWidth + 18
                    color: "#0C1220"
                    border.color: "#3A465C"
                    border.width: 1
                    Text {
                        id: aCueTxt
                        anchors.centerIn: parent
                        text: "A. CUE"
                        color: xdjWaveformTopBar.isAutoCue ? "#2E9BFF" : "#D4DCE8"
                        font.pixelSize: 11; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: if (xdjWaveformTopBar.pQuantMaster && xdjWaveformTopBar.pQuantMaster.translator) xdjWaveformTopBar.pQuantMaster.translator.state = !xdjWaveformTopBar.isAutoCue
                    }
                }

                Item { Layout.fillWidth: true }
            }
        }

        Item {
            Layout.preferredHeight: responsiveWaveform.isWaveDualDeck ? 36 : responsiveWaveform.isArtDeck ? 0 : 90
            visible: responsiveWaveform.deckControl.deckStyle !== PerformanceViewDeckInterface.Classic &&
                !planckQuickView.isMainScreen
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 400
            spacing: 2

            Waveforms {
                objectName: "MainViewResponsiveWaveforms_Waveforms"
                Layout.fillWidth: true
                Layout.fillHeight: true

                control: responsiveWaveform.control.waveformController
                showPerformanceLibrary: responsiveWaveform.control.libraryView &&
                    responsiveWaveform.control.libraryView.visible
                decksSwapped: responsiveWaveform.scDecksSwapped
                playheadPosition: responsiveWaveform.control.waveformController.playheadPosition.toFixed(4)
                isPortrait: PlanckGUI.views.isPortrait
                deckStyle: responsiveWaveform.deckControl.deckStyle
            }

            Rectangle {
                id: azRightBeatFxPanel
                Layout.preferredWidth: 168; Layout.minimumWidth: 168; Layout.maximumWidth: 168; Layout.fillHeight: true
                color: "#000000"; border.width: 1; border.color: "#2A2F3A"
                readonly property var pFxOn: Planck.getProperty("/GUI/FxViewEnabled")
                visible: !responsiveWaveform.isArtDeck && !!(pFxOn && pFxOn.translator && pFxOn.translator.state)
                readonly property bool compactMode: height < 390
                property int selectedFxUnit: 1
                readonly property var fx1: (typeof PlanckGUI !== "undefined" && PlanckGUI.views && PlanckGUI.views.embeddedDJFx) ? (selectedFxUnit === 2 ? PlanckGUI.views.embeddedDJFx.fx2 : PlanckGUI.views.embeddedDJFx.fx1) : null
                property var azSelectedPreset: null
                property real azModPhase: 0.0
                readonly property var azBeatFxPresets: [
                    {name:"Delay (AZ)",targets:["Delay","Echo"],rate:0.5,p1:0.52,p2:0.55,mod:""},
                    {name:"Echo (AZ)",targets:["Echo","Delay"],rate:0.75,p1:0.66,p2:0.58,mod:""},
                    {name:"Ping Pong (AZ)",targets:["Ping Pong","Delay","Echo"],rate:0.5,p1:0.60,p2:0.55,mod:""},
                    {name:"Spiral (AZ)",targets:["Echo","Delay","Ping Pong"],rate:0.75,p1:0.91,p2:0.76,mod:"spiral"},
                    {name:"Reverb (AZ)",targets:["Reverb","Hall Reverb","Arena Reverb"],rate:1.0,p1:0.74,p2:0.65,mod:""},
                    {name:"Trans (AZ)",targets:["Flex Gate","Auto Gate","Gate","BeatBreak"],rate:0.125,p1:0.95,p2:0.55,mod:""},
                    {name:"Filter (AZ)",targets:["LFO Filter","Filter","Auto Filter","Phaser"],rate:4.0,p1:0.74,p2:0.62,mod:""},
                    {name:"Triplet Filter (AZ)",targets:["LFO Filter","Filter","Auto Filter","Phaser"],rate:0.75,p1:0.76,p2:0.64,mod:""},
                    {name:"Flanger (AZ)",targets:["Flanger","Flanger (–)","Phaser"],rate:4.0,p1:0.78,p2:0.60,mod:""},
                    {name:"Phaser (AZ)",targets:["Phaser","Flanger"],rate:4.0,p1:0.74,p2:0.58,mod:""},
                    {name:"Roll (AZ)",targets:["Roll","BeatBreak","Delay"],rate:0.5,p1:0.82,p2:0.50,mod:""},
                    {name:"Triplet Roll (AZ)",targets:["Roll","BeatBreak","Delay"],rate:0.75,p1:0.82,p2:0.50,mod:""},
                    {name:"Helix (AZ)",targets:["Swell Verb","Reverse Verb","Reverb","Hall Reverb"],rate:1.0,p1:0.89,p2:0.82,mod:"helix"},
                    {name:"Mobius (AZ)",targets:["Phaser","Flanger","Riser","Pitch Down"],rate:0.25,p1:0.91,p2:0.85,mod:"mobius"},
                    {name:"Rev Delay (RB)",targets:["Reverse Delay","Delay"],rate:0.5,p1:0.68,p2:0.60,mod:""},
                    {name:"MT Delay (RB)",targets:["Ping Pong","Delay"],rate:0.375,p1:0.74,p2:0.65,mod:""},
                    {name:"Up Echo (RB)",targets:["Echo","Delay"],rate:0.5,p1:0.86,p2:0.75,mod:"up_echo"},
                    {name:"Down Echo (RB)",targets:["Echo","Delay"],rate:0.5,p1:0.86,p2:0.25,mod:"down_echo"},
                    {name:"Pan (RB)",targets:["Auto Gate","Flex Gate","Phaser"],rate:0.5,p1:0.82,p2:0.50,mod:""},
                    {name:"Slip Roll (RB)",targets:["Roll","BeatBreak"],rate:0.25,p1:0.86,p2:0.50,mod:""},
                    {name:"Rev Roll (RB)",targets:["Reverse Delay","Roll"],rate:0.5,p1:0.85,p2:0.50,mod:""},
                    {name:"Robot (RB)",targets:["Crush","Flanger"],rate:0.125,p1:0.82,p2:0.65,mod:""},
                    {name:"Pitch (RB)",targets:["Pitch Down","Scale Down"],rate:1.0,p1:0.76,p2:0.50,mod:""},
                    {name:"Enigma Jet (RB)",targets:["Flanger","Flanger (–)"],rate:4.0,p1:0.90,p2:0.82,mod:"helix"},
                    {name:"Mobius Saw (RB)",targets:["Phaser","Riser"],rate:0.25,p1:0.91,p2:0.85,mod:"mobius"},
                    {name:"Mobius Tri (RB)",targets:["Phaser","Flanger"],rate:0.5,p1:0.88,p2:0.80,mod:"spiral"},
                    {name:"Low Cut Echo (RB)",targets:["Echo","Delay"],rate:0.75,p1:0.74,p2:0.84,mod:""},
                    {name:"Vinyl Brake (RB)",targets:["Brake","Backspin"],rate:1.0,p1:0.86,p2:0.50,mod:""},
                    {name:"Stretch (RB)",targets:["Backspin","Scale Down"],rate:0.5,p1:0.80,p2:0.60,mod:""},
                    {name:"Crush Echo (RB)",targets:["Crush","Echo"],rate:0.5,p1:0.84,p2:0.72,mod:""},
                    {name:"Spiral Up (RB)",targets:["Echo","Delay"],rate:0.5,p1:0.90,p2:0.80,mod:"up_echo"},
                    {name:"Spiral Down (RB)",targets:["Echo","Delay"],rate:0.5,p1:0.90,p2:0.20,mod:"down_echo"},
                ]
                function azSetNorm(pr, n) { if (!pr) return; var a = pr.rangeStart||0, b = pr.rangeEnd!==undefined?pr.rangeEnd:1; pr.value = a + (b-a)*Math.max(0,Math.min(1,n)) }
                function azApplyPreset(pr) {
                    if (!fx1 || !fx1.variantParameters || !pr) return; var ps = fx1.variantParameters
                    if (ps[0]) { var l = String(ps[0].label||"").toLowerCase(); if (l.indexOf("beat")>=0||l.indexOf("rate")>=0) ps[0].value = pr.rate; else azSetNorm(ps[0], pr.p1) }
                    if (ps[1]) azSetNorm(ps[1], pr.p1); if (ps[2]) azSetNorm(ps[2], pr.p2)
                }
                Timer {
                    interval: 45; repeat: true
                    running: !!(azRightBeatFxPanel.azSelectedPreset && azRightBeatFxPanel.azSelectedPreset.mod !== "" && azRightBeatFxPanel.fx1 && azRightBeatFxPanel.fx1.enabled)
                    onRunningChanged: if (running) azRightBeatFxPanel.azModPhase = 0.0
                    onTriggered: {
                        var pr = azRightBeatFxPanel.azSelectedPreset, ps = azRightBeatFxPanel.fx1 ? azRightBeatFxPanel.fx1.variantParameters : null; if (!pr || !ps) return
                        azRightBeatFxPanel.azModPhase += 0.035
                        if (pr.mod === "mobius") { var sw = azRightBeatFxPanel.azModPhase - Math.floor(azRightBeatFxPanel.azModPhase); azRightBeatFxPanel.azSetNorm(ps[1], 0.14 + sw*0.82); azRightBeatFxPanel.azSetNorm(ps[2], 0.88) }
                        else if (pr.mod === "helix") { var r = Math.min(1, azRightBeatFxPanel.azModPhase*0.45); azRightBeatFxPanel.azSetNorm(ps[1], 0.68 + r*0.30); azRightBeatFxPanel.azSetNorm(ps[2], 0.52 + r*0.44) }
                        else if (pr.mod === "up_echo") { var u = Math.min(1, azRightBeatFxPanel.azModPhase*0.5); azRightBeatFxPanel.azSetNorm(ps[1], 0.85 + u*0.12); azRightBeatFxPanel.azSetNorm(ps[2], 0.50 + u*0.46) }
                        else if (pr.mod === "down_echo") { var d = Math.min(1, azRightBeatFxPanel.azModPhase*0.5); azRightBeatFxPanel.azSetNorm(ps[1], 0.85 + d*0.12); azRightBeatFxPanel.azSetNorm(ps[2], 0.50 - d*0.46) }
                        else if (pr.mod === "spiral") { var w = 0.5 + 0.5*Math.sin(azRightBeatFxPanel.azModPhase*3.14159); azRightBeatFxPanel.azSetNorm(ps[1], 0.86 + w*0.11); azRightBeatFxPanel.azSetNorm(ps[2], 0.42 + w*0.48) }
                    }
                }
                readonly property string realFxName: {
                    if (azSelectedPreset && azSelectedPreset.name) return String(azSelectedPreset.name).toUpperCase()
                    if (fx1 && fx1.selectParameter && fx1.selectParameter.valueText && String(fx1.selectParameter.valueText).trim() !== "") return String(fx1.selectParameter.valueText).toUpperCase()
                    return "DELAY"
                }
                readonly property var tfx: (typeof PlanckGUI !== "undefined" && PlanckGUI.views && PlanckGUI.views.touchFxView) ? PlanckGUI.views.touchFxView : null
                readonly property var pBeat: (fx1 && fx1.variantParameters && fx1.variantParameters.length > 0) ? fx1.variantParameters[0] : null
                readonly property var pDepth: (fx1 && fx1.variantParameters && fx1.variantParameters.length > 1) ? fx1.variantParameters[1] : null
                readonly property var pBpm1: Planck.getProperty("/Engine/Deck1/CurrentBPM")
                readonly property var pBpm2: Planck.getProperty("/Engine/Deck2/CurrentBPM")
                readonly property var pBpm3: Planck.getProperty("/Engine/Deck3/CurrentBPM")
                readonly property var pBpm4: Planck.getProperty("/Engine/Deck4/CurrentBPM")
                readonly property var pPlay1: Planck.getProperty("/Engine/Deck1/PlayState")
                readonly property var pPlay2: Planck.getProperty("/Engine/Deck2/PlayState")
                readonly property var pPlay3: Planck.getProperty("/Engine/Deck3/PlayState")
                readonly property var pPlay4: Planck.getProperty("/Engine/Deck4/PlayState")
                readonly property var pAsg1: Planck.getProperty("/Engine/Mixer/Channel1/DJFx/Assigned")
                readonly property var pAsg2: Planck.getProperty("/Engine/Mixer/Channel2/DJFx/Assigned")
                readonly property var pAsg3: Planck.getProperty("/Engine/Mixer/Channel3/DJFx/Assigned")
                readonly property var pAsg4: Planck.getProperty("/Engine/Mixer/Channel4/DJFx/Assigned")
                readonly property real bpmVal: {
                    var bpms = [
                        (pBpm1 && pBpm1.translator) ? pBpm1.translator.unnormalized : 0,
                        (pBpm2 && pBpm2.translator) ? pBpm2.translator.unnormalized : 0,
                        (pBpm3 && pBpm3.translator) ? pBpm3.translator.unnormalized : 0,
                        (pBpm4 && pBpm4.translator) ? pBpm4.translator.unnormalized : 0
                    ]
                    var plays = [
                        !!(pPlay1 && pPlay1.translator && pPlay1.translator.state),
                        !!(pPlay2 && pPlay2.translator && pPlay2.translator.state),
                        !!(pPlay3 && pPlay3.translator && pPlay3.translator.state),
                        !!(pPlay4 && pPlay4.translator && pPlay4.translator.state)
                    ]
                    var asgs = [
                        !!(pAsg1 && pAsg1.translator && pAsg1.translator.state),
                        !!(pAsg2 && pAsg2.translator && pAsg2.translator.state),
                        !!(pAsg3 && pAsg3.translator && pAsg3.translator.state),
                        !!(pAsg4 && pAsg4.translator && pAsg4.translator.state)
                    ]
                    for (var i = 0; i < 4; i++) if (asgs[i] && plays[i] && bpms[i] > 0) return bpms[i]
                    for (var j = 0; j < 4; j++) if (plays[j] && bpms[j] > 0) return bpms[j]
                    for (var k = 0; k < 4; k++) if (asgs[k] && bpms[k] > 0) return bpms[k]
                    for (var m = 0; m < 4; m++) if (bpms[m] > 0) return bpms[m]
                    return 0.0
                }
                property bool depthMode: false
                property int selectedPad: -1
                readonly property var beatLabels: ["1/16", "1/8", "1/4", "1/2", "3/4", "1", "2", "4"]
                readonly property var beatValues: [0.0625, 0.125, 0.25, 0.5, 0.75, 1.0, 2.0, 4.0]
                readonly property var xpadLabels: ["1/16", "1/8", "1/4", "1/2", "3/4", "1"]
                readonly property string curBeatTxt: (pBeat && pBeat.valueText) ? String(pBeat.valueText).trim() : "1"
                readonly property int activeBeatIdx: {
                    var idx = beatLabels.indexOf(curBeatTxt)
                    return idx >= 0 ? idx : 5
                }
                function stepBeat(delta) {
                    if (!pBeat) return
                    if (delta < 0 && typeof pBeat.decValue === "function") pBeat.decValue()
                    else if (delta > 0 && typeof pBeat.incValue === "function") pBeat.incValue()
                }
                function selectExactBeat(targetLbl) {
                    if (!pBeat || String(pBeat.valueText).trim() === targetLbl) return
                    var prev = ""
                    for (var i = 0; i < 16; i++) {
                        if (String(pBeat.valueText).trim() === targetLbl) return
                        prev = String(pBeat.valueText)
                        pBeat.decValue()
                        if (String(pBeat.valueText) === prev) break
                    }
                    for (var j = 0; j < 24; j++) {
                        if (String(pBeat.valueText).trim() === targetLbl) return
                        prev = String(pBeat.valueText)
                        pBeat.incValue()
                        if (String(pBeat.valueText) === prev) break
                    }
                }
                function setBeatByIdx(idx) {
                    var c = Math.max(0, Math.min(beatLabels.length - 1, idx))
                    selectExactBeat(beatLabels[c])
                }
                function applyXPadTouch(mx, w) {
                    if (w <= 0) return
                    var ratio = Math.max(0, Math.min(0.9999, mx / w))
                    var idx = Math.floor(ratio * xpadLabels.length)
                    selectedPad = idx
                    if (!depthMode && pBeat) selectExactBeat(xpadLabels[idx])
                    else if (depthMode && pDepth) { var s = pDepth.rangeStart !== undefined ? pDepth.rangeStart : 0; var e = pDepth.rangeEnd !== undefined ? pDepth.rangeEnd : 1; pDepth.value = s + (e - s) * ratio }
                }
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 3; spacing: azRightBeatFxPanel.compactMode ? 2 : 4
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: azRightBeatFxPanel.compactMode ? 20 : 24; color: "#26292E"
                        Rectangle {
                            anchors.left: parent.left; anchors.leftMargin: 3; anchors.verticalCenter: parent.verticalCenter
                            width: 34; height: parent.height - 4; radius: 3
                            color: azRightBeatFxPanel.selectedFxUnit === 1 ? "#00A8FF" : "#181B20"
                            border.width: 1; border.color: azRightBeatFxPanel.selectedFxUnit === 1 ? "#FFFFFF" : "#374151"
                            Text { anchors.centerIn: parent; text: "FX1"; color: azRightBeatFxPanel.selectedFxUnit === 1 ? "#000000" : "#9CA3AF"; font.pixelSize: 10; font.bold: true }
                            MouseArea { anchors.fill: parent; onClicked: azRightBeatFxPanel.selectedFxUnit = 1 }
                        }
                        Text { anchors.centerIn: parent; text: "BEAT FX"; color: "#E5E7EB"; font.pixelSize: 11; font.bold: true }
                        Rectangle {
                            anchors.right: parent.right; anchors.rightMargin: 3; anchors.verticalCenter: parent.verticalCenter
                            width: 34; height: parent.height - 4; radius: 3
                            color: azRightBeatFxPanel.selectedFxUnit === 2 ? "#00A8FF" : "#181B20"
                            border.width: 1; border.color: azRightBeatFxPanel.selectedFxUnit === 2 ? "#FFFFFF" : "#374151"
                            Text { anchors.centerIn: parent; text: "FX2"; color: azRightBeatFxPanel.selectedFxUnit === 2 ? "#000000" : "#9CA3AF"; font.pixelSize: 10; font.bold: true }
                            MouseArea { anchors.fill: parent; onClicked: azRightBeatFxPanel.selectedFxUnit = 2 }
                        }
                    }
                    Row {
                        id: azFxChannelRow; Layout.fillWidth: true; Layout.preferredHeight: azRightBeatFxPanel.compactMode ? 20 : 24; spacing: 2
                        readonly property var targets: ["Channel1", "Channel2", "Channel3", "Channel4", "Main"]
                        function syncTfxChannel(idx) {
                            var u = azRightBeatFxPanel.tfx
                            if (!u || !u.channelAssignViews) return
                            var views = Array.from(u.channelAssignViews)
                            var wantName = (idx === 4) ? "MAIN" : String(idx + 1)
                            var wantCh = (idx === 4) ? 0 : (idx + 1)
                            var targetView = null
                            for (var i = 0; i < views.length; i++) {
                                var v = views[i]
                                if (!v) continue
                                var nm = (v.name !== undefined) ? String(v.name).trim().toUpperCase() : ""
                                if (nm === wantName || (wantName === "MAIN" && (nm === "M" || nm === "MASTER"))) { targetView = v; break }
                            }
                            if (!targetView) {
                                for (var j = 0; j < views.length; j++) {
                                    var v2 = views[j]
                                    if (v2 && v2.channelIndex !== undefined && Number(v2.channelIndex) === wantCh) { targetView = v2; break }
                                }
                            }
                            if (!targetView && idx === 4 && views.length > 0) targetView = views[views.length - 1]
                            if (targetView) {
                                if (typeof targetView.clicked === "function") targetView.clicked()
                                if (typeof u.clickedAssignView === "function") u.clickedAssignView(targetView)
                            }
                        }
                        property int selectedChannelIdx: 4
                        Component.onCompleted: {
                            for (var c = 0; c < targets.length; c++) {
                                var pa = Planck.getProperty("/Engine/Mixer/" + targets[c] + "/DJFx/Assigned")
                                if (pa && pa.translator && pa.translator.state) { selectedChannelIdx = c; break }
                            }
                        }
                        function pickChannel(idx) {
                            selectedChannelIdx = idx
                            for (var c = 0; c < targets.length; c++) {
                                var pa = Planck.getProperty("/Engine/Mixer/" + targets[c] + "/DJFx/Assigned")
                                if (pa && pa.translator && pa.translator.editable !== false) {
                                    pa.translator.state = (c === idx)
                                }
                            }
                            syncTfxChannel(idx)
                        }
                        Repeater {
                            model: ["1", "2", "3", "4", "MAIN"]
                            Rectangle {
                                required property string modelData; required property int index
                                readonly property var pAsg: Planck.getProperty("/Engine/Mixer/" + azFxChannelRow.targets[index] + "/DJFx/Assigned")
                                readonly property bool hwOn: !!(pAsg && pAsg.translator && pAsg.translator.state)
                                onHwOnChanged: if (hwOn) azFxChannelRow.selectedChannelIdx = index
                                readonly property bool on: azFxChannelRow.selectedChannelIdx === index
                                width: index === 4 ? 44 : (parent.width - 52) / 4; height: parent.height; radius: 3
                                color: on ? "#00A8FF" : "#181B20"; border.width: 1; border.color: on ? "#FFFFFF" : "#2D333F"
                                Text { anchors.centerIn: parent; text: modelData; color: on ? "#000000" : "#D1D5DB"; font.pixelSize: index === 4 ? 10 : 11; font.bold: true }
                                MouseArea { anchors.fill: parent; onClicked: azFxChannelRow.pickChannel(index) }
                            }
                        }
                    }
                    Item {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        Column {
                            anchors.centerIn: parent; width: parent.width; spacing: 4
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter; spacing: 4
                                Text { id: azFxBpmTxt; text: azRightBeatFxPanel.bpmVal > 0 ? azRightBeatFxPanel.bpmVal.toFixed(1) : "---.0"; color: "#FFFFFF"; font.pixelSize: azRightBeatFxPanel.compactMode ? 21 : 28; font.weight: Font.Light }
                                Column {
                                    anchors.verticalCenter: azFxBpmTxt.verticalCenter; spacing: 1
                                    Rectangle { width: 32; height: 11; color: "transparent"; border.width: 1; border.color: "#9CA3AF"; Text { anchors.centerIn: parent; text: "AUTO"; color: "#E5E7EB"; font.pixelSize: 7; font.bold: true } }
                                    Text { text: "BPM"; color: "#9CA3AF"; font.pixelSize: 8; font.bold: true }
                                }
                            }
                            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: azRightBeatFxPanel.realFxName; color: "#FFFFFF"; font.pixelSize: 21 }
                        }
                        MouseArea { anchors.fill: parent; onClicked: azBeatFxSelectorPopup.visible = !azBeatFxSelectorPopup.visible }
                    }
                    Row {
                        Layout.fillWidth: true; Layout.preferredHeight: 34; spacing: 1
                        Rectangle { width: (parent.width - 2) / 3; height: parent.height; color: prevFxBeatMa.pressed ? "#374151" : "#181B20"; Text { anchors.centerIn: parent; text: azRightBeatFxPanel.activeBeatIdx > 0 ? azRightBeatFxPanel.beatLabels[azRightBeatFxPanel.activeBeatIdx - 1] : "1/32"; color: "#9CA3AF"; font.pixelSize: 13 } MouseArea { id: prevFxBeatMa; anchors.fill: parent; onClicked: azRightBeatFxPanel.setBeatByIdx(azRightBeatFxPanel.activeBeatIdx - 1) } }
                        Rectangle { width: (parent.width - 2) / 3; height: parent.height; color: "#7A7F88"; Text { anchors.centerIn: parent; text: (azRightBeatFxPanel.pBeat && azRightBeatFxPanel.pBeat.valueText) ? azRightBeatFxPanel.pBeat.valueText : azRightBeatFxPanel.beatLabels[azRightBeatFxPanel.activeBeatIdx]; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true } }
                        Rectangle { width: (parent.width - 2) / 3; height: parent.height; color: nextFxBeatMa.pressed ? "#374151" : "#181B20"; Text { anchors.centerIn: parent; text: azRightBeatFxPanel.activeBeatIdx < azRightBeatFxPanel.beatLabels.length - 1 ? azRightBeatFxPanel.beatLabels[azRightBeatFxPanel.activeBeatIdx + 1] : "8"; color: "#9CA3AF"; font.pixelSize: 13 } MouseArea { id: nextFxBeatMa; anchors.fill: parent; onClicked: azRightBeatFxPanel.setBeatByIdx(azRightBeatFxPanel.activeBeatIdx + 1) } }
                    }
                    Item {
                        Layout.fillWidth: true; Layout.preferredHeight: 24
                        Text { anchors.left: parent.left; anchors.leftMargin: 4; anchors.verticalCenter: parent.verticalCenter; text: "TIME"; color: "#9CA3AF"; font.pixelSize: 11; font.bold: true }
                        Row { anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter; spacing: 2; Text { text: azRightBeatFxPanel.bpmVal > 0 ? Math.round((60000.0 / azRightBeatFxPanel.bpmVal) * azRightBeatFxPanel.beatValues[azRightBeatFxPanel.activeBeatIdx]) : "---"; color: "#FFFFFF"; font.pixelSize: 18; font.weight: Font.Light } Text { anchors.bottom: parent.bottom; anchors.bottomMargin: 2; text: "ms"; color: "#D1D5DB"; font.pixelSize: 10 } }
                    }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 20; color: "#26292E"; Text { anchors.centerIn: parent; text: "X-PAD PARAMETER"; color: "#E5E7EB"; font.pixelSize: 10; font.bold: true } }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 20; color: azRightBeatFxPanel.depthMode ? "#F59E0B" : "#00A8FF"
                        Text { anchors.centerIn: parent; text: azRightBeatFxPanel.depthMode ? "DEPTH" : "BEAT"; color: "#000000"; font.pixelSize: 11; font.bold: true }
                        MouseArea { anchors.fill: parent; onClicked: azRightBeatFxPanel.depthMode = !azRightBeatFxPanel.depthMode }
                    }
                    Rectangle {
                        id: azHardwareXPad
                        Layout.fillWidth: true; Layout.preferredHeight: azRightBeatFxPanel.compactMode ? 40 : 64; radius: 3
                        color: "#14161B"; border.width: 1; border.color: "#2C313C"
                        property real fingerX: -1
                        property bool touching: false
                        property bool autoActivatedFx: false
                        readonly property bool fx1HardwareOn: !!(azRightBeatFxPanel.fx1 && azRightBeatFxPanel.fx1.enabled)
                        readonly property bool isPaddleOnlyFx: {
                            var n = azRightBeatFxPanel.realFxName
                            return n.indexOf("PITCH") >= 0 || n.indexOf("SCALE") >= 0 || n.indexOf("RISER") >= 0 ||
                                   n.indexOf("RISE") >= 0 || n.indexOf("DROP") >= 0 || n.indexOf("REVERSE") >= 0 ||
                                   n.indexOf("SWELL") >= 0 || n.indexOf("BACKSPIN") >= 0 || n.indexOf("BRAKE") >= 0 ||
                                   n.indexOf("HOLD") >= 0 || n.indexOf("RECYCLER") >= 0 || n.indexOf("STUTTER") >= 0
                        }
                        onFx1HardwareOnChanged: ledCanvas.requestPaint()

                        function resolveTfxCandidates(fxUpper) {
                            if (fxUpper.indexOf("CRUSH") >= 0) return ["Bit Crush", "Crush", "LFO Filter"]
                            if (fxUpper.indexOf("FLANGER") >= 0) return ["Flanger"]
                            if (fxUpper.indexOf("PHASER") >= 0 || fxUpper.indexOf("MOBIUS") >= 0) return ["Phaser", "Flanger"]
                            if (fxUpper.indexOf("FILTER") >= 0) return ["LFO Filter", "Filter", "Filter Echo"]
                            if (fxUpper.indexOf("GATE") >= 0 || fxUpper.indexOf("BEATBREAK") >= 0 || fxUpper.indexOf("TRANS") >= 0) return ["Filter Gate", "Gate", "Auto Gate", "BeatBreak"]
                            if (fxUpper.indexOf("ROLL") >= 0 || fxUpper.indexOf("RECYCLER") >= 0 || fxUpper.indexOf("STUTTER") >= 0) return ["Filter Roll", "Roll", "BeatBreak"]
                            if (fxUpper.indexOf("VERB") >= 0 || fxUpper.indexOf("SPACE") >= 0 || fxUpper.indexOf("HELIX") >= 0) return ["Filter Reverb", "Reverb", "Wash Out"]
                            if (fxUpper.indexOf("ECHO") >= 0 || fxUpper.indexOf("DELAY") >= 0 || fxUpper.indexOf("PING PONG") >= 0 || fxUpper.indexOf("SPIRAL") >= 0) return ["Filter Echo", "Echo", "Delay"]
                            if (fxUpper.indexOf("NOISE") >= 0) return ["Noise", "Wash Out", "Filter Reverb"]
                            if (fxUpper.indexOf("PITCH") >= 0 || fxUpper.indexOf("SCALE") >= 0 || fxUpper.indexOf("RISER") >= 0) return ["Wash Out", "Filter Reverb", "LFO Filter"]
                            if (fxUpper.indexOf("BACKSPIN") >= 0 || fxUpper.indexOf("BRAKE") >= 0) return ["Filter Roll", "Wash Out", "Filter Gate"]
                            return ["Filter Echo", "Echo", "Delay"]
                        }

                        function pickTfxEffectIndex(list, fxUpper) {
                            if (!list || !list.length) return 0
                            // 1. Corrispondenza esatta o sottostringa diretta
                            for (var i = 0; i < list.length; i++) {
                                if (String(list[i]).trim().toUpperCase() === fxUpper) return i
                            }
                            for (var j = 0; j < list.length; j++) {
                                if (String(list[j]).trim().toUpperCase().indexOf(fxUpper) >= 0) return j
                            }
                            // 2. Corrispondenza tramite dizionario completo 1:1
                            var cands = resolveTfxCandidates(fxUpper)
                            for (var c = 0; c < cands.length; c++) {
                                var want = cands[c].toUpperCase()
                                for (var k = 0; k < list.length; k++) {
                                    if (String(list[k]).trim().toUpperCase() === want) return k
                                }
                                for (var m = 0; m < list.length; m++) {
                                    if (String(list[m]).trim().toUpperCase().indexOf(want) >= 0) return m
                                }
                            }
                            return 0
                        }

                        function setFxActive(on) {
                            var u = azRightBeatFxPanel.tfx
                            if (!u) return
                            if (on) {
                                // Sincronizza il canale selezionato (1, 2, 3, 4 o MAIN) prima di attivare TouchFx
                                azFxChannelRow.syncTfxChannel(azFxChannelRow.selectedChannelIdx)

                                var wantUpper = azRightBeatFxPanel.realFxName
                                var list = []
                                if (u.fxList && u.fxList.length > 0) {
                                    for (var fi = 0; fi < u.fxList.length; fi++) list.push(String(u.fxList[fi]))
                                }
                                var idx = pickTfxEffectIndex(list, wantUpper)
                                u.selectEffect(idx)
                                u.touched = true
                            } else {
                                u.touched = false
                            }
                            ledCanvas.requestPaint()
                        }
                        onFingerXChanged: ledCanvas.requestPaint()
                        onTouchingChanged: ledCanvas.requestPaint()

                        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 1; color: "#3A404E" }
                        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 5; radius: 1; color: (azHardwareXPad.touching || azHardwareXPad.fx1HardwareOn) ? "#E11D48" : "#4B1419" }

                        Rectangle {
                            visible: azHardwareXPad.isPaddleOnlyFx
                            z: 10
                            anchors.centerIn: parent
                            width: parent.width - 14
                            height: 20
                            radius: 3
                            color: "#D91C1406"
                            border.width: 1
                            border.color: "#F59E0B"
                            Text {
                                anchors.centerIn: parent
                                text: "USE FX" + azRightBeatFxPanel.selectedFxUnit + " PADDLE"
                                color: "#FBBF24"
                                font.pixelSize: 10
                                font.bold: true
                            }
                        }

                        Canvas {
                            id: ledCanvas
                            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                            anchors.leftMargin: 8; anchors.rightMargin: 8; anchors.topMargin: 8
                            height: 16
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                var dots = 28
                                var step = (width - 4) / (dots - 1)
                                var fNorm = (azHardwareXPad.fingerX >= 0 && azHardwareXPad.width > 0) ? (azHardwareXPad.fingerX / azHardwareXPad.width) : -1
                                for (var i = 0; i < dots; i++) {
                                    var dNorm = i / (dots - 1)
                                    var near = azHardwareXPad.touching && fNorm >= 0 && Math.abs(dNorm - fNorm) < 0.09
                                    ctx.fillStyle = near ? "#FFFFFF" : (azRightBeatFxPanel.depthMode ? "#F59E0B" : "#3B82F6")
                                    ctx.beginPath()
                                    ctx.arc(2 + i * step, 6, near ? 2.2 : 1.5, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent; preventStealing: true
                            onPressed: function(mouse) {
                                azHardwareXPad.touching = true
                                azHardwareXPad.fingerX = mouse.x
                                azRightBeatFxPanel.applyXPadTouch(mouse.x, width); if (azRightBeatFxPanel.tfx && (!azRightBeatFxPanel.fx1 || !azRightBeatFxPanel.fx1.enabled)) { azRightBeatFxPanel.tfx.xPos = Math.max(0, Math.min(0.9999, mouse.x / Math.max(1, width))); azRightBeatFxPanel.tfx.yPos = azRightBeatFxPanel.depthMode ? azRightBeatFxPanel.tfx.xPos : 0.75 }
                                var u = azRightBeatFxPanel.fx1
                                var alreadyOn = !!(u && u.enabled)
                                if (!alreadyOn) {
                                    azHardwareXPad.autoActivatedFx = true
                                    azHardwareXPad.setFxActive(true)
                                }
                            }
                            onPositionChanged: function(mouse) {
                                if (pressed) {
                                    azHardwareXPad.fingerX = mouse.x
                                    azRightBeatFxPanel.applyXPadTouch(mouse.x, width); if (azRightBeatFxPanel.tfx && (!azRightBeatFxPanel.fx1 || !azRightBeatFxPanel.fx1.enabled)) { azRightBeatFxPanel.tfx.xPos = Math.max(0, Math.min(0.9999, mouse.x / Math.max(1, width))); azRightBeatFxPanel.tfx.yPos = azRightBeatFxPanel.depthMode ? azRightBeatFxPanel.tfx.xPos : 0.75 }
                                }
                            }
                            onReleased: {
                                azHardwareXPad.touching = false
                                if (azHardwareXPad.autoActivatedFx) {
                                    azHardwareXPad.autoActivatedFx = false
                                    azHardwareXPad.setFxActive(false)
                                }
                            }
                            onCanceled: {
                                azHardwareXPad.touching = false
                                if (azHardwareXPad.autoActivatedFx) {
                                    azHardwareXPad.autoActivatedFx = false
                                    azHardwareXPad.setFxActive(false)
                                }
                            }
                        }
                    }
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            active: !!responsiveWaveform.padViewController
            visible: active && responsiveWaveform.padViewController.visible
            sourceComponent: DeckPads {
                id: bottomPads
                padsModel: responsiveWaveform.padViewController.bottomPadsIndexes(planckQuickView.screenLocation)
                decksSwapped: responsiveWaveform.scDecksSwapped
                Connections {
                    target: responsiveWaveform.padViewController
                    function onBottomPadsIndexesChanged() { bottomPads.padsModel = responsiveWaveform.padViewController.bottomPadsIndexes(planckQuickView.screenLocation) }
                }
            }
        }

        Loader {
            id: fxView
            Layout.fillWidth: true
            Layout.minimumHeight: 0
            Layout.maximumHeight: 0
            active: control.mainFXView && planckQuickView.isMainScreen
            visible: false
            sourceComponent: FxView {
                objectName: "ResponsiveUI_fxView"
                suppressPopups: responsiveWaveform.suppressFxPopups
            }
        }

        Decks {
            id: topDecks
            Layout.fillWidth: true
            decksSwapped: responsiveWaveform.scDecksSwapped
            deckViewsModel: responsiveWaveform.deckControl.topDeckViews(planckQuickView.screenLocation)
            isPortrait: PlanckGUI.views.isPortrait
            Connections {
                target: responsiveWaveform.deckControl
                function onDeckViewsChanged() { topDecks.deckViewsModel = responsiveWaveform.deckControl.topDeckViews(planckQuickView.screenLocation) }
            }
        }

        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 400
            active: PlanckGUI.views.isPortrait && responsiveWaveform.control.libraryView
            visible: active && responsiveWaveform.control.libraryView.visible
            sourceComponent: PerformanceLibrary {}
        }

        Decks {
            id: bottomDecks
            Layout.fillWidth: true
            decksSwapped: responsiveWaveform.scDecksSwapped
            deckViewsModel: responsiveWaveform.deckControl.bottomDeckViews(planckQuickView.screenLocation)
            isPortrait: PlanckGUI.views.isPortrait
            Connections {
                target: responsiveWaveform.deckControl
                function onDeckViewsChanged() { bottomDecks.deckViewsModel = responsiveWaveform.deckControl.bottomDeckViews(planckQuickView.screenLocation) }
            }
        }
    }

    background: Rectangle { color: "#000000" }

        // Selettore completo 1:1 collegato direttamente a fx1.effectsNames (tutti gli effetti reali del PRIME 4 G2)
        Rectangle {
            id: azBeatFxSelectorPopup
            visible: false
            z: 999
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.rightMargin: 170
            anchors.topMargin: 4
            anchors.bottomMargin: 4
            width: 240
            radius: 6
            color: "#14171D"
            border.width: 1.5
            border.color: "#00A8FF"

            readonly property var fx1Ref: azRightBeatFxPanel.fx1
            readonly property var nativeEffects: fx1Ref ? Array.from(fx1Ref.effectsNames) : []
readonly property var allEffects: nativeEffects.concat(azRightBeatFxPanel.azBeatFxPresets.map(function(p){return p.name}))

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 4

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    radius: 4
                    color: "#26292E"
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "SELECT BEAT FX (" + azFxListView.count + ")"
                        color: "#FFFFFF"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24; height: 22; radius: 3
                        color: closeFxSelMa.pressed ? "#374151" : "#181B20"
                        Text { anchors.centerIn: parent; text: "X"; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                        MouseArea { id: closeFxSelMa; anchors.fill: parent; onClicked: azBeatFxSelectorPopup.visible = false }
                    }
                }

                ListView {
                    id: azFxListView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    model: azBeatFxSelectorPopup.allEffects

                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        readonly property string cleanLabel: String(modelData)
                        readonly property bool isCurrent: cleanLabel.toUpperCase() === azRightBeatFxPanel.realFxName
                        width: azFxListView.width
                        height: 32
                        radius: 4
                        color: isCurrent ? "#007ACC" : (fxItemMa.pressed ? "#26292E" : (index % 2 === 0 ? "#0B0D11" : "#181B20"))
                        border.width: isCurrent ? 1 : 0
                        border.color: "#38BDF8"

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: cleanLabel.toUpperCase()
                            color: isCurrent ? "#FFFFFF" : "#E5E7EB"
                            font.pixelSize: 12
                            font.bold: isCurrent
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: fxItemMa
                            anchors.fill: parent
                            onClicked: {
                                var n = azBeatFxSelectorPopup.nativeEffects.length
if (index < n) { azRightBeatFxPanel.azSelectedPreset = null; if (azBeatFxSelectorPopup.fx1Ref) { azBeatFxSelectorPopup.fx1Ref.selectEffect(index); azBeatFxSelectorPopup.fx1Ref.abortSelecting() } }
else { var pr = azRightBeatFxPanel.azBeatFxPresets[index - n]; azRightBeatFxPanel.azSelectedPreset = pr; var idx = 0, list = azBeatFxSelectorPopup.nativeEffects; for (var k=0;k<pr.targets.length;k++){for(var i=0;i<list.length;i++)if(String(list[i]).toLowerCase().indexOf(pr.targets[k].toLowerCase())>=0){idx=i;break};if(idx>0)break}; azBeatFxSelectorPopup.fx1Ref.selectEffect(idx); azBeatFxSelectorPopup.fx1Ref.abortSelecting(); Qt.callLater(function(){azRightBeatFxPanel.azApplyPreset(pr)}) }
                                azBeatFxSelectorPopup.visible = false
                            }
                        }
                    }
                }
            }
        }

}
