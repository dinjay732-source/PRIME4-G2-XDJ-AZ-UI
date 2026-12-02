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
    readonly property var scFxNames: scFxController ? scFxController.scFxNames : (djFxView ? Array.from(djFxView.effectsNames) : [])
    readonly property int scFxIndex: scFxController ? scFxController.scFxIndex : -1
    readonly property int scFxSelected: scFxController ? scFxController.scFxSelected : -1
    function scFxRegister() { if (scFxController && djFxView) scFxController.djFxView = djFxView }
    onScFxControllerChanged: scFxRegister()
    onDjFxViewChanged: scFxRegister()
    Component.onCompleted: scFxRegister()
    function scFxAccept(index) {
        if (scFxController && scFxController.scFxEnabled) scFxController.scFxAccept(index)
        else if (djFxView) djFxView.selectEffect(index)
    }
    function scFxAbort() {
        if (scFxController) {
            scFxController.scFxStopAutoCommit()
            scFxController.scFxBrowsing = false
            scFxController.scFxIndex = scFxController.scFxSelected
            scFxController.scFxPublishIndex()
        }
        if (djFxView) djFxView.abortSelecting()
    }

    required property EmbeddedDJFxViewInterface djFxView
    required property bool suppressPopups
    onSuppressPopupsChanged: djFxView && djFxView.onSuppressPopups(suppressPopups)

    property bool viewEnabled: Planck.getProperty("/GUI/FxViewEnabled").translator.state

    readonly property bool playerViewVisible: Planck.getProperty("/GUI/ShowBrowseView").translator.state === false

    Button {
        Layout.minimumWidth: 160
        Layout.maximumWidth: 160
        Layout.fillHeight: true
        Layout.leftMargin: 12
        Layout.rightMargin: 12
        Layout.topMargin: 10
        Layout.bottomMargin: 10

        enabled: djFxView && djFxView.selectParameter && djFxView.selectParameter.isTouchable

        contentItem: DJFxTextParameter {
            objectName: `DJFx${djFx.indicator}_Name_Parameter`
            effectActive: djFxView && djFxView.enabled
            parameter: djFxView ? djFxView.selectParameter : null
            text: djFx.scFxSelected >= 0 ? djFx.scFxNames[djFx.scFxSelected].replace(" (PX)", "") : (parameter ? parameter.valueText : "")

            DJFxSelectCarousel {
                objectName: `DJFx${djFx.indicator}_Select_Carousel`
                model: djFx.scFxNames
                index: djFx.scFxIndex >= 0 ? djFx.scFxIndex : (djFxView ? djFxView.selectionIndex : 0)
                onAccepted: result => djFx.scFxAccept(result)
                onRejected: djFx.scFxAbort()
                visible: (Config.device.hasSideScreens || playerViewVisible) &&
                    djFxView &&
                    djFxView.selectionPopoutVisible &&
                    !djFx.suppressPopups
                onVisibleChanged: {
                    current = index // Explicitly breaking the binding, so it's not following
                    djFxView.isSelecting = visible
                }
            }
        }
        onClicked: djFxView && djFxView.selecting()
    }

    FxParameters {
        Layout.fillHeight: true
        model: djFxView ? djFxView.variantParameters : 0
        focused: djFxView.enabled
        indicator: djFx.indicator
    }
}
