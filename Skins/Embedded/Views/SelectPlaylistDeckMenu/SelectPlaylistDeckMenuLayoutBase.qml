import QtQuick 2.0
import airQuick 1.0
import EngineOS.UI.Style 1.0

import Common
import "../../Items/Base"

OverlayBase {
    id: menu
	pShow: Planck.getProperty("/GUI/ShowSelectPlaylistDeckMenu")
	onShownChanged: {
		const selection = PlanckGUI.views.playlistDeck ? PlanckGUI.views.playlistDeck.selectDeck : null
		if(!shown && selection && selection.isOpen) selection.close()
	}

    AIRMouseEventBlocker {
        anchors.fill: parent
        onPressed: PlanckGUI.views.playlistDeck.selectDeck.close()
    }

    Rectangle {
        anchors.fill: parent
        color: Style.opaqueBase01Color
    }
}
