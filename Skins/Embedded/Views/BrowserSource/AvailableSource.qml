import QtQuick
import Planck

Grid {
	id: availableSource
	objectName: "AvailableSource"

	property int columnCount: 5
	property int cellPadding: 16
	readonly property real cellWidth: width / columnCount
	readonly property real cellHeight: cellWidth
	readonly property real contentHeight: implicitHeight
	property bool interactive: false
	property int currentIndex: -1
	property int scFocusRow: -1
	readonly property int scEffectiveRow: scFocusRow >= 0 ? scFocusRow : currentIndex
	readonly property Item currentItem: scEffectiveRow >= 0 && scEffectiveRow < scRepeater.count ? scRepeater.itemAt(scEffectiveRow) : null

	columns: columnCount
	Repeater {
		id: scRepeater
		model: Planck.librarianController.browserSourceControllerPtr().availableSourceModel()
		delegate: AvailableSourceDelegate {
			visible: model.typeText !== "Streaming" || ["TIDAL", "Tidal", "SoundCloud", "Beatport LINK", "Apple Music"].indexOf(model.name) < 0
			width: availableSource.cellWidth
			height: availableSource.cellHeight
			cellContentWidth: availableSource.cellWidth - availableSource.cellPadding * 2
			cellCcontentHeight: availableSource.cellHeight - availableSource.cellPadding * 2
		}
	}
}
