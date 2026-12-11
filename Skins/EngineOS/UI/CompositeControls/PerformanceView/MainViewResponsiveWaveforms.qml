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
                        onClicked: xdjWaveformTopBar.isAutoCue = !xdjWaveformTopBar.isAutoCue
                    }

                    // Quando A. CUE è spento (grigio), ogni traccia appena caricata parte automaticamente in Play
                    Repeater {
                        model: [1, 2, 3, 4]
                        Item {
                            required property int modelData
                            readonly property var pLoaded: Planck.getProperty("/Engine/Deck" + modelData + "/Track/SongLoaded")
                            Connections {
                                target: parent.pLoaded && parent.pLoaded.translator ? parent.pLoaded.translator : null
                                function onStateChanged() {
                                    if (target.state && !xdjWaveformTopBar.isAutoCue) {
                                        var pPlay = Planck.getProperty("/Engine/Deck" + modelData + "/Play")
                                        if (pPlay && pPlay.translator) pPlay.translator.state = true
                                    }
                                }
                            }
                        }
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

        Waveforms {
            objectName: "MainViewResponsiveWaveforms_Waveforms"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 400

            control: responsiveWaveform.control.waveformController
            showPerformanceLibrary: responsiveWaveform.control.libraryView &&
                responsiveWaveform.control.libraryView.visible
            decksSwapped: responsiveWaveform.scDecksSwapped
            playheadPosition: responsiveWaveform.control.waveformController.playheadPosition.toFixed(4)
            isPortrait: PlanckGUI.views.isPortrait
            deckStyle: responsiveWaveform.deckControl.deckStyle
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
                    function onBottomPadsIndexesChanged() {
                        bottomPads.padsModel = responsiveWaveform.padViewController.bottomPadsIndexes(
                            planckQuickView.screenLocation
                        )
                    }
                }
            }
        }

        Loader {
            id: fxView

            Layout.fillWidth: true
            Layout.minimumHeight: 72
            Layout.maximumHeight: Layout.minimumHeight

            active: control.mainFXView && planckQuickView.isMainScreen
            visible: active && control.mainFXView.visible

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
                function onDeckViewsChanged() {
                    topDecks.deckViewsModel = responsiveWaveform.deckControl.topDeckViews(
                        planckQuickView.screenLocation
                    )
                }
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
                function onDeckViewsChanged() {
                    bottomDecks.deckViewsModel = responsiveWaveform.deckControl.bottomDeckViews(
                        planckQuickView.screenLocation
                    )
                }
            }
        }
    }

    background: Rectangle { color: "#000000" }
}
