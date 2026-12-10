import QtQuick 2.15
import Embedded as EngineXEmbedded
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.15

import Embedded
import EngineOS.UI.CompositeControls 1.0
import EngineOS.UI.Style 1.0

import Planck 1.0

RowLayout {
    id: deckPerformanceDataContent

    spacing: 0

    required property PerformanceViewDeckInterface deckView
    readonly property PerformanceViewDeckDataInterface deckData: deckView.deckData
    readonly property bool isRemoteDeck: PlanckGUI.views.performanceViewController.deckController.isRemoteDeck[
        deckPerformanceDataContent.deckData.deckIndex - 1
    ]

    component Separator: Rectangle {
        Layout.fillHeight: true
        Layout.topMargin: 2
        Layout.bottomMargin: 2
        width: 1
        color: Style.surface03Color
    }

    AutoLoop {
        id: autoLoop
        Layout.fillWidth: false
        Layout.rightMargin: 4

        Layout.fillHeight: true
        deckIndex: deckPerformanceDataContent.deckView.deckData.deckIndex
        view: deckPerformanceDataContent.deckView.autoLoopView
        spacing: 4
    }

    BeatJump {
        id: beatJump
        Layout.fillWidth: false

        Layout.fillHeight: true
        view: deckPerformanceDataContent.deckView.beatJumpView
        deckIndex: deckPerformanceDataContent.deckView.deckData.deckIndex
        spacing: 4
        visible: Config.audio.deck.hasBeatJump
    }

    Separator {
        visible: !spacer1.visible && syncIndicator.visible
    }
    Item {
        id: spacer1
        Layout.fillWidth: true
        visible: deckPerformanceDataContent.isRemoteDeck
    }

    JP07SyncIndicator {
        id: syncIndicator

        Layout.fillWidth: false
        Layout.preferredHeight: 24
        Layout.minimumWidth: 164
        Layout.preferredWidth: 164
        Layout.maximumWidth: 164
        Layout.leftMargin: 6
        Layout.rightMargin: 6
        Layout.alignment: Qt.AlignCenter

        visible: !deckPerformanceDataContent.isRemoteDeck
        deckIndex: deckPerformanceDataContent.deckData.deckIndex
    }

    Separator {
        visible: deckPerformanceDataContent.deckData.songLoaded
    }

    // REMAIN / TIME spostato subito a destra di LEAD
    Column {
        visible: deckPerformanceDataContent.deckData.songLoaded
        Layout.alignment: Qt.AlignVCenter
        Layout.leftMargin: 8
        Layout.rightMargin: 6
        spacing: -2
        Row {
            spacing: 2
            Text { text: "REMAIN"; color: azLeadTime.showNegative ? "#FFFFFF" : "#6e737b"; font.family: Style.fontH3.family; font.pixelSize: 8; font.weight: Font.Bold }
            Text { text: "/"; color: "#6e737b"; font.family: Style.fontH3.family; font.pixelSize: 8; font.weight: Font.Bold }
            Text { text: "TIME"; color: !azLeadTime.showNegative ? "#FFFFFF" : "#6e737b"; font.family: Style.fontH3.family; font.pixelSize: 8; font.weight: Font.Bold }
        }
        Item {
            width: Math.max(92, azLeadTimeText.implicitWidth)
            height: 30
            Text {
                id: azLeadTimeText
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: (azLeadTime.timeInfo && azLeadTime.timeInfo.time) ? azLeadTime.timeInfo.time : "--:--"
                color: "#FFFFFF"
                font.family: Style.fontH3.family
                font.pixelSize: 32
                font.weight: Font.Light
                lineHeight: 0.85
            }
            DeckInfoTimeInfo {
                id: azLeadTime
                anchors.fill: parent
                opacity: 0.01
                showMilliseconds: false
                extraTouchHeight: 16
                deckIndex: deckPerformanceDataContent.deckData.deckIndex
            }
        }
    }

    Separator {
        visible: !spacer1.visible && softTakeoverIndicators.visible
    }
    Item {
        // Reserve the Cue slot even without a cue: LEAD never changes width.
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredHeight: 22
        Layout.fillWidth: Config.audio.fx.hasNHFx
        Layout.minimumWidth: Config.audio.fx.hasNHFx ? 0 : 112
        Layout.preferredWidth: 112
        Layout.maximumWidth: 112
        Layout.leftMargin: 3
        Layout.rightMargin: 2
        clip: true
        Row {
            id: cueCap
            objectName: "EngineX_CueCountdown"
            anchors.fill: parent
            // A capsule that is not on screen is not bound to the count. parent.visible is the effective visibility, and stock 5.3.0 takes
            // these rows off screen by visible (the deck, the performance view under the browser, the deck states) or does not create
            // them (a Loader per layout); its one fade, the row under the download cover, hides the row's Loader (DeckPerformanceData.qml).
            readonly property var info: parent.visible && typeof root !== "undefined" && root && root.scCueCountdown && root.scNextCueInfo ? root.scNextCueInfo(deckPerformanceDataContent.deckData.deckIndex, root.scCueTickFor(deckPerformanceDataContent.deckData.deckIndex)) : null
            visible: info !== null && root.scCueCountdown
            spacing: 4

            Rectangle { width: 3; height: 14; radius: 1; anchors.verticalCenter: parent.verticalCenter; color: cueCap.info ? cueCap.info.color : "transparent" }
            Text { width: Math.max(0, Math.min(Math.ceil(implicitWidth) + 1, parent.width - Math.ceil(cueCountText.implicitWidth) - 11)); anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; font: Style.fontH3; color: Style.font01Color; visible: text !== "" && parent.width - Math.ceil(cueCountText.implicitWidth) >= 24; text: cueCap.info ? cueCap.info.label : "" }
            Text { id: cueCountText; anchors.verticalCenter: parent.verticalCenter; font: Style.fontH3; color: cueCap.info && cueCap.info.urgent ? "#ff9f1c" : Style.font02Color; text: cueCap.info ? cueCap.info.text : "" }
        }
    }

    Item {
        id: spacer2
        Layout.fillWidth: true
        visible: true
    }

    Loader {
        objectName: "EngineX_DeckBarActionLoader_" + deckPerformanceDataContent.deckData.deckIndex
        Layout.fillWidth: false
        Layout.alignment: Qt.AlignVCenter
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        active: Config.audio.fx.hasNHFx && !deckPerformanceDataContent.isRemoteDeck && typeof root !== "undefined" && !!root && root.scDeckBarAction !== "off"
        visible: active
        sourceComponent: Item {
            readonly property int deckIdx: deckPerformanceDataContent.deckData.deckIndex
            readonly property var pSlip: Planck.getProperty("/Engine/Deck" + deckIdx + "/Track/SlipMode")
            readonly property bool slipOn: !!(pSlip && pSlip.translator && pSlip.translator.state)
            implicitWidth: root.scDeckBarAction === "beatjump" ? 80 : 56
            implicitHeight: 24
            Rectangle {
                objectName: "EngineX_DeckBarSlip_" + deckIdx
                anchors.fill: parent
                visible: root.scDeckBarAction === "slip"
                radius: 5
                color: slipOn ? Style.active01Color : (scSlipMa.pressed ? "#2c3038" : "#14161a")
                border.width: 1.5
                border.color: slipOn ? Style.active01Color : "#f0f0f0"
                Text {
                    anchors.centerIn: parent
                    text: "SLIP"
                    font.pixelSize: 12
                    font.bold: true
                    color: slipOn ? Style.surface01Color : "#ffffff"
                }
                MouseArea {
                    id: scSlipMa
                    anchors.fill: parent
                    onClicked: {
                        if (pSlip && pSlip.translator && pSlip.translator.editable !== false)
                            pSlip.translator.state = !pSlip.translator.state
                    }
                }
            }
            Row {
                anchors.fill: parent
                visible: root.scDeckBarAction === "beatjump"
                spacing: 4
                Rectangle {
                    objectName: "EngineX_DeckBarBjHalve_" + deckIdx
                    width: 38
                    height: 24
                    radius: 5
                    color: scBarBjHalveMa.pressed ? "#2c3038" : "#14161a"
                    border.width: 1.5
                    border.color: "#f0f0f0"
                    Text {
                        anchors.centerIn: parent
                        text: "\u00d71/2"
                        font.pixelSize: 11
                        font.bold: true
                        color: "#ffffff"
                    }
                    MouseArea {
                        id: scBarBjHalveMa
                        anchors.fill: parent
                        onClicked: {
                            const p = Planck.getProperty("/Engine/Deck" + deckIdx + "/Track/BeatJump/BeatJumpHalve")
                            if (p && p.translator) p.translator.state = true
                        }
                    }
                }
                Rectangle {
                    objectName: "EngineX_DeckBarBjDouble_" + deckIdx
                    width: 38
                    height: 24
                    radius: 5
                    color: scBarBjDoubleMa.pressed ? "#2c3038" : "#14161a"
                    border.width: 1.5
                    border.color: "#f0f0f0"
                    Text {
                        anchors.centerIn: parent
                        text: "\u00d72"
                        font.pixelSize: 11
                        font.bold: true
                        color: "#ffffff"
                    }
                    MouseArea {
                        id: scBarBjDoubleMa
                        anchors.fill: parent
                        onClicked: {
                            const p = Planck.getProperty("/Engine/Deck" + deckIdx + "/Track/BeatJump/BeatJumpDouble")
                            if (p && p.translator) p.translator.state = true
                        }
                    }
                }
            }
        }
    }

    SoftTakeoverIndicators {
        id: softTakeoverIndicators

        Layout.alignment: Qt.AlignCenter
        visible: !deckPerformanceDataContent.isRemoteDeck
        speedOffsetIsUp: deckPerformanceDataContent.deckView.speedOffsetIsUp
        speedOffsetIsDown: deckPerformanceDataContent.deckView.speedOffsetIsDown
    }

    Separator {
        id: speedInfoSeparator
        visible: speedInfo.visible
    }

    Item {
        id: speedInfo
        Layout.fillHeight: true
        Layout.preferredWidth: 156
        Layout.minimumWidth: 156
        Layout.rightMargin: 12
        visible: deckPerformanceDataContent.deckData.songLoaded

        readonly property var pQuant: Planck.getProperty("/Engine/Deck" + deckPerformanceDataContent.deckData.deckIndex + "/Quantize")
        readonly property bool qOn: pQuant && pQuant.translator && !!pQuant.translator.state
        readonly property var pRange: Planck.getProperty("/Engine/Deck" + deckPerformanceDataContent.deckData.deckIndex + "/SpeedRange")
        readonly property string rangeTxt: (pRange && pRange.translator && pRange.translator.string) ? String(pRange.translator.string) : "±8%"
        readonly property bool isWide: rangeTxt.toUpperCase().indexOf("WIDE") >= 0 || rangeTxt.indexOf("100") >= 0
        readonly property var pSpeed: Planck.getProperty("/Engine/Deck" + deckPerformanceDataContent.deckData.deckIndex + "/CurrentSpeed")
        readonly property real speedPct: (pSpeed && pSpeed.translator) ? ((pSpeed.translator.unnormalized - 1.0) * 100.0) : 0.0

        Column {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 2

            // Riga 1: Q interattivo a sinistra + pitch range (±8 verde / WIDE rosso) a destra
            Item {
                width: parent.width
                height: 18
                Item {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    height: 24
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Q"
                        color: speedInfo.qOn ? "#ff3b30" : "#6e737b"
                        font.family: Style.fontH3.family
                        font.pixelSize: 14
                        font.weight: Font.Bold
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            var pq = Planck.getProperty("/Engine/Deck" + deckPerformanceDataContent.deckData.deckIndex + "/Quantize")
                            if (pq && pq.translator) pq.translator.state = !pq.translator.state
                        }
                    }
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: speedInfo.isWide ? "WIDE" : ("±" + speedInfo.rangeTxt.replace("%", "").replace("±", "").replace("+/-", "").trim())
                    color: speedInfo.isWide ? "#ff3b30" : "#34c759"
                    font.family: Style.fontH3.family
                    font.pixelSize: 14
                    font.weight: Font.Bold
                }
            }

            // Riga 2: percentuale pitch (+0.00%) subito sotto al pitch range
            Item {
                width: parent.width
                height: 18
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: (speedInfo.speedPct >= 0 ? "+" : "") + speedInfo.speedPct.toFixed(2) + "%"
                    color: "#34c759"
                    font.family: Style.fontH3.family
                    font.pixelSize: 14
                    font.weight: Font.Bold
                }
            }
        }
    }

    states: [
        State {
            name: "Grouped_Main"
            when: deckPerformanceDataContent.visible &&
                deckPerformanceDataContent.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Grouped &&
                deckPerformanceDataContent.deckView.deckSizeMode === PerformanceViewDeckInterface.Main

            PropertyChanges {
                target: autoLoop
                Layout.preferredWidth: 52
                iconWidth: 16
                iconHeight: 10
                textFont: Style.fontH3
            }
            PropertyChanges {
                target: beatJump
                Layout.preferredWidth: 64
                iconWidth: 16
                iconHeight: 10
                textFont: Style.fontH3
            }
            PropertyChanges {
                target: softTakeoverIndicators
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                flow: Flow.LeftToRight
                spacing: -4
            }
            PropertyChanges {
                target: speedInfoSeparator
                visible: false
            }
        },
        State {
            name: "Split_Main"
            when: deckPerformanceDataContent.visible &&
                deckPerformanceDataContent.deckView.deckGroupMode === PerformanceViewDeckControllerInterface.Split &&
                deckPerformanceDataContent.deckView.deckSizeMode === PerformanceViewDeckInterface.Main

            PropertyChanges {
                target: autoLoop
                Layout.preferredWidth: 52
                textFont: Style.fontH3
                iconWidth: 16
                iconHeight: 10
            }
            PropertyChanges {
                target: beatJump
                Layout.preferredWidth: 64
                textFont: Style.fontH3
                iconWidth: 16
                iconHeight: 10
            }
            PropertyChanges {
                target: spacer1
                visible: true
            }
            PropertyChanges {
                target: syncIndicator
                leadTextFont: Style.fontTitle
            }
            PropertyChanges {
                target: spacer2
                visible: true
            }
            PropertyChanges {
                target: softTakeoverIndicators
                Layout.rightMargin: 6
                iconWidth: 24
                iconHeight: 16
                flow: Flow.LeftToRight
                spacing: -4
            }
            PropertyChanges {
                target: speedInfo
                speedRangeTextFont: Style.fontTitle
                speedRangeTextWidth: 0
                speedRangeTextHorizontalAlignment: Text.AlignRight
                speedRangeTextColor: Style.font02Color

                speedStateTextFont: Style.fontTitle
                speedStateTextWidth: 0
                columnSpacing: 12
                speedStateTextColor: Style.font02Color

                separatorHeight: 32
            }
        }
    ]

    Rectangle {
        id: scDisplay
        objectName: "EngineX_Shadow_performance"
        readonly property Item owner: deckPerformanceDataContent
        parent: layoutParent()
        function layoutParent() {
            let p = owner.parent
            while (p && (p instanceof RowLayout || p instanceof ColumnLayout || p instanceof GridLayout || p instanceof StackLayout || p instanceof Row || p instanceof Column || p instanceof Grid || p instanceof Flow)) p = p.parent
            return p
        }
        property bool scReady: false
        readonly property int deck: scReady && typeof root !== "undefined" && root && root.scShadowDeckFor ? root.scShadowDeckFor(owner) : 0
        readonly property bool active: typeof root !== "undefined" && root && root.scShadowVisible && root.scShadowVisible(deck)
        readonly property bool wave: "performance" === "waveform"
        readonly property bool overview: "performance" === "overview"
        readonly property bool performance: "performance" === "performance"
        readonly property bool graphical: wave || overview
        // Only a displayed layer follows the shadow state. Stock views keep hidden
        // instances of every lane (16-18 waveforms per player); each one used to
        // re-run its whole binding tree on every poll reply (16-20 ms GUI time).
        readonly property bool live: active && inheritedVisible
        readonly property var sample: live ? root.scShadowData(deck) : null
        // var properties notify on every write, even with the same object: copy
        // meta/cues/loops/grid/cueInfo only when the object itself changes.
        property var meta: null
        property var cues: root.scShadowEmptyArray
        property var loops: root.scShadowEmptyArray
        property real position: 0
        property bool stale: false
        property var cueInfo: null
        property var grid: root.scShadowEmptyArray
        property int gridSlots: 0 // grows in powers of two while shown; hidden layers keep none
        property int tileLo: 0
        property int tileHi: 31
        onLiveChanged: if (!live) gridSlots = 0
        property real gridAnchor: -Infinity
        function refreshSample() {
            const s = sample, m = s && s.meta || null
            if (m !== meta) meta = m
            const c = graphical && s ? root.scShadowCuesFor(deck, s) : root.scShadowEmptyArray
            if (c !== cues) cues = c
            refreshPosition()
            refreshDetails() // track/performance: cueInfo follows a jump or a cue edit at once
        }
        // The waveform scrolls on the render thread: an XAnimator, no per-frame property
        // writes or bindings on the GUI thread. The overview moves < 4 px/s and follows
        // the 200 ms clock without animation.
        // An Animator's clock counts frames at the display mode's whole refresh rate: 59
        // for the players' 59.34 Hz panel, so it runs 0.57 % fast (5.7 ms a second, 3.4 s
        // in ten minutes) and loses every dropped frame. The 200 ms clock steers it:
        // stop() writes the frame on screen back to x, the next run goes on from there
        // and closes what it is off the line within 0.4 s. Only a jump jumps.
        property real scrollSpeed: 0 // of the running scroll, track ms per animation ms
        property string scrollKey: ""
        property int scrollJumps: 0
        function contentX(ms) { return -(ms - span * playhead) / span * width }
        // Read from meta itself in the refresh functions: inside onMetaChanged the
        // bindings below (duration, totalPixels, ...) still hold the previous meta,
        // so a pending -> detail switch while paused drew the tile window of the
        // overview-only reply (no tile under the playhead: blank waveform).
        function metaDuration(m) { return m && m.durationMs > 0 ? m.durationMs : 1 }
        function metaWaveDuration(m) { return m && m.waveformDurationMs > 0 ? m.waveformDurationMs : metaDuration(m) }
        function metaTotalPixels(m) { return m && m.waveformWidth > 0 && m.waveformWidth <= 65536 ? m.waveformWidth : 0 }
        function metaTilePixels(m) { return m && m.tileWidth > 0 ? Math.min(2048, m.tileWidth) : 2048 }
        function refreshPosition(tick) {
            const now = Date.now(), s = sample
            const pos = s ? root.scShadowPosition(s, now) : 0
            if (pos !== position) position = pos
            const st = !!s && (s.stale || now - Math.max(s.at, root.scShadowLive.seen) >= root.scShadowExpiryMs)
            if (st !== stale) stale = st
            if (!wave) return
            const end = metaDuration(meta)
            const speed = live && visible && s && s.playing && !s.scratch && !st && pos < end ? root.scShadowRate(s) : 0
            if (speed > 0) {
                let from = pos, v = speed
                if (scroll.running && scrollSpeed > 0 && s.key === scrollKey && s.jumps === scrollJumps) {
                    if (!tick) return // a new sample on the same line: the clock steers there
                    scroll.stop()
                    const shown = (playhead - scMoving.x / width) * span
                    // Same track, no jump (seek, hot cue, loop) and within 300 ms: on from
                    // what is shown, at the speed that is on the line 0.4 s later.
                    if (Math.abs(pos - shown) <= 300) {
                        from = shown
                        v = Math.max(speed / 4, speed + (pos - shown) / 400)
                    }
                } else scroll.stop()
                from += v * 17 // a run shows its first value one frame after the last one's
                scrollSpeed = v; scrollKey = s.key; scrollJumps = s.jumps
                scroll.from = contentX(from)
                scroll.to = contentX(end)
                scroll.duration = Math.max(1, Math.round((end - from) / v))
                scroll.start()
            } else {
                const x = contentX(pos)
                if (s && s.scratch) {
                    if (scroll.running) scroll.stop()
                    if (scMoving.x !== x) scMoving.x = x
                } else if (scrollSpeed > 0 || scroll.running) {
                    // A stopped Animator has written its own value back: settle with a
                    // 1 ms run to x, so the scene ends at x too (CUE released on its spot).
                    scroll.stop()
                    scroll.from = x; scroll.to = x; scroll.duration = 1
                    scroll.start()
                } else if (scMoving.x !== x) scMoving.x = x
                scrollSpeed = 0
            }
        }
        // Forget the running line (zoom, size, visibility); refreshPosition restarts or settles.
        function restartScroll() { scrollSpeed = 0; refreshPosition() }
        function refreshDetails() {
            if (!graphical) {
                const ci = live ? root.scNextCueInfo(deck, 0) : null
                if (ci !== cueInfo) cueInfo = ci
            }
            if (!wave || !meta) {
                if (grid.length) grid = root.scShadowEmptyArray
                gridAnchor = -Infinity
                return
            }
            const padding = Math.min(span / 2, 10000), from = position - span * playhead, m = meta
            // Re-anchor at half the padding: the view (scrolled on the render thread)
            // runs up to one 200 ms clock ahead of start.
            if (Math.abs(from - gridAnchor) > padding / 2) {
                gridAnchor = from
                // Only the tiles under this window are drawn: every Image is its own
                // texture batch, and clipped ones still cost the render thread.
                const total = metaTotalPixels(m), tileMs = total > 0 ? metaTilePixels(m) / total * metaWaveDuration(m) : 0
                const lo = tileMs > 0 ? Math.floor((from - padding) / tileMs) : 0, hi = tileMs > 0 ? Math.floor((from + span + padding) / tileMs) : 31
                if (lo !== tileLo) tileLo = lo
                if (hi !== tileHi) tileHi = hi
                const rows = root.scShadowGrid(deck, m, from - padding, from + span + padding)
                if (rows.length > gridSlots) gridSlots = Math.max(32, 1 << Math.ceil(Math.log2(rows.length)))
                if (rows !== grid) grid = rows
            }
        }
        onSampleChanged: refreshSample()
        onVisibleChanged: { restartScroll(); if (visible) refreshDetails() }
        onWidthChanged: restartScroll()
        onMetaChanged: {
            const l = graphical && meta && meta.loops || root.scShadowEmptyArray
            if (l !== loops) loops = l
            gridAnchor = -Infinity; restartScroll(); refreshDetails()
        }
        onSpanChanged: { gridAnchor = -Infinity; restartScroll(); refreshDetails() }
        // The stale cut-off and the grid window still need a clock between replies.
        // A resting or stale sample does not move: its refreshes come with the sample.
        Timer { interval: 200; repeat: true; running: scDisplay.live && scDisplay.visible && scDisplay.sample !== null && scDisplay.sample.playing && !scDisplay.sample.stale; onTriggered: { scDisplay.refreshPosition(true); scDisplay.refreshDetails() } }
        readonly property real duration: metaDuration(meta)
        readonly property real waveformDuration: metaWaveDuration(meta)
        readonly property real pitchRate: wave && sample ? Math.max(0.05, 1 + (Number(sample.pitch) || 0) / 100) : 1
        readonly property real span: overview ? duration : Math.max(1000, (root.scZoomProp && root.scZoomProp.translator ? root.scZoomProp.translator.unnormalized : 8) * 1000) * pitchRate
        // The lane keeps the stock playhead setting (WaveFormItem.zeroPosition, fed
        // from /Client/Preferences/PlayheadPosition): same line as the local lanes.
        readonly property real playhead: "performance" === "overview" ? position / duration : wave && owner.zeroPosition > 0 && owner.zeroPosition < 1 ? owner.zeroPosition : 0.5
        onPlayheadChanged: if (wave) { gridAnchor = -Infinity; restartScroll(); refreshDetails() }
        // Stock overview style: Praline (default) grows from the bottom edge, Butterfly (1) is mirrored.
        readonly property bool half: "performance" === "overview" && (root.scTr("/Client/Preferences/Profile/Application/TrackOverviewStyle") || {}).index !== 1
        readonly property real start: overview ? 0 : position - span * playhead
        readonly property var tiles: meta && meta.detail && Array.isArray(meta.waveformTiles) ? meta.waveformTiles : []
        readonly property int totalPixels: metaTotalPixels(meta)
        readonly property int tilePixels: metaTilePixels(meta)
        readonly property bool tiled: wave && totalPixels > 0 && tiles.length > 0 && tiles.length <= 32
        readonly property bool detailed: !!meta && !!meta.detail && (!!meta.waveformUrl || tiled)
        readonly property int busyState: live && wave ? root.scShadowBusy(sample, meta, detailed) : 0
        // While the detail is still coming, the scrolling lane shows only grid + playhead; a stretched overview there looks like the whole song (user report 11-10).
        readonly property string imageUrl: !meta ? "" : (overview ? meta.overviewUrl || meta.waveformUrl : detailed ? meta.waveformUrl || meta.overviewUrl : meta.detailPending ? "" : meta.overviewUrl || meta.waveformUrl) || ""
        readonly property bool rgb: graphical && (wave && typeof owner.waveformStyleProperty !== "undefined" && owner.waveformStyleProperty.translator ? owner.waveformStyleProperty.translator.index === 1 : root.scWave === "rgb")
        readonly property color lowColor: "#000000"
        readonly property color pastLowColor: "#000000"
        readonly property color midColor: "#000000"
        readonly property color pastMidColor: "#000000"
        readonly property color highColor: "#000000"
        readonly property color pastHighColor: "#000000"
        readonly property real saturation: 1.612
        readonly property real brightAmp: 0.473
        readonly property real brightGain: 2.405
        readonly property real brightFloor: 0.197
        property string paletteQuery: ""
        property string pastPaletteQuery: ""
        function refreshPalette() {
            const suffix = "&saturation=" + saturation + "&brightAmp=" + brightAmp + "&brightGain=" + brightGain + "&brightFloor=" + brightFloor + (half ? "&half=1" : "")
            paletteQuery = "rgb=" + (rgb ? "1" : "0") + "&low=" + String(lowColor).slice(1) + "&mid=" + String(midColor).slice(1) + "&high=" + String(highColor).slice(1) + suffix
            pastPaletteQuery = rgb ? paletteQuery + "&dim=0.6" : "rgb=0&low=" + String(pastLowColor).slice(1) + "&mid=" + String(pastMidColor).slice(1) + "&high=" + String(pastHighColor).slice(1) + suffix
        }
        onRgbChanged: paletteUpdate.restart()
        onHalfChanged: paletteUpdate.restart()
        onLowColorChanged: paletteUpdate.restart()
        onMidColorChanged: paletteUpdate.restart()
        onHighColorChanged: paletteUpdate.restart()
        onPastLowColorChanged: paletteUpdate.restart()
        onPastMidColorChanged: paletteUpdate.restart()
        onPastHighColorChanged: paletteUpdate.restart()
        onSaturationChanged: paletteUpdate.restart()
        onBrightAmpChanged: paletteUpdate.restart()
        onBrightGainChanged: paletteUpdate.restart()
        onBrightFloorChanged: paletteUpdate.restart()
        // Coalesce the stock properties: never request intermediate mixed palettes.
        Timer { id: paletteUpdate; interval: 16; onTriggered: scDisplay.refreshPalette() }
        function waveAsset(url, past) { const query = past ? pastPaletteQuery : paletteQuery; return url && query ? root.scShadowAsset(url) + (url.indexOf("?") < 0 ? "?" : "&") + query : "" }
        function screenX(ms) { return ms / span * width }
        width: owner.width
        height: owner.height
        // Follow geometry signals, not the animation tick. Reparented layers must
        // also respect the visibility of every original ancestor.
        property bool inheritedVisible: false
        property var geometryWatches: []
        property var basis: Qt.matrix4x4(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1)
        property real ax: NaN
        property real ay: NaN
        property real bx: NaN
        property real by: NaN
        property real cx: NaN
        property real cy: NaN
        function refreshGeometry() {
            let shown = active
            for (let p = owner; p && p !== parent; p = p.parent) if (!p.visible) { shown = false; break }
            inheritedVisible = shown
            if (!shown || !(owner.width > 0 && owner.height > 0)) return
            const a = owner.mapToItem(parent,0,0), b = owner.mapToItem(parent,1,0), c = owner.mapToItem(parent,0,1)
            if (ax === a.x && ay === a.y && bx === b.x && by === b.y && cx === c.x && cy === c.y) return
            ax=a.x; ay=a.y; bx=b.x; by=b.y; cx=c.x; cy=c.y
            basis = Qt.matrix4x4(b.x-a.x,c.x-a.x,0,a.x, b.y-a.y,c.y-a.y,0,a.y, 0,0,1,0, 0,0,0,1)
        }
        function unwatchGeometry() {
            for (let i=0;i<geometryWatches.length;i++) {
                const w=geometryWatches[i]
                try { w.signal.disconnect(w.callback) } catch(err) {}
            }
            geometryWatches=[]
        }
        function watchGeometry() {
            unwatchGeometry()
            for (let p=owner;p && p!==parent;p=p.parent) {
                for (const name of ["xChanged","yChanged","widthChanged","heightChanged","rotationChanged","scaleChanged","visibleChanged","parentChanged"]) {
                    const signal=p[name], callback=name === "parentChanged" ? watchGeometry : refreshGeometry
                    if (signal && signal.connect) {
                        signal.connect(callback)
                        geometryWatches.push({signal:signal,callback:callback})
                    }
                }
            }
            refreshGeometry()
        }
        onActiveChanged: refreshGeometry()
        onParentChanged: if (geometryWatches) watchGeometry()
        Component.onCompleted: { scReady = true; watchGeometry(); paletteUpdate.restart() }
        Component.onDestruction: unwatchGeometry()
        transform: Matrix4x4 { matrix: scDisplay.basis }
        z: {
            let p = owner
            while (p.parent && p.parent !== parent) p = p.parent
            return p.z + 0.01
        }
        clip: true
        visible: active && inheritedVisible && owner.width > 0 && owner.height > 0
        color: wave ? "black" : "#101114" // the stock lanes are black: on grey the stock fade over the left edge shows as a band
        Binding { target: scDisplay; property: "color"; value: scDisplay.overview ? Style.surface01Color : "transparent"; when: !scDisplay.wave; restoreMode: Binding.RestoreBindingOrValue }
        // Stock roots can hide an empty Engine slot. Restore their original bindings on exit;
        // never a value: read while the view was off screen, visible is false, and writing
        // that back hid the stock lane for good (Engine mode showed no waveform).
        Binding { target: scDisplay.owner; property: "visible"; value: true; when: scDisplay.active; restoreMode: Binding.RestoreBinding }
        Binding { target: scDisplay.owner; property: "enabled"; value: false; when: scDisplay.active; restoreMode: Binding.RestoreBindingOrValue }
        // The stock view under this one is fully covered: opacity 0 keeps its layout
        // but drops it from the scene graph (-2 % render thread at rest).
        Binding { target: scDisplay.owner; property: "opacity"; value: 0; when: scDisplay.visible; restoreMode: Binding.RestoreBindingOrValue }
        // Text lanes (track, performance) and the overview change a few times a
        // second at most: render them once into a texture (-3 % render thread at rest).
        layer.enabled: live && !wave
        Item {
            id: scMoving
            objectName: "EngineX_Shadow_Content"
            width: scDisplay.width; height: scDisplay.height
            // x: written by refreshPosition / XAnimator only (track coordinates inside).
            XAnimator { id: scroll; target: scMoving; easing.type: Easing.Linear }
            // Hidden stock lanes (most instances) build none of this: fewer objects and
            // bindings for every V4 collection to mark.
            Loader {
                active: scDisplay.live && scDisplay.graphical
                width: scDisplay.width; height: scDisplay.height
                sourceComponent: Component { Item {
        Image {
            visible: scDisplay.wave && source !== ""
            source: scDisplay.wave && !scDisplay.tiled && !(scDisplay.sample && scDisplay.sample.engine) ? scDisplay.waveAsset(scDisplay.imageUrl) : "" // a covered Engine slot has the overview only: not stretched over the scrolling lane
            sourceSize.width: scDisplay.overview || !scDisplay.detailed ? 1024 : 2048
            sourceSize.height: scDisplay.overview || !scDisplay.detailed ? 64 : 128
            asynchronous: true
            cache: false
            smooth: true
            fillMode: Image.Stretch
            x: scDisplay.screenX(0)
            y: 0
            width: (scDisplay.overview || !scDisplay.detailed ? scDisplay.duration : scDisplay.waveformDuration) / scDisplay.span * scDisplay.width
            height: scDisplay.height
            opacity: scDisplay.stale ? 0.55 : 1
            // Palette comes from the local stock waveform/theme, never the peer.
        }
        Repeater {
            model: scDisplay.tiled ? Math.min(32, scDisplay.tiles.length) : 0
            delegate: Image {
                required property int index
                readonly property int pixels: Math.max(0, Math.min(scDisplay.tilePixels, scDisplay.totalPixels - index * scDisplay.tilePixels))
                readonly property real startMs: index * scDisplay.tilePixels / scDisplay.totalPixels * scDisplay.waveformDuration
                readonly property real endMs: (index * scDisplay.tilePixels + pixels) / scDisplay.totalPixels * scDisplay.waveformDuration
                source: scDisplay.waveAsset(scDisplay.tiles[index])
                visible: index >= scDisplay.tileLo && index <= scDisplay.tileHi
                sourceSize.width: Math.min(2048, pixels)
                sourceSize.height: 128
                asynchronous: true; cache: false; smooth: true
                fillMode: Image.Stretch
                x: scDisplay.screenX(startMs)
                y: 0
                width: (endMs - startMs) / scDisplay.span * scDisplay.width
                height: scDisplay.height
                opacity: scDisplay.stale ? 0.55 : 1
            }
        }
        // Native overview: elapsed RGB is 60%; band mode uses the stock Past colors.
        // Clipped into non-overlapping left (past) and right (remaining) strips over the
        // 30 px height above timeBar, with the stock 2.2x / 1.3x bottom-anchored scale (6c0e5ac).
        Item {
            id: scOverviewStrip
            visible: scDisplay.overview
            clip: true
            width: scDisplay.width
            height: Math.max(2, scDisplay.height - 2)
            readonly property real splitX: Math.max(0, Math.min(scDisplay.width, scDisplay.playhead * scDisplay.width))
            readonly property real yStretch: scDisplay.half ? (scDisplay.rgb ? 1.3 : 2.2) : 1
            Item {
                width: scOverviewStrip.splitX
                height: scOverviewStrip.height
                clip: true
                Image {
                    source: scDisplay.overview ? scDisplay.waveAsset(scDisplay.imageUrl, true) : ""
                    sourceSize.width: 1024; sourceSize.height: 64
                    width: scDisplay.width; height: scOverviewStrip.height
                    asynchronous: true; cache: false; smooth: true
                    fillMode: Image.Stretch
                    opacity: scDisplay.stale ? 0.55 : 1
                    transform: Scale { origin.y: scOverviewStrip.height; yScale: scOverviewStrip.yStretch }
                }
            }
            Item {
                anchors.right: parent.right
                width: Math.max(0, scDisplay.width - scOverviewStrip.splitX)
                height: scOverviewStrip.height
                clip: true
                Image {
                    anchors.right: parent.right
                    source: scDisplay.overview ? scDisplay.waveAsset(scDisplay.imageUrl, false) : ""
                    sourceSize.width: 1024; sourceSize.height: 64
                    width: scDisplay.width; height: scOverviewStrip.height
                    asynchronous: true; cache: false; smooth: true
                    fillMode: Image.Stretch
                    opacity: scDisplay.stale ? 0.55 : 1
                    transform: Scale { origin.y: scOverviewStrip.height; yScale: scOverviewStrip.yStretch }
                }
            }
        }
        // A fixed pool of grid lines: a new grid window (every half span of play)
        // re-reads grid[index] instead of destroying and creating every delegate,
        // which was the main JS garbage of a playing shadow deck.
        Repeater {
            model: scDisplay.gridSlots
            // The stock grid: a short grey tick at both edges on every beat (underneath
            // the waveform, z: -1); a bar has red ticks, a line between them and its
            // outlined number at the bottom left (on top of the waveform, z: 1).
            delegate: Item {
                id: scBeat
                required property int index
                readonly property var beat: index < scDisplay.grid.length ? scDisplay.grid[index] : null
                readonly property bool bar: beat !== null && beat.number % 4 === 0
                visible: beat !== null
                z: bar ? 1 : -1
                x: beat ? scDisplay.screenX(beat.ms) - 2 : 0
                width: 4; height: scDisplay.height
                Rectangle { width: 4; height: 8; color: scBeat.bar ? Style.error01Color : Style.gridlinesColor }
                Rectangle { y: scBeat.height - 8; width: 4; height: 8; color: scBeat.bar ? Style.error01Color : Style.gridlinesColor }
                Rectangle { visible: scBeat.bar; x: 1; y: 8; width: 2; height: scBeat.height - 16; color: Style.icon01Color }
                Text { textFormat: Text.PlainText; visible: scBeat.bar; anchors.right: scBeat.left; anchors.rightMargin: 5; anchors.bottom: scBeat.bottom; anchors.bottomMargin: 3; text: scBeat.bar ? scBeat.beat.number / 4 + 1 : ""; color: Style.font02Color; style: Text.Outline; styleColor: Style.surface01Color; font.pixelSize: 15; font.weight: Font.Medium }
            }
        }
        Repeater {
            model: scDisplay.loops
            delegate: Rectangle {
                required property var modelData
                readonly property real clipLeft: scDisplay.screenX(modelData.startMs)
                readonly property real clipRight: scDisplay.screenX(modelData.endMs)
                visible: clipRight > clipLeft
                x: clipLeft; width: Math.max(0, clipRight - clipLeft); height: scDisplay.height
                color: modelData.c || "#26a6ff"
                opacity: 0.18
                Text { textFormat: Text.PlainText; text: modelData.n || ""; color: "white"; font.pixelSize: 10; elide: Text.ElideRight; width: parent.width }
            }
        }
        Repeater {
            model: scDisplay.cues
            delegate: Item {
                id: scCueItem
                required property var modelData
                readonly property bool isMainCue: modelData.i === 0
                readonly property color cueColor: isMainCue ? Style.icon02Color : (modelData.c || "#26a6ff")
                readonly property string cueLabel: isMainCue ? "" : (modelData.n || "")
                x: scDisplay.screenX(modelData.ms)
                width: 0
                height: scDisplay.overview ? Math.max(2, scDisplay.height - 2) : scDisplay.height
                z: 4
                EngineXEmbedded.ColoredImage {
                    id: scCueUpper
                    objectName: "HotCueTriangle"
                    visible: scDisplay.wave
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.left
                    source: scDisplay.wave ? Qt.resolvedUrl("./img/cue.png") : ""
                    color: scCueItem.cueColor
                }
                Text {
                    objectName: "HotCueLabel"
                    visible: scDisplay.wave && text.length > 0
                    anchors.right: scCueUpper.left
                    anchors.top: parent.top
                    textFormat: Text.PlainText
                    text: scCueItem.cueLabel
                    color: Style.font02Color
                    font.pixelSize: 17
                    Rectangle {
                        z: -1
                        anchors.fill: parent
                        color: Style.surface01Color
                    }
                }
                EngineXEmbedded.ColoredImage {
                    objectName: "HotCueTriangle"
                    visible: scDisplay.wave
                    rotation: 180
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.left
                    source: scDisplay.wave ? Qt.resolvedUrl("./img/cue.png") : ""
                    color: scCueItem.cueColor
                }
                Rectangle {
                    visible: scDisplay.overview
                    anchors.horizontalCenter: parent.left
                    anchors.horizontalCenterOffset: 0.5
                    width: 3
                    height: Math.max(0, parent.height - 2)
                    color: scCueItem.cueColor
                    antialiasing: true
                }
                EngineXEmbedded.ColoredImage {
                    visible: scDisplay.overview
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.left
                    source: scDisplay.overview ? Qt.resolvedUrl("./img/icon_cue.png") : ""
                    color: scCueItem.cueColor
                    scale: scDisplay.owner && scDisplay.owner.markerScale ? scDisplay.owner.markerScale : 0.75
                    transformOrigin: Item.Bottom
                }
            }
        }
                } }
            }
        } // scMoving: only this item moves each animation frame
        Loader {
            active: scDisplay.live && scDisplay.graphical
            anchors.fill: parent
            sourceComponent: Component { Item {
        // The stock overview's minute marks (every 10 minutes above 50).
        Repeater {
            id: scMinutes
            readonly property int step: scDisplay.duration > 3000000 ? 10 : 1
            readonly property int count: "performance" === "overview" && scDisplay.meta ? Math.ceil(scDisplay.duration / (60000 * step)) : 0
            model: count > scDisplay.width / 4 ? 0 : count
            delegate: Rectangle {
                required property int index
                x: Math.max(0, Math.min(index * 60000 * scMinutes.step / scDisplay.duration * scDisplay.width - width, scDisplay.width - width))
                y: scDisplay.height - height - 3
                width: 2; height: 6
                color: scMinutes.step > 1 ? Style.active01Color : Style.icon02Color
            }
        }
        Rectangle {
            objectName: "Deck_WaveformOverview_TimeBar"
            visible: scDisplay.overview && !!scDisplay.sample && !scDisplay.sample.engine
            readonly property var tv: typeof PlanckGUI !== "undefined" && PlanckGUI && PlanckGUI.views && PlanckGUI.views.timeInfoViewController && scDisplay.deck > 0 ? PlanckGUI.views.timeInfoViewController.timeInfoViews[scDisplay.deck - 1] : null
            readonly property bool showElapsed: !!(tv && tv.flipped)
            readonly property real nowX: Math.max(0, Math.min(scDisplay.playhead * scDisplay.width - 2, scDisplay.width - 4))
            x: showElapsed ? 0 : Math.min(scDisplay.width, nowX + 5)
            y: scDisplay.height - 2
            width: Math.max(0, showElapsed ? nowX - 1 : scDisplay.width - x)
            height: 2
            color: Style.icon02Color
        }
        // Stock TrackEndFlashWarning: red flash on the overview when remaining time <= TrackEndWarningTime.
        Rectangle {
            objectName: "EngineX_TrackEndWarning"
            visible: scDisplay.overview
            anchors.fill: parent
            readonly property var warnTr: scDisplay.overview ? root.scTr("/Client/Preferences/Profile/Application/TrackEndWarningTime") : null
            readonly property real warnSec: warnTr ? (parseInt(warnTr.string) || warnTr.unnormalized || 0) : 0
            readonly property real totalMs: (scDisplay.sample && scDisplay.sample.durationMs) || scDisplay.duration
            readonly property bool endWarning: scDisplay.overview && !!scDisplay.sample && scDisplay.sample.playing && !scDisplay.stale && totalMs > 0 && warnSec > 0 && totalMs - scDisplay.position > 0 && totalMs - scDisplay.position <= warnSec * 1000
            readonly property var flashTr: endWarning ? root.scTr("/Engine/Master/GlobalButtonFlashState") : null
            color: Style.systemRed01Color
            opacity: endWarning && flashTr && flashTr.state ? 0.7 : 0.0
            Behavior on opacity { OpacityAnimator { duration: 280 } }
        }
        Rectangle {
            visible: scDisplay.graphical && !!scDisplay.sample && !scDisplay.sample.engine // a track on its way has no position yet
            x: Math.max(0, Math.min(scDisplay.width - width, Math.round(scDisplay.playhead * scDisplay.width - width / 2)))
            width: scDisplay.wave ? 6 : 4; height: scDisplay.height; color: scDisplay.wave ? Style.surface01Color : Style.icon02Color
            Rectangle {
                visible: scDisplay.wave
                x: 1; width: 4; height: parent.height
                color: Style.icon02Color
            }
        }
        Text { textFormat: Text.PlainText;
            visible: !!scDisplay.sample
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 2
            color: "#dddddd"; font.pixelSize: 10
            text: !scDisplay.sample ? "" : (scDisplay.stale ? "OFFLINE · " : "") + (scDisplay.sample.metadataOnly ? "REMOTE" : scDisplay.sample.engine || scDisplay.busyState > 0 ? "" : !scDisplay.meta ? "Waiting for source analysis" : !scDisplay.detailed && !(scDisplay.meta.detailPending && !scDisplay.overview) ? "OVERVIEW" : "")
        }
            } }
        }
        Loader {
            id: scHeaderLoader
            active: scDisplay.live && !scDisplay.graphical
            anchors.fill: parent
            sourceComponent: Component { Item {
                id: scHeader
                anchors.fill: parent
                readonly property var dv: scDisplay.owner && scDisplay.owner.deckView ? scDisplay.owner.deckView : null
                readonly property string hostState: scDisplay.owner && scDisplay.owner.parent && scDisplay.owner.parent.parent && scDisplay.owner.parent.parent.state || ""
                readonly property bool splitMain: hostState === "Split_Main" || (!!dv && dv.deckGroupMode === 1 && dv.deckSizeMode === 0)
                readonly property bool splitMini: hostState === "Split_Mini" || (!!dv && dv.deckGroupMode === 1 && dv.deckSizeMode === 1)
                readonly property bool groupedMain: !splitMain && !splitMini && (hostState === "Grouped_Main" || (!!dv && dv.deckGroupMode === 0 && dv.deckSizeMode === 0))
                readonly property bool perfSplitMain: scDisplay.performance && ((scDisplay.owner && scDisplay.owner.state === "Split_Main") || splitMain)
                readonly property bool hasBottomRow: !scDisplay.performance && !groupedMain && !splitMain && !splitMini
                readonly property bool loaded: !!scDisplay.sample
                readonly property bool isSync: !!(scDisplay.sample && scDisplay.sample.sync)
                readonly property bool isLead: !!(scDisplay.sample && (scDisplay.sample.lead !== undefined && scDisplay.sample.lead !== null ? scDisplay.sample.lead : scDisplay.sample.master))
                function tryFlipTime(x, y) {
                    if (!loaded || scDisplay.performance || !timeView || !scTimeSlot.visible || !(scTimeSlot.width > 0)) return false
                    const p = scDisplay.mapToItem(scTimeSlot, x, y)
                    if (p.x >= 0 && p.x <= scTimeSlot.width && p.y >= -12 && p.y <= scTimeSlot.height + 12) {
                        timeView.flip()
                        return true
                    }
                    return false
                }
                readonly property bool keyLock: !!(scDisplay.sample && scDisplay.sample.keylock)
                readonly property real pitchVal: scDisplay.sample ? Math.round((Number(scDisplay.sample.pitch) || 0) * 100) / 100 : 0
                readonly property string rangeStr: scDisplay.sample && scDisplay.sample.range > 0 ? String(scDisplay.sample.range) : "8"
                readonly property string deckLabel: "Deck " + scDisplay.deck
                readonly property string rawTitle: scDisplay.sample ? scDisplay.sample.title || (scDisplay.meta && scDisplay.meta.title) || scDisplay.sample.name || (scDisplay.sample.loading ? (Math.scI18n ? Math.scI18n.t("Loading…") : "Loading…") : "") : ""
                readonly property string fileName: scDisplay.sample ? scDisplay.sample.name || rawTitle : ""
                readonly property string artistName: scDisplay.sample ? scDisplay.sample.artist || (scDisplay.meta && scDisplay.meta.artist) || "" : ""
                readonly property string artUrl: (scDisplay.meta && scDisplay.meta.artworkUrl ? root.scShadowAsset(scDisplay.meta.artworkUrl) : "") || (dv && dv.artistSongView ? dv.artistSongView.albumArtPath : "")
                readonly property var timeView: typeof PlanckGUI !== "undefined" && PlanckGUI && PlanckGUI.views && PlanckGUI.views.timeInfoViewController && scDisplay.deck > 0
                    ? PlanckGUI.views.timeInfoViewController.timeInfoViews[scDisplay.deck - 1] : null
                readonly property bool timeElapsed: !!(timeView && timeView.flipped)
                readonly property var timeModeTr: root.scTr("/Client/Preferences/Profile/Application/TimeDisplayMode")
                readonly property bool timeDynamic: !!(timeModeTr && timeModeTr.index === 0)
                readonly property real totalMs: (scDisplay.sample && scDisplay.sample.durationMs) || (scDisplay.meta && scDisplay.meta.durationMs) || 0
                readonly property string timeText: {
                    if (!loaded || !(totalMs > 0)) return ""
                    const pos = Math.max(0, Math.min(totalMs, scDisplay.position))
                    const raw = timeElapsed ? pos : Math.max(0, totalMs - pos)
                    const rate = timeDynamic ? Math.max(0.01, 1 + pitchVal / 100) : 1
                    const sec = Math.floor(raw / (rate * 1000))
                    const h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60), s = sec % 60
                    const pfx = timeElapsed ? "" : "-"
                    return pfx + (h > 0 ? h + ":" + (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s : m + ":" + (s < 10 ? "0" : "") + s)
                }
                readonly property var keyModeTr: root.scTr("/Client/Preferences/Profile/Application/KeyDisplayMode")
                readonly property int keyModeIdx: keyModeTr && keyModeTr.index !== undefined ? keyModeTr.index : 3
                readonly property var colorizeKeyTr: root.scTr("/Client/Preferences/Profile/Application/ColorizeKey")
                readonly property bool colorizeKey: !colorizeKeyTr || colorizeKeyTr.state
                readonly property string rawKey: {
                    const sk = scDisplay.sample && scDisplay.sample.keyName || ""
                    if (sk === "-") return ""
                    return sk || (scDisplay.meta && scDisplay.meta.keyName) || ""
                }
                readonly property string keyText: {
                    if (!rawKey) return "-"
                    const idx = typeof Planck !== "undefined" && Planck && Planck.getKeyIndex ? Planck.getKeyIndex(rawKey) : -1
                    if (idx < 0 || idx >= 24) return rawKey
                    const tables = [
                        ["C","Am","G","Em","D","Bm","A","F#m","E","C#m","B","G#m","F#","D#m","C#","A#m","G#","Fm","D#","Cm","A#","Gm","F","Dm"],
                        ["C","Am","G","Em","D","Bm","A","Gbm","E","Dbm","B","Abm","Gb","Ebm","Db","Bbm","Ab","Fm","Eb","Cm","Bb","Gm","F","Dm"],
                        ["1d","1m","2d","2m","3d","3m","4d","4m","5d","5m","6d","6m","7d","7m","8d","8m","9d","9m","10d","10m","11d","11m","12d","12m"],
                        ["8B","8A","9B","9A","10B","10A","11B","11A","12B","12A","1B","1A","2B","2A","3B","3A","4B","4A","5B","5A","6B","6A","7B","7A"]
                    ]
                    const tbl = tables[keyModeIdx] || tables[3]
                    return tbl[idx] || rawKey
                }
                readonly property color keyColor: keyText !== "-" && colorizeKey && root && root.getColorForKey
                    ? root.getColorForKey(keyText, Style.font01Color)
                    : (keyLock ? Style.active01Color : Style.font01Color)
                RowLayout {
                    visible: !scDisplay.performance
                    anchors.fill: parent
                    spacing: scHeader.splitMain || scHeader.splitMini ? 16 : 8
                    Item {
                        Layout.fillHeight: true
                        Layout.minimumWidth: height
                        Layout.maximumWidth: height
                        Image {
                            id: scCover
                            anchors.fill: parent
                            antialiasing: true
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                            source: scHeader.artUrl
                        }
                    }
                    ColumnLayout {
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        spacing: 0
                        RowLayout {
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            spacing: 8
                            Layout.bottomMargin: scHeader.hasBottomRow ? 4 : 0
                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.rightMargin: 8
                                spacing: 0
                                EngineXEmbedded.TrackDisplayText {
                                    id: scTitleDisplay
                                    respectHideTitleArtist: true
                                    filename: scHeader.fileName
                                    title: scHeader.rawTitle
                                    providerName: ""
                                }
                                Text {
                                    objectName: "Deck_Title"
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    elide: Text.ElideRight
                                    font: scHeader.splitMain ? Style.fontDisplay : scHeader.groupedMain ? Style.fontH1 : Style.fontH0
                                    color: Style.font02Color
                                    text: scHeader.loaded ? (scTitleDisplay.hideTitleArtist ? "" : (scTitleDisplay.display || scHeader.rawTitle)) : scHeader.deckLabel
                                    textFormat: Text.PlainText
                                    verticalAlignment: Text.AlignVCenter
                                }
                                Text {
                                    objectName: "Deck_Artist"
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    visible: !scHeader.loaded || (!scHeader.hasBottomRow && !scTitleDisplay.hideTitleArtist && !scTitleDisplay.shouldShowFilename && scHeader.artistName.length > 0)
                                    elide: Text.ElideRight
                                    font: scHeader.splitMain ? Style.fontH1 : Style.fontH3
                                    color: Style.font01Color
                                    text: scHeader.loaded ? (scTitleDisplay.hideTitleArtist || scTitleDisplay.shouldShowFilename ? "" : scHeader.artistName) : "No Track Loaded"
                                    textFormat: Text.PlainText
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                            RowLayout {
                                Layout.preferredHeight: 26
                                spacing: 0
                                visible: scHeader.loaded
                                Layout.bottomMargin: 3
                                Layout.topMargin: 3
                                RowLayout {
                                    visible: scHeader.splitMini
                                    Layout.fillHeight: true
                                    Layout.rightMargin: 16
                                    spacing: 0
                                    AutoLoop {
                                        Layout.fillWidth: false
                                        Layout.preferredWidth: 52
                                        Layout.rightMargin: 4
                                        deckIndex: scDisplay.deck
                                        view: scHeader.dv ? scHeader.dv.autoLoopView : null
                                        spacing: 4
                                        iconWidth: 16
                                        iconHeight: 10
                                        textFont: Style.fontH3
                                    }
                                    BeatJump {
                                        Layout.fillWidth: false
                                        Layout.preferredWidth: 64
                                        view: scHeader.dv ? scHeader.dv.beatJumpView : null
                                        deckIndex: scDisplay.deck
                                        spacing: 4
                                        iconWidth: 16
                                        iconHeight: 10
                                        textFont: Style.fontH3
                                        visible: Config.audio.deck.hasBeatJump
                                    }
                                    EngineXEmbedded.JP07SyncIndicator {
                                        Layout.fillWidth: false
                                        Layout.preferredHeight: 24
                                        Layout.minimumWidth: 160
                                        Layout.preferredWidth: 160
                                        Layout.maximumWidth: 160
                                        Layout.leftMargin: 4
                                        Layout.rightMargin: 4
                                        deckIndex: scDisplay.deck
                                        isMaster: scHeader.isLead
                                    }
                                    Item {
                                        Layout.alignment: Qt.AlignVCenter
                                        Layout.preferredHeight: 22
                                        Layout.minimumWidth: 112
                                        Layout.preferredWidth: 112
                                        Layout.maximumWidth: 112
                                        Layout.leftMargin: 2
                                        Layout.rightMargin: 2
                                        clip: true
                                        Row {
                                            anchors.fill: parent
                                            readonly property var info: scDisplay.cueInfo
                                            visible: info !== null && root.scCueCountdown
                                            spacing: 4
                                            Rectangle { width: 3; height: 14; radius: 1; anchors.verticalCenter: parent.verticalCenter; color: parent.info ? parent.info.color : "transparent" }
                                            Text { width: Math.max(0, Math.min(Math.ceil(implicitWidth) + 2, parent.width - Math.ceil(scCueCountTextSplit.implicitWidth) - 12)); anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; font: Style.fontH3; color: Style.font01Color; visible: text !== "" && parent.width - Math.ceil(scCueCountTextSplit.implicitWidth) >= 28; text: parent.info ? parent.info.label : "" }
                                            Text { id: scCueCountTextSplit; anchors.verticalCenter: parent.verticalCenter; font: Style.fontH3; color: parent.info && parent.info.urgent ? "#ff9f1c" : Style.font02Color; text: parent.info ? parent.info.text : "" }
                                        }
                                    }
                                    SpeedInfo {
                                        Layout.leftMargin: 4
                                        speedState: scHeader.pitchVal
                                        speedRange: scHeader.rangeStr
                                        speedRangeTextWidth: 0
                                        speedRangeTextHorizontalAlignment: Text.AlignRight
                                        speedStateTextWidth: 0
                                        speedStateTextHorizontalAlignment: Text.AlignRight
                                        columnSpacing: 8
                                        flat: true
                                    }
                                }
                                Item {
                                    id: scTimeSlot
                                    objectName: "Deck_TimeInfo"
                                    Layout.fillHeight: true
                                    Layout.rightMargin: scHeader.splitMain ? 40 : 16
                                    implicitWidth: scTimeText.implicitWidth
                                    Text {
                                        id: scTimeText
                                        objectName: "Deck_TimeInfo_TextItem"
                                        anchors.centerIn: parent
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignBottom
                                        textFormat: Text.PlainText
                                        font: scHeader.splitMain ? Style.fontDisplay : scHeader.splitMini ? Style.fontTitle : Style.fontH0
                                        color: scHeader.timeText !== "" ? Style.font02Color : Style.font01Color
                                        text: scHeader.timeText
                                    }
                                }
                                Rectangle { width: 1; height: scHeader.splitMain || scHeader.splitMini ? 56 : scHeader.groupedMain ? 32 : 20; Layout.alignment: Qt.AlignVCenter; color: Style.surface03Color }
                                Item {
                                    id: scKeyItem
                                    objectName: "KeyInfo"
                                    Layout.fillHeight: true
                                    readonly property int horizontalSpacing: scHeader.splitMain ? 36 : 18
                                    readonly property int internalSpacing: 5
                                    Layout.preferredWidth: horizontalSpacing * 2 + scKeyText.width + scKeyIcon.width + 4
                                    RowLayout {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 0
                                        Item { Layout.fillWidth: true; Layout.preferredHeight: 1 }
                                        Text {
                                            id: scKeyText
                                            text: scHeader.keyText
                                            font: scHeader.splitMain ? Style.fontDisplay : scHeader.splitMini ? Style.fontTitle : Style.fontH0
                                            Layout.alignment: Qt.AlignBaseline
                                            Layout.topMargin: scKeyMetrics.height % 2 ? 0 : 1
                                            color: scHeader.keyColor
                                            readonly property int pixelHeight: font.pixelSize
                                            TextMetrics {
                                                id: scKeyMetrics
                                                font: scKeyText.font
                                                text: scHeader.keyText
                                            }
                                        }
                                        Item { Layout.preferredWidth: scKeyItem.internalSpacing; Layout.preferredHeight: 1 }
                                        EngineXEmbedded.ColoredImage {
                                            id: scKeyIcon
                                            source: scHeader.splitMain ? "qrc:/Skins/UIKit/Icons/KeyLock.png" : "qrc:/Skins/UIKit/Icons/KeyLock2.png"
                                            color: scHeader.keyLock ? scKeyText.color : Style.disabled01Color
                                            property real scale: (scKeyText.pixelHeight * 0.75) / src.implicitHeight
                                            implicitHeight: src.implicitHeight * scale
                                            implicitWidth: src.implicitWidth * scale
                                            Layout.bottomMargin: scKeyIcon.implicitHeight % 2 ? 2 : 3
                                        }
                                        Item { Layout.fillWidth: true; Layout.preferredHeight: 1 }
                                    }
                                }
                                Rectangle { width: 1; height: scHeader.splitMain || scHeader.splitMini ? 56 : scHeader.groupedMain ? 32 : 20; Layout.alignment: Qt.AlignVCenter; color: Style.surface03Color }
                                Item {
                                    objectName: "PerformanceView_Deck_BpmInfo"
                                    Layout.leftMargin: 16
                                    Layout.preferredWidth: scHeader.splitMain ? 184 : scHeader.splitMini ? 148 : scHeader.groupedMain ? 104 : 88
                                    Layout.minimumWidth: scShadowBpm.displayWidth
                                    Layout.fillHeight: true
                                    Item {
                                        id: scShadowBpmSlot
                                        width: scShadowBpm.displayWidth
                                        height: scShadowBpm.implicitHeight
                                        anchors.centerIn: parent
                                        EngineXEmbedded.Bpm {
                                            id: scShadowBpm
                                            deckIndex: scDisplay.deck
                                            deckLoaded: scHeader.loaded
                                            songAnalyzed: bpmValue > 0
                                            externalBpm: true
                                            decimalPlaces: typeof root !== "undefined" && root && root.scBpmDecimals === 1 ? 1 : 2
                                            bpmValue: {
                                                const s = scDisplay.sample, m = scDisplay.meta
                                                return s ? s.currentBpm || (s.bpm || (m && m.bpm) || 0) * (1 + (s.pitch || 0) / 100) : 0
                                            }
                                            fractionSeparator: "."
                                            emptyIntegral: "-"
                                            animateWhenUnanalysed: false
                                            font: Style.makeFont(Style.fontDisplay.family, scHeader.splitMain ? 72 : scHeader.splitMini ? 48 : 36, Font.Normal)
                                            fractionFont: font
                                            color: scHeader.isSync ? Style.active01Color : Style.font02Color
                                            fractionColor: color
                                            fractionalBottomMargin: 0
                                        }
                                    }
                                }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            visible: scHeader.loaded && scHeader.hasBottomRow
                            AutoLoop {
                                Layout.fillWidth: false
                                Layout.alignment: Qt.AlignLeft
                                Layout.preferredWidth: 52
                                deckIndex: scDisplay.deck
                                view: scHeader.dv ? scHeader.dv.autoLoopView : null
                                spacing: 4
                                iconWidth: 16
                                iconHeight: 10
                                textFont: Style.fontH3
                            }
                            BeatJump {
                                Layout.fillWidth: false
                                view: scHeader.dv ? scHeader.dv.beatJumpView : null
                                deckIndex: scDisplay.deck
                                spacing: 4
                                iconWidth: 16
                                iconHeight: 10
                                textFont: Style.fontH3
                                Layout.preferredWidth: 64
                                Layout.alignment: Qt.AlignLeft
                                visible: Config.audio.deck.hasBeatJump
                            }
                            Rectangle { width: 1; height: 18; Layout.alignment: Qt.AlignVCenter; color: Style.surface03Color }
                            EngineXEmbedded.JP07SyncIndicator {
                                Layout.preferredHeight: 24
                                Layout.fillWidth: false
                                Layout.minimumWidth: 135
                                Layout.preferredWidth: 135
                                Layout.maximumWidth: 135
                                Layout.alignment: Qt.AlignCenter
                                deckIndex: scDisplay.deck
                                isMaster: scHeader.isLead
                            }
                            Rectangle { width: 1; height: 18; Layout.alignment: Qt.AlignVCenter; color: Style.surface03Color }
                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredHeight: 22
                                Layout.fillWidth: true
                                Layout.minimumWidth: 50
                                Layout.preferredWidth: 100
                                Layout.leftMargin: 3
                                Layout.rightMargin: 2
                                clip: true
                                Row {
                                    objectName: "EngineX_ShadowCueCountdown"
                                    anchors.fill: parent
                                    readonly property var info: scDisplay.cueInfo
                                    visible: info !== null && root.scCueCountdown
                                    spacing: 4
                                    Rectangle { width: 3; height: 14; radius: 1; anchors.verticalCenter: parent.verticalCenter; color: parent.info ? parent.info.color : "transparent" }
                                    Text { width: Math.max(0, Math.min(Math.ceil(implicitWidth) + 1, parent.width - Math.ceil(scCueCountText1.implicitWidth) - 11)); anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; font: Style.fontH3; color: Style.font01Color; visible: text !== "" && parent.width - Math.ceil(scCueCountText1.implicitWidth) >= 24; text: parent.info ? parent.info.label : "" }
                                    Text { id: scCueCountText1; anchors.verticalCenter: parent.verticalCenter; font: Style.fontH3; color: parent.info && parent.info.urgent ? "#ff9f1c" : Style.font02Color; text: parent.info ? parent.info.text : "" }
                                }
                            }
                            SoftTakeoverIndicators {
                                iconWidth: 14
                                iconHeight: 10
                                flow: Flow.LeftToRight
                                spacing: -4
                                speedOffsetIsUp: false
                                speedOffsetIsDown: false
                            }
                            SpeedInfo {
                                Layout.fillHeight: true
                                speedState: scHeader.pitchVal
                                speedRange: scHeader.rangeStr
                                speedRangeTextFont: Style.fontH1
                                speedRangeTextWidth: 0
                                speedRangeTextHorizontalAlignment: Text.AlignRight
                                speedStateTextFont: Style.fontH1
                                speedStateTextWidth: 0
                                speedStateTextHorizontalAlignment: Text.AlignRight
                                textLayoutAlignment: Qt.AlignRight | Qt.AlignVCenter
                                columnSpacing: 8
                                flat: true
                            }
                        }
                    }
                }
                RowLayout {
                    visible: scDisplay.performance && scHeader.loaded
                    anchors.fill: parent
                    spacing: 0
                    AutoLoop {
                        Layout.fillWidth: false
                        Layout.fillHeight: true
                        Layout.preferredWidth: 52
                        Layout.rightMargin: 4
                        view: scHeader.dv ? scHeader.dv.autoLoopView : null
                        spacing: 4
                        iconWidth: 16
                        iconHeight: 10
                        textFont: Style.fontH3
                    }
                    BeatJump {
                        Layout.fillWidth: false
                        Layout.fillHeight: true
                        Layout.preferredWidth: 64
                        view: scHeader.dv ? scHeader.dv.beatJumpView : null
                        deckIndex: scDisplay.deck
                        spacing: 4
                        iconWidth: 16
                        iconHeight: 10
                        textFont: Style.fontH3
                        visible: Config.audio.deck.hasBeatJump
                    }
                    Rectangle { Layout.fillHeight: true; Layout.topMargin: 2; Layout.bottomMargin: 2; width: 1; color: Style.surface03Color; visible: !scHeader.perfSplitMain }
                    Item { Layout.fillWidth: true; visible: scHeader.perfSplitMain }
                    EngineXEmbedded.JP07SyncIndicator {
                        Layout.fillWidth: false
                        Layout.preferredHeight: 24
                        Layout.minimumWidth: 164
                        Layout.preferredWidth: 164
                        Layout.maximumWidth: 164
                        Layout.leftMargin: 6
                        Layout.rightMargin: 6
                        Layout.alignment: Qt.AlignCenter
                        leadTextFont: scHeader.perfSplitMain ? Style.fontTitle : Style.fontH3
                        deckIndex: scDisplay.deck
                        isMaster: scHeader.isLead
                    }
                    Rectangle { Layout.fillHeight: true; Layout.topMargin: 2; Layout.bottomMargin: 2; width: 1; color: Style.surface03Color; visible: !scHeader.perfSplitMain }
                    Item {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredHeight: 22
                        Layout.minimumWidth: 112
                        Layout.preferredWidth: 112
                        Layout.maximumWidth: 112
                        Layout.leftMargin: 2
                        Layout.rightMargin: 2
                        clip: true
                        Row {
                            objectName: "EngineX_ShadowCueCountdown"
                            anchors.fill: parent
                            readonly property var info: scDisplay.cueInfo
                            visible: info !== null && root.scCueCountdown
                            spacing: 4
                            Rectangle { width: 3; height: 14; radius: 1; anchors.verticalCenter: parent.verticalCenter; color: parent.info ? parent.info.color : "transparent" }
                            Text { width: Math.max(0, Math.min(Math.ceil(implicitWidth) + 2, parent.width - Math.ceil(scCueCountText2.implicitWidth) - 12)); anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; font: Style.fontH3; color: Style.font01Color; visible: text !== "" && parent.width - Math.ceil(scCueCountText2.implicitWidth) >= 24; text: parent.info ? parent.info.label : "" }
                            Text { id: scCueCountText2; anchors.verticalCenter: parent.verticalCenter; font: Style.fontH3; color: parent.info && parent.info.urgent ? "#ff9f1c" : Style.font02Color; text: parent.info ? parent.info.text : "" }
                        }
                    }
                    Item { Layout.fillWidth: true }
                    SoftTakeoverIndicators {
                        Layout.alignment: Qt.AlignCenter
                        Layout.leftMargin: 4
                        Layout.rightMargin: scHeader.perfSplitMain ? 6 : 4
                        iconWidth: scHeader.perfSplitMain ? 24 : 16
                        iconHeight: scHeader.perfSplitMain ? 16 : 12
                        flow: Flow.LeftToRight
                        spacing: -4
                        speedOffsetIsUp: false
                        speedOffsetIsDown: false
                    }
                    SpeedInfo {
                        Layout.fillHeight: true
                        speedState: scHeader.pitchVal
                        speedRange: scHeader.rangeStr
                        speedRangeTextFont: scHeader.perfSplitMain ? Style.fontTitle : Style.fontH1
                        speedRangeTextWidth: 0
                        speedRangeTextColor: scHeader.perfSplitMain ? Style.font02Color : Style.font01Color
                        speedRangeTextHorizontalAlignment: Text.AlignRight
                        speedStateTextFont: scHeader.perfSplitMain ? Style.fontTitle : Style.fontH1
                        speedStateTextWidth: 0
                        speedStateTextColor: Style.font02Color
                        speedStateTextHorizontalAlignment: Text.AlignRight
                        textLayoutAlignment: Qt.AlignCenter
                        separatorHeight: scHeader.perfSplitMain ? 32 : 0
                        columnSpacing: scHeader.perfSplitMain ? 12 : 8
                        flat: true
                    }
                }
            } }
        }
        // Covers remote Stems, needle-drop, grid editing and transport touch targets;
        // only presses inside the shadow header's time display flip Elapsed/Remaining.
        MouseArea { objectName: "EngineX_ShadowBlocker"; anchors.fill: parent; acceptedButtons: Qt.AllButtons; preventStealing: true; function handlePress(x, y) { return !scDisplay.graphical && typeof scHeaderLoader !== "undefined" && scHeaderLoader.item ? scHeaderLoader.item.tryFlipTime(x, y) : false } onPressed: function(mouse) { handlePress(mouse.x, mouse.y) }; onWheel: function(wheel) { wheel.accepted = true } }
    }
}
