import QtQuick 2.12
import Planck 1.0

import EngineOS.UI.Style 1.0
import "../Entries"
import "../Entries/Base"
import "../Base"

FlickableTabContent {
    content: [
        PrefsButtonEntry {
            text: "Click to Restart and Load Changes"
            buttonText: (Math.scI18n ? Math.scI18n.t("Restart") : "Restart")
            buttonVisible: true
            onClicked: {
                Planck.quit(QuitReasons.FeatureUnlocked)
            }
        },
        PrefsButtonEntry {
            text: "Click to Reload UI"
            buttonText: (Math.scI18n ? Math.scI18n.t("Reload") : "Reload")
            buttonVisible: true
            onClicked: {
                PlanckGUI.loadPlanckUI()
            }
        },
        PrefsHeadline {
            visible: unreleasedFeatureList.visible && unreleasedFeatureList.count > 0
            text: "UNRELEASED FEATURES"
        },
        Repeater {
            id: unreleasedFeatureList
            model: Planck.getUnreleasedFeatureList()
            visible: Planck.isInternalBuild()

            TwoStateTranslatorSwitchEntry {
                readonly property string path: "/Feature/Unreleased/" + modelData
                text: modelData
                textColor: Planck.getProperty(path + "/Flag").translator.state
                    ? Style.systemGreen01Color
                    : Style.systemRed01Color
                prop: Planck.getProperty(path + "/Switch")

                Rectangle {
                    visible: unreleasedLicense.text.length > 0
                    anchors {
                        right: parent.right
                        rightMargin: 163
                        verticalCenter: parent.verticalCenter
                    }
                    width: 60
                    height: 35
                    color: Style.surface02Color

                    Text {
                        id: unreleasedLicense
                        readonly property var lock: Planck.getProperty("/Feature/SKU/" + text).translator
                        readonly property var sku: Planck.getProperty(path + "/SKU").translator
                        anchors.centerIn: parent
                        text: sku ? sku.string : ""
                        color: !lock
                            ? Style.font01Color
                            : lock.state
                              ? Style.systemRed01Color
                              : Style.systemGreen01Color
                    }
                }
            }
        },
        PrefsHeadline {
            visible: releasableFeatureList.visible && releasableFeatureList.count > 0
            text: "RELEASABLE FEATURES (READ-ONLY)"
        },
        Repeater {
            id: releasableFeatureList
            model: Planck.getReleasableFeatureList()
            visible: Planck.isInternalBuild()

            SwitchEntry {
                readonly property string path: "/Feature/Releasable/" + modelData
                text: modelData
                textColor: Planck.getProperty(path + "/Flag").translator.state
                    ? Style.systemGreen01Color
                    : Style.systemRed01Color
                checkedExternally: Planck.getProperty(path + "/Switch").translator.state
                onClicked: {
                }

                Rectangle {
                    visible: releasableLicense.text.length > 0
                    anchors {
                        right: parent.right
                        rightMargin: 163
                        verticalCenter: parent.verticalCenter
                    }
                    width: 60
                    height: 35
                    color: Style.surface02Color

                    Text {
                        id: releasableLicense
                        readonly property var lock: Planck.getProperty("/Feature/SKU/" + text).translator
                        readonly property var sku: Planck.getProperty(path + "/SKU").translator
                        anchors.centerIn: parent
                        text: sku ? sku.string : ""
                        color: !lock
                            ? Style.font01Color
                            : lock.state
                              ? Style.systemRed01Color
                              : Style.systemGreen01Color
                    }
                }
            }
        },
        PrefsHeadline {
            visible: releasedFeatureList.count > 0
            text: "RELEASED FEATURES (READ-ONLY)"
        },
        Repeater {
            id: releasedFeatureList
            model: Planck.getReleasedFeatureList()

            PrefsValueEntry {
                readonly property string path: "/Feature/Released/" + modelData
                readonly property var lock: Planck.getProperty("/Feature/SKU/" + value).translator
                text: modelData
                textColor: Planck.getProperty(path + "/Flag").translator.state
                    ? Style.systemGreen01Color
                    : Style.systemRed01Color
                value: Planck.getProperty(path + "/SKU").translator
                    ? Planck.getProperty(path + "/SKU").translator.string
                    : ""
                textItem.color: !lock
                    ? Style.font01Color
                    : lock.state
                      ? Style.systemRed01Color
                      : Style.systemGreen01Color
            }
        }
    ]
}
