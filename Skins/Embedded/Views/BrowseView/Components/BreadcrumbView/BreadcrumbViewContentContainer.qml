import QtQuick 2.0
import Planck 1.0
import EngineOS.UI.Style 1.0
import "../"

Rectangle {
    id: contentContainer
    property alias missingContentText: missingContentText.text
    property alias updatingHint: updatingHint.text
    property Item breadcrumbView
    property alias stackView: stackView
    property BreadcrumbViewHeader header
    property bool footerLoaderIsVisible
    property var footerLoaderTopAnchorLine

    anchors {
        top: header.bottom
        left: parent.left
        right: parent.right
        bottom: footerLoaderIsVisible ? footerLoaderTopAnchorLine : parent.bottom
    }

    color: Style.surface01Color

    BreadcrumbStackView {
        id: stackView
        objectName: "Browser_Collection_StackView"
        showScrollBar: breadcrumbView.showScrollBar
    }

    MissingContentText {
        readonly property bool isFetching: breadcrumbView.currentFetchStatus !== UIState.Ready

        id: missingContentText
        verticalMissingContentHintOffset: breadcrumbView.verticalMissingContentHintOffset
        visible: breadcrumbView.rowCount <= 0 && !isFetching
    }

    UpdatingHint {
        id: updatingHint
        anchors {
            horizontalCenter: parent.horizontalCenter
        }
        showSearching: breadcrumbView.streamingSearching
        show: breadcrumbView.fetchingContent || breadcrumbView.streamingUpdating
    }

    RetryingHint {
        anchors.horizontalCenter: parent.horizontalCenter
        show: breadcrumbView.streamingRetrying
		providerName: root.scBrand(Planck.librarianController.streamingInterfaceController.selectedProviderDisplayName)
    }

    Rectangle {
        anchors.top: parent.top
        width: parent.width
        height: 8
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Style.surfaceCast01Color
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }
}
