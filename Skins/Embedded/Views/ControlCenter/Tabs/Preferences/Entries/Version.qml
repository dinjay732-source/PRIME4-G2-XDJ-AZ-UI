import QtQuick 2.12
import QtQuick.Layouts 1.12
import StateMap 1.0
import EngineOS.UI.Style 1.0
import "Base"

PrefsHeadline {
    objectName: "Version"
    readonly property string versionString: PlanckGUI.views.updaterController.currentVersionForDisplay
    readonly property string gitHashString: PlanckGUI.views.updaterController.prettyCurrentVersionHash

    readonly property string displayString: gitHashString.length > 0
        ? "%1 (%2)".arg(versionString).arg(gitHashString)
        : versionString

    color: Style.font01Color
    font: Style.fontH2

    readonly property color grey: Style.font01Color

	wrapMode: Text.WordWrap
	Layout.preferredHeight: implicitHeight
	text: `EngineX OS ${root.scVersion || versionString}${root.scAboutBuildTag() ? ` · ${root.scAboutBuildTag()}` : ""} <font color=\"${grey}\">(github.com/${root.scUpdateRepo})</font>${root.scAccessCode ? `<br><small>${root.scT("Web Console")} ${root.scConsoleUrl}<br>${root.scT("Access Code")} ${root.scAccessCode}${!root.scIsAZ04 && root.scLanStems ? `<br>${String(root.scLanStems).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")}` : ""}</small>` : ""}`

    textFormat: Text.StyledText
    Layout.bottomMargin: PrefsComponentSizes.ColumnSpacings.Wider

    MouseArea {
        anchors.fill: parent
        onClicked: {
            controlCenter.tapSecret()
        }
    }
}
