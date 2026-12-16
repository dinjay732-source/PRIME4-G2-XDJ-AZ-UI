import QtQuick 2.15
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

import Planck 1.0
import Common
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0

RowLayout {
    id: djFx
    implicitHeight: 72
    spacing: 0

    property string indicator

    readonly property int scFxUnit: Config.audio.fx.sendEffectSlots > 0 ? (indicator === "2" ? 2 : 1) : 3
    readonly property var scFxController: root.scFxControllers[scFxUnit - 1] || null
    readonly property bool scMixFxOpen: Config.audio.fx.hasNHFx && typeof root !== "undefined" && !!root && !!root.scMixstreamFxOpen
    property int scMixFxTargetSlot: 0
    readonly property var scMixFxList: (typeof root !== "undefined" && root && root.scMixstreamFxAll && root.scMixstreamFxAll.length > 0)
        ? root.scMixstreamFxAll
        : ["Echo", "Echo Out", "Swell Verb", "Delay", "Flanger", "Phaser", "Hold Echo",
           "Ping Pong", "Recycler", "Roll", "Stutter Out", "Riser", "Pitch Down",
           "Scale Down", "Reverb", "LFO Verb", "Reverb Drop", "Reverse Verb",
           "Reverb Rise", "Flanger (-)", "Flex Gate", "BeatBreak", "LFO Filter",
           "Backspin", "Brake", "Crush"]
    readonly property var azBeatFxPresets: [{name:"Delay (AZ)",targets:["Delay","Echo"],rate:0.5,p1:0.45,p2:0.50,mod:""},{name:"Echo (AZ)",targets:["Echo","Delay"],rate:0.75,p1:0.55,p2:0.50,mod:""},{name:"Ping Pong (AZ)",targets:["Ping Pong","Delay","Echo"],rate:0.5,p1:0.52,p2:0.50,mod:""},{name:"Spiral (AZ)",targets:["Echo","Delay","Ping Pong"],rate:0.75,p1:0.88,p2:0.72,mod:"spiral"},{name:"Reverb (AZ)",targets:["Reverb","Hall Reverb","Arena Reverb"],rate:1.0,p1:0.68,p2:0.60,mod:""},{name:"Trans (AZ)",targets:["Auto Gate","Gate","Flex Gate","BeatBreak"],rate:0.125,p1:0.92,p2:0.50,mod:""},{name:"Filter (AZ)",targets:["LFO Filter","Filter","Auto Filter","Phaser"],rate:4.0,p1:0.62,p2:0.50,mod:""},{name:"Triplet Filter (AZ)",targets:["LFO Filter","Filter","Auto Filter","Phaser"],rate:0.75,p1:0.68,p2:0.50,mod:""},{name:"Flanger (AZ)",targets:["Flanger","Flanger (–)","Phaser"],rate:4.0,p1:0.72,p2:0.55,mod:""},{name:"Phaser (AZ)",targets:["Phaser","Flanger"],rate:4.0,p1:0.68,p2:0.50,mod:""},{name:"Roll (AZ)",targets:["Roll","BeatBreak","Delay"],rate:0.5,p1:0.75,p2:0.50,mod:""},{name:"Triplet Roll (AZ)",targets:["Roll","BeatBreak","Delay"],rate:0.75,p1:0.75,p2:0.50,mod:""},{name:"Helix (AZ)",targets:["Swell Verb","Reverse Verb","Reverb","Hall Reverb"],rate:1.0,p1:0.86,p2:0.78,mod:"helix"},{name:"Mobius (AZ)",targets:["Phaser","Flanger","Riser","Pitch Down"],rate:0.25,p1:0.88,p2:0.80,mod:"mobius"}]
    readonly property var rbPerfFxPresets: [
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
        {name:"Spiral Down (RB)",targets:["Echo","Delay"],rate:0.5,p1:0.90,p2:0.20,mod:"down_echo"}
    ]
    readonly property var azAllPresets: azAllPresets.concat(rbPerfFxPresets)
    property string azSelectedFxName: ""
    property string azActiveMod: ""
    property real azModPhase: 0.0
    function azResolveStockIndex(l,t){if(!l||!l.length)return 0;for(let k=0;k<t.length;k++){const w=t[k].toLowerCase();for(let i=0;i<l.length;i++)if(String(l[i]).toLowerCase()===w)return i}for(let k=0;k<t.length;k++){const w=t[k].toLowerCase();for(let i=0;i<l.length;i++)if(String(l[i]).toLowerCase().indexOf(w)>=0)return i}return 0}
    function azSetParamNorm(p,n){if(!p)return;const s=p.rangeStart!==undefined?p.rangeStart:0,e=p.rangeEnd!==undefined?p.rangeEnd:1;p.value=s+(e-s)*Math.max(0,Math.min(1,n))}
    function azApplyParams(ps,pr){if(!ps||!pr)return;try{if(ps.length>0&&ps[0]){const l=String(ps[0].label||"").toLowerCase();if(l.indexOf("beat")>=0||l.indexOf("rate")>=0||l.indexOf("time")>=0)ps[0].value=pr.rate;else azSetParamNorm(ps[0],pr.p1)}if(ps.length>1&&ps[1])azSetParamNorm(ps[1],pr.p1);if(ps.length>2&&ps[2])azSetParamNorm(ps[2],pr.p2)}catch(e){}}
    function azStepMod(ps){if(!ps||azActiveMod==="")return;azModPhase+=0.035;if(azActiveMod==="mobius"){const saw=azModPhase-Math.floor(azModPhase);if(ps.length>1&&ps[1])azSetParamNorm(ps[1],0.15+saw*0.80);if(ps.length>2&&ps[2])azSetParamNorm(ps[2],0.85)}else if(azActiveMod==="helix"){const r=Math.min(1,azModPhase*0.45);if(ps.length>1&&ps[1])azSetParamNorm(ps[1],0.65+r*0.32);if(ps.length>2&&ps[2])azSetParamNorm(ps[2],0.50+r*0.45)}else if(azActiveMod==="spiral"){const w=0.5+0.5*Math.sin(azModPhase*3.14159);if(ps.length>1&&ps[1])azSetParamNorm(ps[1],0.84+w*0.10);if(ps.length>2&&ps[2])azSetParamNorm(ps[2],0.40+w*0.45)}}
    Timer{interval:45;repeat:true;running:djFx.azActiveMod!==""&&djFx.djFxView&&djFx.djFxView.enabled;onRunningChanged:if(running)djFx.azModPhase=0;onTriggered:djFx.azStepMod(djFx.djFxView?djFx.djFxView.variantParameters:null)}
    readonly property var azBaseFxNames: scMixFxOpen ? scMixFxList : (scFxController ? scFxController.scFxNames : (djFxView ? Array.from(djFxView.effectsNames) : []))
    readonly property var scFxNames: scMixFxOpen ? scMixFxList : azBaseFxNames.concat(azAllPresets.map(p => p.name))
    readonly property int scFxIndex: scFxController ? scFxController.scFxIndex : -1
    readonly property int scFxSelected: scFxController ? scFxController.scFxSelected : -1
    readonly property bool scFxPopupOpen: scFxController ? scFxController.scFxPopupOpen : false
    function scFxRegister() {
        if (scFxController && djFxView) scFxController.djFxView = djFxView
        const scBoard = typeof root !== "undefined" && root && root.scBoard !== undefined ? String(root.scBoard || "") : (typeof Config !== "undefined" && Config && Config.device ? String(Config.device.name || "") : "")
        const cfgBoard = typeof Config !== "undefined" && Config && Config.device && Config.device.name !== undefined ? String(Config.device.name || "") : scBoard
        if (["NH08", "NH08S", "NH10"].indexOf(scBoard) >= 0 && ["NH08", "NH08S", "NH10"].indexOf(cfgBoard) >= 0 && typeof Config !== "undefined" && Config && Config.audio && Config.audio.fx && Config.audio.fx.hasNHFx && !Config.audio.fx.hasDJFx && !(Number(Config.audio.fx.sendEffectSlots) > 0) && !(Config.device && Config.device.hasDJFxContinuousKnobs) && typeof root !== "undefined" && root && root.scMixFxAmountEnabled && root.scSyncMixFxAmount) root.scSyncMixFxAmount()
    }
    onScFxControllerChanged: scFxRegister()
    onDjFxViewChanged: scFxRegister()
    Component.onCompleted: scFxRegister()
    function scToEngineFx(name) { return name === "Flanger (-)" ? "Flanger (\u2013)" : name }
    function scFromEngineFx(name) { return name === "Flanger (\u2013)" ? "Flanger (-)" : name }
    function scMixFxCurrentIndex() {
        const slotFx = (typeof root !== "undefined" && root && root.scMixstreamFx && root.scMixstreamFx[scMixFxTargetSlot]) ? String(root.scMixstreamFx[scMixFxTargetSlot]) : ""
        const curName = slotFx || scFromEngineFx(djFxView && djFxView.selectParameter ? String(djFxView.selectParameter.valueText || "") : "")
        const lo = curName.toLowerCase()
        for (let i = 0; i < scFxNames.length; i++) {
            if (String(scFxNames[i]).toLowerCase() === lo) return i
        }
        return 0
    }
    function scMixFxOpenPopup() {
        if (typeof root === "undefined" || !root) return
        let activeSlot = -1
        const pActive = Planck.getProperty("/GUI/Scripted/EngineXMixstreamFxActiveSlot")
        if (pActive && pActive.translator && pActive.translator.value > 0) {
            const decoded = Math.round(pActive.translator.value * 8.0) - 1
            if (decoded >= 0 && decoded < 4) activeSlot = decoded
        }
        let slot = activeSlot
        const slots = Array.isArray(root.scMixstreamFx) && root.scMixstreamFx.length === 4 ? root.scMixstreamFx : ["Echo", "Flanger", "Delay", "Phaser"]
        const cur = scFromEngineFx(djFxView && djFxView.selectParameter ? String(djFxView.selectParameter.valueText || "") : "").toLowerCase()
        if (cur && (slot < 0 || String(slots[slot]).toLowerCase() !== cur)) {
            for (let i = 0; i < slots.length; i++) {
                if (String(slots[i]).toLowerCase() === cur) { slot = i; break }
            }
        }
        scMixFxTargetSlot = slot >= 0 && slot < 4 ? slot : 0
        root.scMixstreamFxOpen = true
    }
    Component {
        id: scMixFxSlotBarComp
        Item {
            height: 68
            RowLayout {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: 12
                }
                width: Math.min(parent.width - 32, 860)
                height: 48
                spacing: 12
                Repeater {
                    model: 4
                    Button {
                        objectName: "EngineX_MixstreamFxSlotBtn_" + (index + 1)
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        readonly property bool selected: djFx.scMixFxTargetSlot === index
                        readonly property string fxLabel: (typeof root !== "undefined" && root && root.scMixstreamFx && root.scMixstreamFx[index]) ? root.scMixstreamFx[index] : ""
                        background: Rectangle {
                            radius: 12
                            color: parent.selected ? Style.active01Color : (parent.down ? Style.surface03Color : Style.surface02Color)
                            border.width: 2
                            border.color: parent.selected ? Style.active01Color : Style.surface03Color
                        }
                        contentItem: Text {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            font: Style.fontH2
                            color: parent.selected ? Style.surface01Color : Style.font02Color
                            text: (typeof root !== "undefined" && root.scT ? root.scT("Slot %1") : "Slot %1").arg(index + 1) + ": " + parent.fxLabel
                        }
                        onClicked: djFx.scMixFxTargetSlot = index
                    }
                }
            }
        }
    }
    function scFxAccept(index) {
        if (scMixFxOpen) {
            const fxName = (index >= 0 && index < scFxNames.length) ? scFxNames[index] : ""
            if (fxName) {
                const engineFx = scToEngineFx(fxName)
                for (let ch = 1; ch <= 2; ch++) {
                    const p = Planck.getProperty("/Engine/Mixer/Channel" + ch + "/DJFx/Type")
                    if (p && p.translator) p.translator.string = engineFx
                }
                const pSlot = Planck.getProperty("/GUI/Scripted/EngineXMixstreamFxActiveSlot")
                if (pSlot && pSlot.translator) pSlot.translator.value = (scMixFxTargetSlot + 1) / 8.0
                if (typeof root !== "undefined" && root && root.scCall) {
                    root.scCall("mixstreamFx" + (scMixFxTargetSlot + 1) + "=" + encodeURIComponent(fxName))
                }
            }
            if (typeof root !== "undefined" && root) root.scMixstreamFxOpen = false
            return
        }
        if (!scMixFxOpen && index >= azBaseFxNames.length) { const preset = azAllPresets[index - azBaseFxNames.length]; if (preset && djFxView) { const sIdx = azResolveStockIndex(Array.from(djFxView.effectsNames), preset.targets); azSelectedFxName = preset.name; azActiveMod = preset.mod || ""; azModPhase = 0; if (scFxController && scFxController.scFxEnabled) scFxController.scFxAccept(sIdx); else djFxView.selectEffect(sIdx); azApplyParams(djFxView.variantParameters, preset); djFxView.abortSelecting() } return }
        azSelectedFxName = ""; azActiveMod = ""
        if (scFxController && scFxController.scFxEnabled) scFxController.scFxAccept(index)
        else if (djFxView) djFxView.selectEffect(index)
    }
    function scFxAbort() {
        if (scMixFxOpen) {
            if (typeof root !== "undefined" && root) root.scMixstreamFxOpen = false
            return
        }
        if (scFxController) {
            scFxController.scFxStopAutoCommit()
            scFxController.scFxBrowsing = false
            scFxController.scFxTurnAccum = 0
            scFxController.scFxTurnDir = 0
            scFxController.scFxIndex = scFxController.scFxSelected
            scFxController.scFxPublishIndex()
        }
        if (djFxView) djFxView.abortSelecting()
    }

    required property EmbeddedDJFxViewInterface djFxView
    required property bool suppressPopups
    onSuppressPopupsChanged: { if (suppressPopups && djFx.scFxController) djFx.scFxController.scFxStopAutoCommit(); djFxView && djFxView.onSuppressPopups(suppressPopups) }

    property bool viewEnabled: Planck.getProperty("/GUI/FxViewEnabled").translator.state

    readonly property bool playerViewVisible: Planck.getProperty("/GUI/ShowBrowseView").translator.state === false

    Item {
        id: scFxAssign
        objectName: `DJFx${djFx.indicator}_Assign`
        readonly property var scTargets: ({
            "JP20": ["Channel1", "Channel2", "Main"],
            "JP21": ["Channel1", "Channel2", "Channel3", "Channel4", "Main"],
            "JP24": ["Channel1", "Channel2", "Channel3", "Channel4", "Main"]
        })[Config.device.name] || []
        readonly property var scProps: scTargets.map(t => Planck.getProperty(`/Engine/Mixer/${t}/DJFx/Assigned`))
        readonly property var scAssigned: {
            const out = []
            for (let i = 0; i < scProps.length; i++) {
                const p = scProps[i]
                if (p && p.translator && p.translator.state) out.push(scTargets[i])
            }
            return out
        }
        readonly property string scLabel: scAssigned.length === 0 ? "–" : scAssigned.map(t => t === "Main"
            ? (typeof root !== "undefined" && root.scT ? root.scT("Main") : "Main")
            : t.slice(7)).join(" ")
        visible: scTargets.length > 0
        Layout.minimumWidth: visible ? 72 : 0
        Layout.maximumWidth: visible ? 72 : 0
        Layout.fillHeight: true
        Layout.leftMargin: visible ? 12 : 0
        Layout.topMargin: 10
        Layout.bottomMargin: 10
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: 4
            border.width: 2
            border.color: scFxAssign.scAssigned.length > 0 ? Style.font02Color : Style.disabled01Color
        }
        Column {
            anchors.centerIn: parent
            width: parent.width - 8
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "FX"
                color: Style.disabled01Color
                font: Style.mainFont(12, Font.Normal, Font.AllUppercase)
            }
            Text {
                objectName: `DJFx${djFx.indicator}_Assign_Target`
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 10
                text: scFxAssign.scLabel
                color: scFxAssign.scAssigned.length > 0 ? Style.font02Color : Style.disabled01Color
                font: Style.mainFont(22, Font.Bold, Font.AllUppercase)
            }
        }
    }

    Button {
        Layout.minimumWidth: 160
        Layout.maximumWidth: 160
        Layout.fillHeight: true
        Layout.leftMargin: 12
        Layout.rightMargin: 12
        Layout.topMargin: 10
        Layout.bottomMargin: 10

        enabled: (djFxView && djFxView.selectParameter && djFxView.selectParameter.isTouchable) || Config.audio.fx.hasNHFx

        contentItem: DJFxTextParameter {
            objectName: `DJFx${djFx.indicator}_Name_Parameter`
            effectActive: djFxView && djFxView.enabled
            parameter: djFxView ? djFxView.selectParameter : null
            text: djFx.azSelectedFxName !== "" ? djFx.azSelectedFxName : (djFx.scFxSelected >= 0 ? djFx.scFxNames[djFx.scFxSelected].replace(" (PX)", "") : (parameter ? parameter.valueText : ""))

            DJFxSelectCarousel {
                objectName: `DJFx${djFx.indicator}_Select_Carousel`
                title: djFx.scMixFxOpen ? (typeof root !== "undefined" && root.scT ? root.scT("Beat FX") : "Beat FX") : ""
                bottomContentItem: djFx.scMixFxOpen ? scMixFxSlotBarComp : null
                model: djFx.scFxNames
                index: djFx.scMixFxOpen ? djFx.scMixFxCurrentIndex() : (djFx.scFxIndex >= 0 ? djFx.scFxIndex : (djFxView ? djFxView.selectionIndex : 0))
                readonly property int scCommittedIndex: djFx.scFxSelected >= 0 ? djFx.scFxSelected : (djFxView ? djFxView.selectionIndex : 0)
                onScCommittedIndexChanged: if (!djFx.scMixFxOpen && visible) current = scCommittedIndex
                onIndexChanged: if (djFx.scMixFxOpen && visible) current = index
                onAccepted: result => djFx.scFxAccept(result)
                onRejected: djFx.scFxAbort()
                visible: (Config.device.hasSideScreens || playerViewVisible) &&
                    ((djFxView && djFxView.selectionPopoutVisible) || djFx.scFxPopupOpen || djFx.scMixFxOpen) &&
                    !djFx.suppressPopups
                onVisibleChanged: {
                    current = index // Explicitly breaking the binding, so it's not following
                    if (djFxView && !djFx.scMixFxOpen) djFxView.isSelecting = visible
                }
            }
        }
        onClicked: { if (Config.audio.fx.hasNHFx) djFx.scMixFxOpenPopup(); else if (djFxView) djFxView.selecting() }
    }

    FxParameters {
        Layout.fillHeight: true
        model: djFxView ? djFxView.variantParameters : 0
        focused: djFxView.enabled
        indicator: djFx.indicator
    }
}
