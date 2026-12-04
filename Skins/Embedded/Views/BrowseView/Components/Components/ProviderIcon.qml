import QtQuick 2.12
import EngineOS.UI.Style 1.0
import "../../../../Items"

Item {
    width: 24
    height: 24
    visible: image.source != ""

    ColoredImage {
        id: image
        objectName: "Browser_TrackList_ViewDelegate_ProviderIcon"

        anchors.centerIn: parent

        width: 24
        height: src.width > 0 ? (src.height / src.width) * width : 0
        visible: source != ""
        color: Style.icon01Color
        readonly property string scMark: root.scRowIcon(row.modelData.providerIconUri ?? "", row.modelData.providerName || "")
        useOriginal: scMark !== ""
        source: scMark !== "" ? scMark : (row.modelData.providerIconUri ?? "")
    }
}
