import QtQuick 2.0
import airQuick 1.0
import StateMap 1.0
import Planck 1.0
import EngineOS.UI.CompositeControls 1.0
import "../Items"
import "../Items/MessageBoxes"

// Base class usable for all screens
FocusScope {
    id: embeddedBase

    implicitWidth: (typeof root !== "undefined" && root && root.transformed ? root.transformed.width : planckQuickView.defaultScreenSize.width)
    implicitHeight: (typeof root !== "undefined" && root && root.transformed ? root.transformed.height : planckQuickView.defaultScreenSize.height)

    readonly property string screenGeometryTag: `${PlanckGUI.views.isPortrait ? "_portrait" : PlanckGUI.views.isAspect16x9 ? "_16x9" : ""}`
    readonly property string multiScreenTag: {
        if (planckQuickView.numberOfScreens === 1) return ""
        if (planckQuickView.isLeftScreen) return "_left"
        if (planckQuickView.isRightScreen) return "_right"
        return "_center"
    }
    property url splashScreenImageLocation: Qt.resolvedUrl(
        `../img/SplashScreen${screenGeometryTag}${multiScreenTag}.png`
    )

    property alias baseDialogsComponent: baseDialogsLoader.sourceComponent
    readonly property bool dialogOpen: (baseDialogsLoader.item && baseDialogsLoader.item.dialogOpen) ||
        additionalOpenDialogs
    property bool additionalOpenDialogs: false

    property point sourceScreenViewOffset: Qt.point(0, 0)

    readonly property QObjProperty pCollections: Planck.getProperty("/Client/Librarian/Collections")
    readonly property string currentCollection: pCollections && pCollections.translator
        ? pCollections.translator.string
        : 0
    readonly property bool currentCollectionIsPreparelist: currentCollection === CollectionNamePreparelist

    readonly property QObjProperty pShowBrowseView: Planck.getProperty("/GUI/ShowBrowseView")
    readonly property bool playerViewVisible: pShowBrowseView.translator
        ? pShowBrowseView.translator.state === false
        : true

    Loader {
        // Overlays for the center screen only should be placed inside EmbeddedBaseDialogs.qml
        id: baseDialogsLoader
        z: 2
        anchors.fill: parent
        sourceComponent: EmbeddedBaseDialogs {
            sourceScreenViewOffset: embeddedBase.sourceScreenViewOffset
        }
    }

    MessageBoxView {
        view: PlanckGUI.views.prompts.getView(planckQuickView.screenLocation)
    }
}
