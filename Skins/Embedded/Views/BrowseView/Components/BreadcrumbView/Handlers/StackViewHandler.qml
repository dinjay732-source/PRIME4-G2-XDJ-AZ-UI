import QtQuick 2.4
import QtQuick.Controls 2.12

Item {
    id: stackViewHandler

    property Item breadcrumbView
    property StackView stackView

    readonly property string titleOrRootModelIndexOrModelOrPath: breadcrumbView.title +
        breadcrumbView.rootModelIndex +
        breadcrumbView.model +
        breadcrumbView.path

    onVisibleChanged: handleVisibilityChange()
    onEnabledChanged: handleEnabledChange()
    onTitleOrRootModelIndexOrModelOrPathChanged: handleTitleOrPathChange()

    function handleVisibilityChange() {
        if (breadcrumbView.visible && breadcrumbView.initializeWhenVisible) {
            updateStackView()
        }
    }

    function handleEnabledChange() {
        if (breadcrumbView.enabled && breadcrumbView.updateContentWhenEnabled) {
            breadcrumbView.updateContentWhenEnabled = false
            breadcrumbView.currentModelIndexChanged()
            breadcrumbView.contentUpdateOnEnabled()
        }
    }

    function handleTitleOrPathChange() {
        invalidate()

        if (!!breadcrumbView.title &&
            !!breadcrumbView.rootModelIndex &&
            !!breadcrumbView.model &&
            !!breadcrumbView.rememberLocationViewId &&
            !!breadcrumbView.path)
            breadcrumbView.isRememberLocationViewReloaded = true
    }

    function invalidate() {
        breadcrumbView.initialized = false
        updateStackView()
    }

    function updateStackView() {
        if (!breadcrumbView.initialized &&
            ((breadcrumbView.initializeWhenVisible && breadcrumbView.visible) ||
                !breadcrumbView.initializeWhenVisible)) {
            breadcrumbView.initialized = true
            // Using .clear() causes a use after free race condition
            stackView.pop(null, StackView.Immediate)
            if (breadcrumbView.title.length > 0) {
                stackView.replace(
                    stackView.stackViewDelegate,
                    {
                        name: breadcrumbView.title,
                        path: breadcrumbView.path,
                        model: breadcrumbView.createModelComponent(
                            breadcrumbView,
                            breadcrumbView.model,
                            breadcrumbView.rootModelIndex
                        ),
                        scOwnsModel: true,
                        currentRowIndex: breadcrumbView.defaultIndex,
                        defaultRowIndex: breadcrumbView.defaultIndex,
                    },
                    StackView.Immediate
                )
            }
        }
    }
}
