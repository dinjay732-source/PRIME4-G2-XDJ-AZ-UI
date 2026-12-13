import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Embedded
import EngineOS.UI.CompositeControls
import EngineOS.UI.Style
import Planck

Control {
    id: waveform

    objectName: "Waveform"

    implicitHeight: 100
    implicitWidth: 300

    required property int deckIndex
    required property bool activeDeck
    required property int waveformOrientation
    required property string deckLabel
    required property real playheadPosition
    required property bool silentCueActive
    property int waveformMaxHeight: 500
    property bool isPortrait: false
    property color backgroundColor: "#000000"

    contentItem: Item {
        Item {
            anchors.fill: parent
            visible: waveform.waveformOrientation === Qt.Horizontal

            readonly property bool overviewAtTopSide: waveform.deckIndex === 1 || waveform.deckIndex === 3

            Loader {
                id: horizontalOverviewLoader
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.overviewAtTopSide ? parent.top : undefined
                anchors.bottom: !parent.overviewAtTopSide ? parent.bottom : undefined
                height: 48

                active: waveform.isPortrait
                visible: active
                sourceComponent: WaveformOverviewRotatable {
                    deckIndex: waveform.deckIndex
                    isActiveDeck: waveform.activeDeck
                    invisibleActiveAreaWidthAtBeginning: 8
                    invisibleActiveAreaWidthAtEnd: 8
                    rotate: false
                }
            }

            Rectangle {
                id: azWaveSidebar
                x: 0; y: 0; width: 136; height: parent.height
                color: "#161920"; border.color: "#262C36"; border.width: 1; z: 20
                readonly property var dv: (typeof PlanckGUI !== "undefined" && PlanckGUI.views && PlanckGUI.views.performanceViewController && PlanckGUI.views.performanceViewController.deckController) ? PlanckGUI.views.performanceViewController.deckController.deckViews[waveform.deckIndex - 1] : null
                readonly property var dd: dv ? dv.deckData : null
                readonly property var scHead: (typeof root !== "undefined" && root && root.scShadowHeadOf) ? root.scShadowHeadOf(waveform.deckIndex) : null
                readonly property bool loaded: dd ? dd.songLoaded : false
                readonly property string curSongName: (dv && dv.artistSongView) ? String(dv.artistSongView.songName || "") : ""
                property string savedSource: "USB"

                function detectSourceNow() {
                    if (!loaded) return "---"
                    const art = (dv && dv.artistSongView && dv.artistSongView.albumArtPath) ? String(dv.artistSongView.albumArtPath) : ""
                    const scScope = (typeof root !== "undefined" && root && root.scScope) ? String(root.scScope || "").toUpperCase() : ""
                    const selProv = (Planck.librarianController && Planck.librarianController.streamingInterfaceController) ? String(Planck.librarianController.streamingInterfaceController.selectedProviderName || "").toUpperCase() : ""
                    const colStr = (Planck.getProperty("/Client/Librarian/Collections") && Planck.getProperty("/Client/Librarian/Collections").translator) ? String(Planck.getProperty("/Client/Librarian/Collections").translator.string || "") : ""
                    const pDev = Planck.getProperty("/Client/Librarian/DevicesController/CurrentDeviceType")
                    const devType = (pDev && pDev.translator && pDev.translator.string) ? String(pDev.translator.string).toUpperCase() : ""

                    const isStreamTrack = (art === "" || art.indexOf("image://streaming/") === 0 || colStr.indexOf("Streaming") >= 0)
                    if (isStreamTrack) {
                        if (scScope !== "") return scScope
                        if (selProv !== "") return selProv
                        return "STREAM"
                    }
                    if (devType.indexOf("USB") >= 0) return "USB"
                    if (devType.indexOf("SD") >= 0) return "SD"
                    if (devType.indexOf("INTERNAL") >= 0 || devType.indexOf("SSD") >= 0 || devType.indexOf("SATA") >= 0) return "SSD"
                    return "USB"
                }

                onCurSongNameChanged: { if (loaded && curSongName !== "") savedSource = detectSourceNow() }
                onLoadedChanged: { if (loaded) savedSource = detectSourceNow() }
                Component.onCompleted: { if (loaded) savedSource = detectSourceNow() }

                property bool keyMenuOpen: false
                readonly property bool isFourDeckWaveView: waveform.height > 0 && waveform.height < 132
                readonly property string liveSource: !loaded ? "---" : savedSource
                readonly property var pKeyOffset: Planck.getProperty("/Engine/Deck" + waveform.deckIndex + "/Track/KeyOffset")
                readonly property int keyOffset: (pKeyOffset && pKeyOffset.translator && pKeyOffset.translator.unnormalized !== undefined) ? Math.round(pKeyOffset.translator.unnormalized) : 0
                readonly property var keyVm: (dv && dv.keyEditor && dv.keyEditor.getViewModel) ? dv.keyEditor.getViewModel() : null
                readonly property string baseKey: !loaded ? "---" : ((keyVm && keyVm.currentKey && String(keyVm.currentKey) !== "") ? String(keyVm.currentKey) : ((scHead && scHead.keyName && scHead.keyName !== "-") ? String(scHead.keyName) : "---"))
                readonly property string keyLabel: (!loaded || baseKey === "---" || baseKey === "-") ? "---" : (keyOffset !== 0 ? (baseKey + (keyOffset > 0 ? " +" : " ") + keyOffset) : baseKey)
                function shiftKeyBy(delta) {
                    if (!loaded) return;
                    const d = waveform.deckIndex;
                    const pLock = Planck.getProperty("/Engine/Deck" + d + "/Track/KeyLock");
                    if (pLock && pLock.translator && !pLock.translator.state) {
                        pLock.translator.state = true;
                    }
                    const propPath = delta > 0
                        ? ("/Engine/Deck" + d + "/Track/IncrementKey")
                        : ("/Engine/Deck" + d + "/Track/DecrementKey");
                    const pStep = Planck.getProperty(propPath);
                    if (pStep && pStep.translator) {
                        pStep.translator.state = true;
                    }
                }
                function resetKeyShift() {
                    if (!loaded) return;
                    const d = waveform.deckIndex;
                    const pRst = Planck.getProperty("/Engine/Deck" + d + "/Track/ResetKey");
                    if (pRst && pRst.translator) {
                        pRst.translator.state = true;
                        return;
                    }
                    const cur = keyOffset;
                    const steps = Math.min(12, Math.abs(cur));
                    for (var i = 0; i < steps; i++) {
                        shiftKeyBy(cur > 0 ? -1 : 1);
                    }
                }
                readonly property var pJumpLen: Planck.getProperty("/Engine/Deck" + waveform.deckIndex + "/Track/BeatJumpLength")
                readonly property var pJumpSize: Planck.getProperty("/Engine/Deck" + waveform.deckIndex + "/BeatJumpSize")
                readonly property var pDefJump: Planck.getProperty("/Client/Preferences/Profile/Application/DefaultBeatJumpSize")
                function fmtJump(v) { if (!v || isNaN(v) || v <= 0) return ""; if (v >= 1) return String(Math.round(v)); const d = Math.round(1.0 / v); return d > 1 ? ("1/" + d) : String(v); }
                readonly property string beatJumpVal: {
                    if (dv && dv.beatJumpView && dv.beatJumpView.beatJumpLabel && String(dv.beatJumpView.beatJumpLabel) !== "") return String(dv.beatJumpView.beatJumpLabel)
                    if (pJumpLen && pJumpLen.translator && pJumpLen.translator.value > 0) return fmtJump(pJumpLen.translator.value)
                    if (pJumpSize && pJumpSize.translator && pJumpSize.translator.value > 0) return fmtJump(pJumpSize.translator.value)
                    if (pDefJump && pDefJump.translator && pDefJump.translator.value > 0) return fmtJump(pDefJump.translator.value)
                    return "16"
                }
                readonly property var pMasterQ: Planck.getProperty("/Engine/Master/QuantizeEnabled")
                readonly property var pQuantGrid: Planck.getProperty("/Client/Preferences/Profile/Application/QuantizeToGrid")
                readonly property string quantGridStr: (pQuantGrid && pQuantGrid.translator && pQuantGrid.translator.string) ? String(pQuantGrid.translator.string) : ""
                readonly property int quantGridIdx: (pQuantGrid && pQuantGrid.translator && pQuantGrid.translator.index !== undefined) ? Number(pQuantGrid.translator.index) : 1
                readonly property bool masterQEnabled: (pMasterQ && pMasterQ.translator && pMasterQ.translator.state !== undefined) ? !!pMasterQ.translator.state : true
                readonly property bool quantizeOn: masterQEnabled && quantGridIdx > 0 && quantGridStr.toUpperCase() !== "OFF"
                readonly property string quantizeLabel: {
                    if (!quantizeOn) return "OFF"
                    var s = quantGridStr.replace(/Beats?/gi, "").trim()
                    return s !== "" ? s : "1"
                }

                Rectangle {
                    visible: azWaveSidebar.keyMenuOpen && azWaveSidebar.loaded
                    x: azWaveSidebar.isFourDeckWaveView ? 164 : 138; y: Math.max(4, Math.min(parent.height - 48, keyRowBox.y + (keyRowBox.height - 44) / 2))
                    width: 244; height: 44; radius: 6; color: "#151922"; border.color: "#00C3E3"; border.width: 1.5; z: 40
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 4; spacing: 4
                        Rectangle { Layout.preferredWidth: 42; Layout.fillHeight: true; radius: 4; color: mDn.pressed ? "#0078D7" : "#242A36"; Text { anchors.centerIn: parent; text: "-1"; color: "#FFF"; font.pixelSize: 14; font.bold: true } MouseArea { id: mDn; anchors.fill: parent; onClicked: azWaveSidebar.shiftKeyBy(-1) } }
                        Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; radius: 4; color: "#0D1016"; Text { anchors.centerIn: parent; text: azWaveSidebar.keyLabel; color: azWaveSidebar.keyOffset !== 0 ? "#00C3E3" : "#FFF"; font.pixelSize: 14; font.bold: true } }
                        Rectangle { Layout.preferredWidth: 42; Layout.fillHeight: true; radius: 4; color: mUp.pressed ? "#0078D7" : "#242A36"; Text { anchors.centerIn: parent; text: "+1"; color: "#FFF"; font.pixelSize: 14; font.bold: true } MouseArea { id: mUp; anchors.fill: parent; onClicked: azWaveSidebar.shiftKeyBy(1) } }
                        Rectangle { Layout.preferredWidth: 44; Layout.fillHeight: true; radius: 4; color: mRs.pressed ? "#0078D7" : "#242A36"; Text { anchors.centerIn: parent; text: "RST"; color: azWaveSidebar.keyOffset !== 0 ? "#FF9800" : "#94A3B8"; font.pixelSize: 11; font.bold: true } MouseArea { id: mRs; anchors.fill: parent; onClicked: azWaveSidebar.resetKeyShift() } }
                        Rectangle { Layout.preferredWidth: 28; Layout.fillHeight: true; radius: 4; color: mCl.pressed ? "#334155" : "#1E2430"; Text { anchors.centerIn: parent; text: "✕"; color: "#CBD5E1"; font.pixelSize: 12; font.bold: true } MouseArea { id: mCl; anchors.fill: parent; onClicked: azWaveSidebar.keyMenuOpen = false } }
                    }
                }
                ColumnLayout {
                    anchors.fill: parent; spacing: 0
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 23
                        z: 30
                        color: waveform.activeDeck ? "#0078D7" : "#4A505C"
                        Text {
                            x: 7
                            anchors.verticalCenter: parent.verticalCenter
                            text: "DECK " + waveform.deckIndex
                            color: waveform.activeDeck ? "#FFFFFF" : "#0B0E14"
                            font.family: Style.fontH3.family
                            font.pixelSize: 12
                            font.bold: true
                        }
                        Item {
                            id: ejectBtn
                            readonly property var pNeedleLock: Planck.getProperty("/Client/Preferences/Profile/Application/NeedleLock")
                            readonly property bool needleLockOn: !!(pNeedleLock && pNeedleLock.translator && pNeedleLock.translator.state)
                            readonly property var pPlayState: Planck.getProperty("/Engine/Deck" + waveform.deckIndex + "/PlayState")
                            readonly property var pPlay: Planck.getProperty("/Engine/Deck" + waveform.deckIndex + "/Play")
                            readonly property bool isDeckPlaying: !!(
                                (pPlayState && pPlayState.translator && pPlayState.translator.state) ||
                                (pPlay && pPlay.translator && pPlay.translator.state)
                            )
                            readonly property bool ejectLocked: needleLockOn && isDeckPlaying

                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: 30

                            Rectangle {
                                anchors.right: parent.right
                                anchors.rightMargin: 5
                                anchors.verticalCenter: parent.verticalCenter
                                width: 19
                                height: 19
                                radius: 9.5
                                color: ejectBtn.ejectLocked ? "#101318" : (ejectMa.pressed ? "#334155" : "#161920")
                                border.color: (!azWaveSidebar.loaded || ejectBtn.ejectLocked) ? "#475569" : "#FFFFFF"
                                border.width: 1.2
                                opacity: ejectBtn.ejectLocked ? 0.5 : 1.0
                                Text {
                                    anchors.centerIn: parent
                                    anchors.verticalCenterOffset: -0.5
                                    text: "⏏"
                                    color: (!azWaveSidebar.loaded || ejectBtn.ejectLocked) ? "#475569" : "#FFFFFF"
                                    font.pixelSize: 11
                                }
                            }
                            Timer {
                                id: unloadResetTimer
                                interval: 60; repeat: false
                                onTriggered: {
                                    const d = waveform.deckIndex;
                                    const u1 = Planck.getProperty("/Engine/Deck" + d + "/Unload");
                                    const u2 = Planck.getProperty("/Engine/Deck" + d + "/Track/Unload");
                                    if (u1 && u1.translator) u1.translator.state = false;
                                    if (u2 && u2.translator) u2.translator.state = false;
                                }
                            }
                            MouseArea {
                                id: ejectMa
                                anchors.fill: parent
                                enabled: azWaveSidebar.loaded
                                onClicked: {
                                    if (ejectBtn.ejectLocked) {
                                        needleLockToast.visible = true;
                                        needleLockToastTimer.restart();
                                        return;
                                    }
                                    const d = waveform.deckIndex;
                                    const pPlay = Planck.getProperty("/Engine/Deck" + d + "/Play");
                                    if (pPlay && pPlay.translator && pPlay.translator.state) pPlay.translator.state = false;
                                    const pUnSync = Planck.getProperty("/Engine/Deck" + d + "/UnSync");
                                    if (pUnSync && pUnSync.translator) pUnSync.translator.state = true;
                                    const u1 = Planck.getProperty("/Engine/Deck" + d + "/Unload");
                                    const u2 = Planck.getProperty("/Engine/Deck" + d + "/Track/Unload");
                                    if (u1 && u1.translator) u1.translator.state = true;
                                    if (u2 && u2.translator) u2.translator.state = true;
                                    unloadResetTimer.start();
                                }
                            }
                        }
                    }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: "transparent"; Row { x: 7; anchors.verticalCenter: parent.verticalCenter; spacing: 6; Rectangle { width: 14; height: 15; radius: 2; color: "#CBD5E1"; anchors.verticalCenter: parent.verticalCenter; Text { anchors.centerIn: parent; text: (azWaveSidebar.liveSource === "USB" || azWaveSidebar.liveSource === "SD" || azWaveSidebar.liveSource === "SSD") ? "U" : "S"; color: "#0B0E14"; font.pixelSize: 9; font.bold: true } } Text { anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.liveSource; color: "#E2E8F0"; font.family: Style.fontH3.family; font.pixelSize: 14; elide: Text.ElideRight; width: 102 } } Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#262C36" } }
                    Rectangle { id: keyRowBox; Layout.fillWidth: true; Layout.fillHeight: true; color: (keyMa.pressed || azWaveSidebar.keyMenuOpen) ? "#232834" : "transparent"; Text { x: 7; anchors.verticalCenter: parent.verticalCenter; text: "KEY"; color: "#8C93A0"; font.family: Style.fontH3.family; font.pixelSize: 10; font.bold: true } Text { x: 42; anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.keyLabel; color: azWaveSidebar.keyOffset !== 0 ? "#00C3E3" : "#FFFFFF"; font.family: Style.fontH3.family; font.pixelSize: 14; font.bold: true; width: 66; elide: Text.ElideRight } Rectangle {
    anchors.right: parent.right
    anchors.rightMargin: 6
    anchors.verticalCenter: parent.verticalCenter
    width: 16
    height: 16
    radius: 8
    color: azWaveSidebar.keyMenuOpen ? "#0078D7" : "transparent"
    border.color: azWaveSidebar.keyMenuOpen ? "#FFFFFF" : "#CBD5E1"
    border.width: 1
    Canvas {
        anchors.centerIn: parent
        width: 7
        height: 8
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.fillStyle = "#FFFFFF";
            ctx.beginPath();
            ctx.moveTo(1, 0.5);
            ctx.lineTo(6.5, 4);
            ctx.lineTo(1, 7.5);
            ctx.closePath();
            ctx.fill();
        }
    }
} Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#262C36" } MouseArea { id: keyMa; anchors.fill: parent; onClicked: { if (azWaveSidebar.loaded) azWaveSidebar.keyMenuOpen = !azWaveSidebar.keyMenuOpen } } }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: jumpMa.pressed ? "#232834" : "transparent"; Column { x: 7; anchors.verticalCenter: parent.verticalCenter; spacing: -2; Text { text: "BEAT"; color: "#8C93A0"; font.family: Style.fontH3.family; font.pixelSize: 9; font.bold: true } Text { text: "JUMP"; color: "#8C93A0"; font.family: Style.fontH3.family; font.pixelSize: 9; font.bold: true } } Text { x: 42; anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.beatJumpVal; color: "#FFFFFF"; font.family: Style.fontH3.family; font.pixelSize: 15; font.bold: true } Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#262C36" } MouseArea { id: jumpMa; anchors.fill: parent; onClicked: { if (azWaveSidebar.dv && azWaveSidebar.dv.beatJumpView && azWaveSidebar.dv.beatJumpView.onBeatJumpClicked) { azWaveSidebar.dv.beatJumpView.onBeatJumpClicked(); return; } const steps = [1, 2, 4, 8, 16, 32, 64, 0.5, 0.25]; var cur = (azWaveSidebar.pJumpLen && azWaveSidebar.pJumpLen.translator && azWaveSidebar.pJumpLen.translator.value > 0) ? azWaveSidebar.pJumpLen.translator.value : 16; var idx = 4; for (var i = 0; i < steps.length; i++) if (Math.abs(steps[i] - cur) < 0.01) { idx = i; break; } const nxt = steps[(idx + 1) % steps.length]; if (azWaveSidebar.pJumpLen && azWaveSidebar.pJumpLen.translator) azWaveSidebar.pJumpLen.translator.value = nxt; if (azWaveSidebar.pJumpSize && azWaveSidebar.pJumpSize.translator) azWaveSidebar.pJumpSize.translator.value = nxt; } } }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: qMa.pressed ? "#232834" : "transparent"; Text { x: 7; anchors.verticalCenter: parent.verticalCenter; text: "Q"; color: azWaveSidebar.quantizeOn ? "#FF3B30" : "#64748B"; font.family: Style.fontH3.family; font.pixelSize: 14; font.bold: true } Text { x: 42; anchors.verticalCenter: parent.verticalCenter; text: azWaveSidebar.quantizeLabel; color: azWaveSidebar.quantizeOn ? "#FF3B30" : "#64748B"; font.family: Style.fontH3.family; font.pixelSize: 14; font.bold: true } MouseArea { id: qMa; anchors.fill: parent; onClicked: {
                        var pg = azWaveSidebar.pQuantGrid && azWaveSidebar.pQuantGrid.translator ? azWaveSidebar.pQuantGrid.translator : null;
                        var pm = azWaveSidebar.pMasterQ && azWaveSidebar.pMasterQ.translator ? azWaveSidebar.pMasterQ.translator : null;
                        if (pg && pg.entries && pg.entries.length > 0) {
                            var nextIdx = (Number(pg.index) + 1) % pg.entries.length;
                            pg.index = nextIdx;
                            if (pm) pm.state = (nextIdx > 0);
                        } else if (pm) {
                            pm.state = !azWaveSidebar.quantizeOn;
                        }
                    } } }
                }
            }

            // Badge verticale numero Deck (1, 2, 3, 4) attaccato a destra della sidebar SOLO nella vista a 4 deck e 4 waveforms
            Rectangle {
                id: azVerticalDeckNumBadge
                visible: azWaveSidebar.isFourDeckWaveView
                x: 136
                y: 0
                width: 26
                height: parent.height
                z: 20
                color: waveform.activeDeck ? "#0078D7" : "#242934"
                border.color: waveform.activeDeck ? "#2B95EB" : "#343B48"
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: String(waveform.deckIndex)
                    color: waveform.activeDeck ? "#FFFFFF" : "#CBD5E1"
                    font.family: Style.fontH3.family
                    font.pixelSize: 16
                    font.bold: true
                }
            }

            // Avviso visivo quando si preme Eject con Needle Lock attivo (sempre in primo piano z: 999)
            Rectangle {
                id: needleLockToast
                visible: false
                z: 999
                x: 8
                y: 26
                width: 248
                height: 36
                radius: 6
                color: "#F214171F"
                border.color: "#FF3B30"
                border.width: 1.5

                Timer {
                    id: needleLockToastTimer
                    interval: 2500
                    repeat: false
                    onTriggered: needleLockToast.visible = false
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 8
                    Rectangle {
                        width: 18; height: 18; radius: 9
                        color: "#FF3B30"
                        anchors.verticalCenter: parent.verticalCenter
                        Text { anchors.centerIn: parent; text: "!"; color: "#FFFFFF"; font.pixelSize: 12; font.bold: true }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "NEEDLE LOCK ACTIVE"
                        color: "#FFFFFF"
                        font.family: Style.fontH3.family
                        font.pixelSize: 13
                        font.bold: true
                    }
                }
            }

            RotateableSlipWaveformLabeled {
                id: horizontalWaveform
                anchors.left: parent.left
                anchors.leftMargin: azVerticalDeckNumBadge.visible ? 163 : 138
                anchors.right: parent.right
                anchors.top: horizontalOverviewLoader.visible && parent.overviewAtTopSide
                    ? horizontalOverviewLoader.bottom
                    : parent.top
                anchors.bottom: horizontalOverviewLoader.visible && !parent.overviewAtTopSide
                    ? horizontalOverviewLoader.top
                    : parent.bottom
                anchors.topMargin: horizontalOverviewLoader.visible && parent.overviewAtTopSide ? 8 : 0
                anchors.bottomMargin: horizontalOverviewLoader.visible && !parent.overviewAtTopSide ? 8 : 0

                waveformHeight: height
                deckIndex: waveform.deckIndex
                isActiveDeck: waveform.activeDeck
                rotate: false
                zeroPosition: waveform.playheadPosition
                margins: 0
                beatLineColor: Style.icon01Color
                beatColor: Style.gridlinesColor
                beatGridOffset: 0
                waveformHeightScaleFactor: height < waveform.waveformMaxHeight ? 1 : waveformMaxHeight / height
                showIndicator: false
                silentCueActive: waveform.silentCueActive
            }
        }

        Item {
            anchors.fill: parent
            visible: waveform.waveformOrientation === Qt.Vertical

            RowLayout {
                id: verticalWaveformLayout
                objectName: "VerticalWaveformLayout"

                anchors.fill: parent
                spacing: 16
                visible: !deckCover.visible

                readonly property bool overviewAtRightSide: waveform.deckIndex === 1 || waveform.deckIndex === 3
                layoutDirection: overviewAtRightSide ? Qt.LeftToRight : Qt.RightToLeft

                Loader {
                    id: waveformOverviewVerticalLoader

                    Layout.fillHeight: true
                    Layout.minimumWidth: 64
                    Layout.maximumWidth: 64

                    active: waveform.isPortrait
                    visible: active
                    sourceComponent: WaveformOverviewRotatable {
                        deckIndex: waveform.deckIndex
                        isActiveDeck: waveform.activeDeck
                        invisibleActiveAreaWidthAtBeginning: 8
                        invisibleActiveAreaWidthAtEnd: 8
                    }

                    transform: Scale {
                        origin.x: waveformOverviewVerticalLoader.width / 2
                        xScale: verticalWaveformLayout.overviewAtRightSide ? 1 : -1
                    }
                }

                RotateableSlipWaveform {
                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    enabled: true
                    waveformHeight: width
                    deckIndex: waveform.deckIndex
                    isActiveDeck: waveform.activeDeck
                    showIndicator: false
                    beatLineColor: Style.icon01Color
                    beatColor: Style.gridlinesColor
                    beatGridOffset: 0
                    waveformHeightScaleFactor: width < waveform.waveformMaxHeight ? 1 : waveformMaxHeight / width
                    zeroPosition: waveform.playheadPosition
                    silentCueActive: waveform.silentCueActive
                }
            }

            Rectangle {
                id: deckCover
                anchors.fill: parent
                color: Style.surface01Color
                visible: lockedDeckHint.active && !(typeof root !== "undefined" && root && root.scShadowVisible && root.scShadowVisible(waveform.deckIndex))

                ColoredDeckLabel {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 24
                    deckIndex: waveform.deckIndex
                    fill: true
                    visible: !waveform.isPortrait
                }

                Item {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 80

                    LockedDeckHint {
                        id: lockedDeckHint
                        deckIndex: waveform.deckIndex
                    }
                }
            }
        }
    }

    background: Rectangle {
        color: Style.surface01Color
    }
}
