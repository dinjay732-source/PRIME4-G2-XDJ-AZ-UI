import QtQuick 2.15
import QtQuick.Controls.Basic 2.15
import UIKit.Elements.Settings 1.0 as ElementsSettings
import UIKit.Style 1.0

ElementsSettings.Entry {
    id: entry

    property var values
    property var currentValues // either a string or an array of strings
    property int defaultIndex: -1
    property int style: values.length > 4 ? ListEntryStyles.Style.SpinBox : ListEntryStyles.Style.Row

    signal valueSelected(int selectedValue)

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
            id: layout
            anchors.right: parent.right
            height: parent.height
            spacing: 8

            ButtonGroup {
                buttons: layout.children
                exclusive: defaultIndex === -1
            }

            Repeater {
                id: repeater
                model: entry.values

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: layout.spacing

                    AbstractButton {
                        id: control
                        objectName: "ListEntryButton"

                        function isSelected(value) {
                            if (typeof entry.currentValues === "string") {
                                return entry.currentValues === value
                            }
                            return entry.currentValues && entry.currentValues.includes(value)
                        }

                        implicitWidth: Math.max(
                            implicitBackgroundWidth + leftInset + rightInset,
                            implicitIndicatorWidth +
                                implicitContentWidth +
                                leftPadding +
                                rightPadding +
                                (implicitContentWidth === 0 ? 0 : spacing)
                        )
                        implicitHeight: Math.max(
                            implicitBackgroundHeight + topInset + bottomInset,
                            implicitContentHeight + topPadding + bottomPadding,
                            implicitIndicatorHeight + topPadding + bottomPadding
                        )

                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: 24
                        rightPadding: 24
                        topPadding: 20
                        bottomPadding: 20
                        width: entry.entryWidth
                        text: Math.scI18n ? Math.scI18n.t(modelData) : modelData
                        visible: text.length > 0
                        opacity: enabled ? 1.0 : 0.3
                        down: pressed || isSelected(modelData) // using checked instead does not update the binding correctly
                        onClicked: {
                            // Required to compare entry.currentValues == text rather than checked
                            // as checked is false in this event handler.
                            if (isSelected(modelData) && entry.defaultIndex >= 0) {
                                entry.valueSelected(entry.defaultIndex)
                            } else {
                                entry.valueSelected(index)
                            }
                        }
                        contentItem: Text {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: control.text
                            color: control.down ? Style.font02Color : Style.disabled01Color
                            Behavior on color {
                                ColorAnimation {
                                    duration: Style.colorAnimationDuration
                                }
                            }
                            font: Style.fontH1
                        }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 1
                        height: 24
                        color: Style.icon01Color
                        visible: index < repeater.count - 1
                    }
                }
            }
        }
    }

    property Component spinBox: Component {
        SpinBox {
            id: control
            width: 192
            height: parent.height
            font: Style.fontH2
            value: valueFromText(entry.currentValues)
            onValueModified: entry.valueSelected(value)
            from: 0
            to: entry.values.length - 1
            wrap: false
            textFromValue: function (value) {
                if (entry.values[value] === "") {
                    return "None"
                }
                return entry.values[value]
            }
            valueFromText: function (text) {
                for (let i = 0; i < entry.values.length; ++i) {
                    if (entry.values[i].toLowerCase() === text.toLowerCase()) {
                        return i
                    }
                }
                return value
            }
            background: null
            contentItem: Text {
                objectName: "valueItem"
                anchors.fill: parent
                text: Math.scI18n ? Math.scI18n.t(control.textFromValue(control.value, control.locale)) : control.textFromValue(control.value, control.locale)
                font: control.font
                color: Style.font01Color
                horizontalAlignment: Qt.AlignHCenter
                verticalAlignment: Qt.AlignVCenter
            }
            down.indicator: Rectangle {
                objectName: "decButton"
                anchors.verticalCenter: parent.verticalCenter
                width: 56
                height: 56
                radius: width / 2
                color: Style.surface03Color

                Text {
                    anchors.fill: parent
                    text: "-"
                    font: Style.fontTitle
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
                // x: parent.width - width
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                width: 56
                height: 56
                radius: height / 2
                color: Style.surface03Color

                Text {
                    anchors.fill: parent
                    text: "+"
                    font: Style.fontTitle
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
