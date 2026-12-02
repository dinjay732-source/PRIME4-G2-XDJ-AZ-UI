import QtQuick 2.0
import StateMap 1.0

import Common
import "."
import "States"

BasicControlFocusNode {
	StateProperty {
		name: "ScSourceIndex"
		translatorType: 7
	}
	StateProperty {
		name: "ScSourceSelect"
		translatorType: 3
		Component.onCompleted: translator.state = false
	}
    readonly property bool browseViewVisible: Planck.getProperty("/GUI/ShowBrowseView").translator.state
}
