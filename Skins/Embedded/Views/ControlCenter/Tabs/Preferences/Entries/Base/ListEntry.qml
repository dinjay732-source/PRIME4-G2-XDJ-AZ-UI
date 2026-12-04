import QtQuick 2.12
import QtQuick.Controls.Basic 2.12 as QuickControls
import EngineOS.UI.Controls 1.0
import EngineOS.UI.Style 1.0

PrefsEntry {
    id: entry

    property real spacing: 0
    property int entryWidth: narrow
        ? PrefsComponentSizes.ListEntryButton.Small
        : PrefsComponentSizes.ListEntryButton.Default
    property int rightMargin: 24

    property var values
    property var currentValue
    signal selected(int index)

    function scEstTextPx(s) {
        const t = String(s || "")
        let w = 0
        for (let i = 0; i < t.length; ++i) w += t.charCodeAt(i) > 0x2e7f ? 20 : 10.5
        return Math.ceil(w)
    }
    readonly property int scCount: entry.values ? entry.values.length : 0
    readonly property real scAvailWidth: Math.max(180, entry.width - Math.min(entry.width * 0.44, entry.scLabelWidth + 44) - entry.rightMargin)
    readonly property real scFixedRowWidth: scCount * entry.entryWidth + Math.max(0, scCount - 1) * entry.spacing
    readonly property real scCompactRowWidth: {
        if (!entry.values || !scCount) return 0
        let sum = Math.max(0, scCount - 1) * entry.spacing
        for (let i = 0; i < scCount; ++i) {
            const raw = entry.values[i]
            const lbl = (typeof root !== "undefined" && root && root.scT) ? root.scT(raw) : raw
            sum += Math.max(54, scEstTextPx(lbl) + 28)
        }
        return sum
    }
    readonly property bool scUseSpinBox: scCount > 8 || (narrow && scCount > 4) || (scFixedRowWidth > scAvailWidth && scCompactRowWidth > scAvailWidth)
    readonly property bool scCompactRow: !scUseSpinBox && scFixedRowWidth > scAvailWidth
    scRightReserve: entry.width > 0 ? Math.min(entry.width * 0.62, (scUseSpinBox ? Math.min(340, Math.max(220, Math.floor(scAvailWidth))) : (scCompactRow ? scCompactRowWidth : scFixedRowWidth)) + 16) : 0
    property int style: scUseSpinBox ? ListEntryStyles.Style.SpinBox : ListEntryStyles.Style.Row

    property int defaultIndex: -1

    Loader {
        anchors {
            verticalCenter: parent.verticalCenter
            right: parent.right
            rightMargin: entry.rightMargin
        }
        height: parent.height
        sourceComponent: {
            switch (entry.style) {
                case ListEntryStyles.Style.Row:
                    return entry.row
                case ListEntryStyles.Style.SpinBox:
                    return entry.spinBox
            }
        }
    }

    property Component row: Component {
        Row {
            id: control
            height: parent.height
            spacing: entry.spacing

            QuickControls.ButtonGroup {
                buttons: control.children
                exclusive: defaultIndex === -1
            }

            Repeater {
                id: repeater
                model: entry.values

                Button {
                    objectName: "ListEntryButton"
                    function isSelected(value) {
                        if (typeof entry.currentValue === "string") {
                            return entry.currentValue === value
                        }
                        return entry.currentValue && entry.currentValue.includes(value)
                    }
					text: root.scT(modelData)
                    anchors.verticalCenter: parent.verticalCenter
                    width: entry.scCompactRow ? Math.max(54, Math.ceil(implicitWidth)) : entry.entryWidth
                    down: pressed || isSelected(modelData) // using checked instead does not update the binding correctly
                    onClicked: {
                        // Required to compare entry.currentValue == text rather than checked
                        // as checked is false in this event handler.
                        if(isSelected(modelData) && entry.defaultIndex >= 0) {
                            entry.selected(entry.defaultIndex)
                        } else {
                            entry.selected(index)
                        }
                    }
                    visible: text.length > 0
                    opacity: enabled ? 1.0 : 0.3
                }
            }
        }
    }

    property Component spinBox: Component {
        QuickControls.SpinBox {
            id: control
            width: Math.min(340, Math.max(220, Math.floor(entry.scAvailWidth)))
            height: parent.height
            font: Style.fontH2
            value: valueFromText(entry.currentValue)
            onValueModified: entry.selected(value)
            from: 0
            to: Math.max(0, entry.values.length - 1)
            wrap: true
            textFromValue: function (value) {
                if (entry.values[value] === "") {
                    return "None"
                }
                return entry.values[value]
            }
            valueFromText: function (text) {
                if (text === undefined || text === null) return 0
                const needle = String(text).toLowerCase()
                for (let i = 0; i < entry.values.length; ++i) {
                    if (String(entry.values[i]).toLowerCase() === needle) {
                        return i
                    }
                }
                return value
            }
            background: null
            contentItem: Item {
                Text {
                    objectName: "valueItem"
                    x: 56
                    width: Math.max(80, parent.width - 112)
                    height: parent.height
                    elide: Text.ElideRight
					text: root.scT(control.textFromValue(control.value, control.locale))
                    font: control.font
                    color: Style.font01Color
                    horizontalAlignment: Qt.AlignHCenter
                    verticalAlignment: Qt.AlignVCenter
                }
            }
            down.indicator: Rectangle {
                objectName: "decButton"
                x: 0
                width: 48
                anchors {
                    top: parent.top
                    bottom: parent.bottom
                    margins: 8
                }
                color: Style.surface03Color

                Text {
                    anchors.fill: parent
                    text: "-"
                    font: Style.fontH0
                    color: {
                        if (!parent.enabled) {
                            Style.disabled01Color
                        } else if (control.down.pressed) {
                            Style.active02Color
                        } else {
                            Style.font01Color
                        }
                    }
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            up.indicator: Rectangle {
                objectName: "incButton"
                x: control.width - width
                width: 48
                anchors {
                    top: parent.top
                    bottom: parent.bottom
                    margins: 8
                }
                color: Style.surface03Color

                Text {
                    anchors.fill: parent
                    text: "+"
                    font: Style.fontH0
                    color: {
                        if (!parent.enabled) {
                            Style.disabled01Color
                        } else if (control.up.pressed) {
                            Style.active02Color
                        } else {
                            Style.font01Color
                        }
                    }
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
