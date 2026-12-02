import QtQuick 2.15

import EngineOS.UI.CompositeControls 1.0
import Planck 1.0

MediaDeckInfo {
    id: deckInfo
    objectName: "LineInDeck_Info"

    iconurl: "qrc:/Skins/UIKit/Icons/LineIn.png"

    title: (Math.scI18n ? Math.scI18n.t("Line In") : "Line In")
    subTitle: ""
    playEnabled: false
    isPlaying: true
    progressBarLeftText: ""
    progressBarRightText: ""
}
