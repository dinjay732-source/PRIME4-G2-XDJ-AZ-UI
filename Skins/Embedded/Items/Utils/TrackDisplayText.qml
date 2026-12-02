import QtQuick 2.0
import StateMap 1.0

QtObject {
    property string filename
    property string title
    property string providerName
	property bool forceFilename: false
	property bool respectHideTitleArtist: false
	readonly property QObjProperty pHideTitleArtist: Planck.getProperty("/Client/Preferences/HideTitleArtist")
	readonly property bool hideTitleArtist: !!(respectHideTitleArtist && pHideTitleArtist && pHideTitleArtist.translator && pHideTitleArtist.translator.state)

    readonly property QObjProperty pDisplayFilename: Planck.getProperty(
        "/Client/Preferences/Profile/Application/DisplayFileName"
    )
    readonly property bool preferenceDisplayFilename: pDisplayFilename.translator && pDisplayFilename.translator.state

    readonly property string dropboxProviderName: "Dropbox"
    readonly property bool canShowFilename: providerName === "" || providerName === dropboxProviderName
    readonly property bool shouldShowFilename: forceFilename || preferenceDisplayFilename

	readonly property string display: hideTitleArtist ? "" : (shouldShowFilename && canShowFilename ? filename : title)
}
