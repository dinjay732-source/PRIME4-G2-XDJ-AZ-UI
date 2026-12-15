import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import Planck 1.0
import EngineOS.UI.Style 1.0
import "ControlCenter/Entries"
import "ControlCenter/UberEntries"

Item {
    objectName: "ControlCenter_TabContent"
    Layout.fillWidth: true
    Layout.fillHeight: true

    Flow {
        readonly property int tileWidth: 256
        readonly property real scFit: {
            const room = scUber.y - y - spacing
            for (let f = 1; f > 0.5; f -= 0.01) {
                const cols = Math.max(1, Math.floor(parent.width / f / (tileWidth + spacing)))
                let rows = 0, col = cols
                for (let i = 0; i < visibleChildren.length; i++) {
                    const c = visibleChildren[i]
                    const cw = c && c.width > 0 ? c.width : tileWidth
                    const span = Math.min(cols, Math.max(1, Math.ceil((cw + spacing) / (tileWidth + spacing))))
                    if (col + span > cols) { rows += 1; col = span } else { col += span }
                }
                if ((rows * 104 + Math.max(0, rows - 1) * spacing) * f <= room) return f
            }
            return 0.5
        }
        readonly property int numColumns: parent.width / scFit / (tileWidth + spacing)
        scale: scFit
        transformOrigin: Item.Top

        y: 64
        width: numColumns * (tileWidth + spacing) - spacing

        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 24

        Rectangle {
            id: scAzThemeTile
            width: 256; height: 104; radius: 16; color: Style.surface03Color
            property QtObject azObj: null
            Component.onCompleted: {
                for (var i = 0; i < root.children.length; i++) if (root.children[i].objectName === "azStateObj") { azObj = root.children[i]; return }
                azObj = Qt.createQmlObject("import QtQuick 2.0; QtObject { objectName: \"azStateObj\"; property bool enabled: true }", root)
            }
            readonly property bool isOn: azObj ? azObj.enabled : true
            Text { x: 14; y: 8; text: "XDJ-AZ UI"; font: Style.fontH4; color: Style.font01Color }
            Row {
                x: 12; y: 36
                Repeater {
                    model: ["OFF", "ON"]
                    Rectangle {
                        readonly property bool sel: (index === 1) === scAzThemeTile.isOn
                        width: (scAzThemeTile.width - 24) / 2; height: 56
                        color: sel ? "#00c3e3" : azSwMa.pressed ? "#6a6a6a" : "#4a4a4a"
                        border { width: 1; color: "#a8a8a8" }
                        Text { anchors.centerIn: parent; text: modelData; font: Style.fontH4; color: "#ffffff" }
                        MouseArea { id: azSwMa; anchors.fill: parent; onClicked: { var on = (index === 1); if (scAzThemeTile.azObj) scAzThemeTile.azObj.enabled = on; Math.azBlueWaveLocked = on; root.scWave = on ? "blue" : "rgb" } }
                    }
                }
            }
        }

        Quantize {}
        CCContinue {}
        CCStopTime {}

        BeatGridEdit {}

        SplitCue {}
        CCCrossfaderEnable {}
        CCCrossfaderCurve {}

        SmartScratch {}
        PitchRange {}

        SamplerVolumeLevel {}
        BluetoothVolume {}

        TransitionFxEnable {}

        MixerMenuEnable {}

        AbletonLinkEnable {}
        RecordStatus {}

        ExternalSoftwareFx {}
        ComputerMode {}
		DayModeEnable { }

		Rectangle {
			id: scWaveTile
			objectName: "ControlCenter_WaveformStyle"
			readonly property var ids: ["denon", "rgb", "3band", "blue"]
			readonly property string current: ids.indexOf(root.scWave) >= 0 ? root.scWave : "denon"
			width: 256
			height: 104
			radius: 16
			color: Style.surface03Color
			Text {
				x: 14
				y: 8
				text: (Math.scI18n ? Math.scI18n.t("Waveform Style") : "Waveform Style")
				font: Style.fontH4
				color: Style.font01Color
			}
			Row {
				x: 12
				y: 36
				Repeater {
					model: ["DENON", "RGB", "3BAND", "BLUE"]
					Rectangle {
						id: seg
						readonly property string waveId: scWaveTile.ids[index]
						readonly property bool selected: scWaveTile.current === waveId
						objectName: "ControlCenter_WaveformStyle_" + waveId
						width: (scWaveTile.width - 24) / 4
						height: 56
						color: selected ? "#00c3e3" : segTap.pressed ? "#6a6a6a" : "#4a4a4a"
						border {
							width: 1
							color: "#a8a8a8"
						}
						Rectangle {
							id: swatch
							anchors.horizontalCenter: parent.horizontalCenter
							y: 10
							width: 44
							height: 12
							color: "#00c853"
							border {
								width: 1
								color: "#202020"
							}
							gradient: seg.waveId === "rgb" ? rainbow : null
							Gradient {
								id: rainbow
								orientation: Gradient.Horizontal
								GradientStop { position: 0.0; color: "#ff2020" }
								GradientStop { position: 0.2; color: "#ffd000" }
								GradientStop { position: 0.4; color: "#20e040" }
								GradientStop { position: 0.6; color: "#00d8ff" }
								GradientStop { position: 0.8; color: "#3050ff" }
								GradientStop { position: 1.0; color: "#e040ff" }
							}
							Row {
								visible: seg.waveId === "3band"
								x: 1
								y: 1
								Rectangle { width: 14; height: 10; color: "#ffffff" }
								Rectangle { width: 14; height: 10; color: "#ffa500" }
								Rectangle { width: 14; height: 10; color: "#0055e2" }
							}
							Rectangle { visible: seg.waveId === "blue"; x: 1; y: 1; width: 42; height: 10; color: "#0068ff" }
						}
						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							y: 28
							text: modelData
							font: Style.fontH5
							color: "#ffffff"
						}
						MouseArea {
							id: segTap
							anchors.fill: parent
							onClicked: if (!seg.selected) { if (seg.waveId === "blue") { Math.azBlueWaveLocked = true; root.scWave = "blue" } else { Math.azBlueWaveLocked = false; if (root.scSetWave) root.scSetWave(seg.waveId); else { root.scWave = seg.waveId; root.scCall("waveform=" + seg.waveId) } } }
						}
					}
				}
			}
		}

			Rectangle {
				id: scUpfaderEchoTile
				objectName: "ControlCenter_UpfaderEcho"
				visible: root.scHasMixer && !root.scHasStockTransitionTile && !root.scHasHardwareFaderFxButtons
				width: 256
				height: 104
				radius: 16
				color: Style.surface03Color
				Text {
					x: 14
					y: 8
					text: (Math.scI18n ? Math.scI18n.t("Fader Echo") : "Fader Echo")
					font: Style.fontH4
					color: Style.font01Color
				}
				Row {
					x: 12
					y: 36
					Repeater {
						model: ["Off", "All", "Upfader"]
						Rectangle {
							readonly property var vfx: PlanckGUI.views.transitionFx
							readonly property bool selected: vfx ? (index === 0 ? !vfx.enabled : (vfx.enabled && (index === 2 ? vfx.triggerSource === 1 : vfx.triggerSource !== 1))) : (index === 0 ? !root.scUpfaderEcho : (index === 2 && root.scUpfaderEcho))
							width: (scUpfaderEchoTile.width - 24) / 3
							height: 56
							color: selected ? "#00c3e3" : upfaderEchoTap.pressed ? "#6a6a6a" : "#4a4a4a"
							border {
								width: 1
								color: "#a8a8a8"
							}
							Text {
								anchors.centerIn: parent
								text: root.scT(modelData).toUpperCase()
								font: Style.fontH5
								color: "#ffffff"
							}
							MouseArea {
								id: upfaderEchoTap
								anchors.fill: parent
								onClicked: {
									const vfx = PlanckGUI.views.transitionFx
									const on = index !== 0
									root.scUpfaderEcho = on
									root.scSetTransitionFx(vfx, on, index === 2)
									root.scCall("upfaderEcho=" + (on ? "1" : "0"))
								}
							}
						}
					}
				}
			}

		Rectangle {
			id: scSyncTile
			objectName: "ControlCenter_SmartSync"
			readonly property var translator: Planck.getProperty("/Client/Preferences/Profile/Application/SyncMode").translator
			width: 256
			height: 104
			radius: 16
			color: Style.surface03Color
			Text {
				x: 14
				y: 8
				text: root.scT((Math.scI18n ? Math.scI18n.t("Smart Sync") : "Smart Sync"))
				font: Style.fontH4
				color: Style.font01Color
			}
			Row {
				x: 12
				y: 36
				Repeater {
					model: scSyncTile.translator.entries
					Rectangle {
						objectName: "ControlCenter_SmartSync_" + modelData
						width: (scSyncTile.width - 24) / 3
						height: 56
						color: scSyncTile.translator.index === index ? "#00c3e3" : syncTap.pressed ? "#6a6a6a" : "#4a4a4a"
						border {
							width: 1
							color: "#a8a8a8"
						}
						Text {
							anchors.centerIn: parent
							text: modelData.toUpperCase()
							font: Style.fontH5
							color: "#ffffff"
						}
						MouseArea {
							id: syncTap
							anchors.fill: parent
							onClicked: {
								scSyncTile.translator.index = index
								root.scWidenAll() // show the effect at once
							}
						}
					}
				}
			}
		}

		Rectangle {
			id: scColorFxTile
			objectName: "ControlCenter_ColorFx"
			visible: root.scColorFxAvailable && !root.scOff("dsp-guards")
			width: 256
			height: 104
			radius: 16
			color: Style.surface03Color
			readonly property var styleIds: root.scCfxStyleIds // ["off", "spiral", "pitch_echo", "slip_roll", "dub_echo", "space", "filter"]
			readonly property var styleLabels: root.scCfxStyleLabels
			readonly property var slotIds: root.scCfxSlotIds // ["all", "per_sweep", "filter", "noise", "echo", "wash"(, "reverb")]
			readonly property var slotLabels: root.scCfxSlotLabels
			readonly property bool perSweep: root.scCfxPerSweep
			// Per Sweep FX: the Sweep FX button whose style the popup's style grid and the tile's < > set (not saved).
			property string selType: "filter"
			readonly property string selTypeId: root.scCfxTypeIds.indexOf(selType) >= 0 ? selType : "filter"
			readonly property string shownStyle: perSweep ? root.scCfxOverride(selTypeId) : root.scPioneerFx
			readonly property int curIdx: Math.max(0, styleIds.indexOf(shownStyle))
			readonly property int curSlotIdx: slotIds.indexOf(root.scColorFxSlot) // -1: reverb saved on a board without it
			readonly property bool activeOn: shownStyle !== "off"
			// Lit buttons: light cyan with dark text (8.4:1, pressed 5.4:1; white on it was 2.1:1), the others dark with white text.
			readonly property color selColor: "#00c3e3"
			readonly property color selPressedColor: "#009bb5"
			readonly property color selTextColor: "#0b1a1f"
			onVisibleChanged: if (!visible && scCfxPopup.opened) scCfxPopup.close()
			Component.onDestruction: if (scCfxPopup.opened) scCfxPopup.close()
			function scTypeLabel(typeId) { return root.scCfxTypeLabels[Math.max(0, root.scCfxTypeIds.indexOf(typeId))] }
			// The global style, or with Per Sweep FX the selected Sweep FX button's style.
			function scSetStyle(id) {
				if (perSweep) root.scCall(root.scCfxOverrideKey(selTypeId) + "=" + id)
				else root.scCall("pioneerFx=" + id)
			}
			function scStepStyle(delta) {
				const n = styleIds.length
				scSetStyle(styleIds[(curIdx + delta + n) % n])
			}
			Item {
				x: 14
				y: 8
				width: scColorFxTile.width - 28
				height: 22
				Text {
					anchors.left: parent.left
					anchors.verticalCenter: parent.verticalCenter
					text: "Color FX"
					font: Style.fontH4
					color: Style.font01Color
				}
				Text {
					objectName: "ControlCenter_ColorFx_SlotReadout"
					anchors.right: parent.right
					anchors.verticalCenter: parent.verticalCenter
					// Hidden when the saved button is not offered here (Reverb on a board without it).
					visible: scColorFxTile.curSlotIdx >= 0 && (scColorFxTile.perSweep || scColorFxTile.activeOn)
					width: Math.min(implicitWidth, parent.width - 84)
					horizontalAlignment: Text.AlignRight
					elide: Text.ElideRight
					text: scColorFxTile.perSweep ? root.scT((Math.scI18n ? Math.scI18n.t("Per Sweep FX") : "Per Sweep FX")) : root.scT((Math.scI18n ? Math.scI18n.t("Sweep FX") : "Sweep FX")) + ": " + root.scT(scColorFxTile.slotLabels[Math.max(0, scColorFxTile.curSlotIdx)])
					font.pixelSize: 13
					font.bold: true
					color: "#00c3e3"
				}
			}
			Row {
				x: 12
				y: 36
				spacing: -1
				Rectangle {
					objectName: "ControlCenter_ColorFx_Prev"
					width: 44
					height: 56
					color: cfxPrevTap.pressed ? "#6a6a6a" : "#4a4a4a"
					border { width: 1; color: "#a8a8a8" }
					Text {
						anchors.centerIn: parent
						text: "<"
						font: Style.fontH3
						color: "#ffffff"
					}
					MouseArea {
						id: cfxPrevTap
						anchors.fill: parent
						onClicked: scColorFxTile.scStepStyle(-1)
					}
				}
				Rectangle {
					id: cfxPicker
					objectName: "ControlCenter_ColorFx_Picker"
					width: scColorFxTile.width - 24 - 88 + 2
					height: 56
					z: 1
					readonly property color ink: scColorFxTile.activeOn ? scColorFxTile.selTextColor : "#ffffff"
					color: scColorFxTile.activeOn ? (cfxPickTap.pressed ? scColorFxTile.selPressedColor : scColorFxTile.selColor) : (cfxPickTap.pressed ? "#6a6a6a" : "#4a4a4a")
					border { width: 1; color: "#a8a8a8" }
					Row {
						anchors.centerIn: parent
						spacing: 6
						Text {
							width: Math.min(implicitWidth, cfxPicker.width - 26)
							anchors.verticalCenter: parent.verticalCenter
							horizontalAlignment: Text.AlignHCenter
							elide: Text.ElideRight
							// Per Sweep FX: "<button>: <style>" of the button selected in the popup, which < > step.
							text: (scColorFxTile.perSweep ? root.scT(scColorFxTile.scTypeLabel(scColorFxTile.selTypeId)) + ": " : "") + root.scT(scColorFxTile.styleLabels[scColorFxTile.curIdx])
							font: Style.fontH4
							color: cfxPicker.ink
						}
						Item {
							width: 10
							height: 6
							clip: true
							anchors.verticalCenter: parent.verticalCenter
							Rectangle {
								width: 7
								height: 7
								rotation: 45
								color: cfxPicker.ink
								anchors.horizontalCenter: parent.horizontalCenter
								y: -4
							}
						}
					}
					MouseArea {
						id: cfxPickTap
						anchors.fill: parent
						onClicked: scCfxPopup.opened ? scCfxPopup.close() : scCfxPopup.open()
					}
				}
				Rectangle {
					objectName: "ControlCenter_ColorFx_Next"
					width: 44
					height: 56
					color: cfxNextTap.pressed ? "#6a6a6a" : "#4a4a4a"
					border { width: 1; color: "#a8a8a8" }
					Text {
						anchors.centerIn: parent
						text: ">"
						font: Style.fontH3
						color: "#ffffff"
					}
					MouseArea {
						id: cfxNextTap
						anchors.fill: parent
						onClicked: scColorFxTile.scStepStyle(1)
					}
				}
			}
			// Color FX Button first (it decides what the rest sets), then either the global style, or with Per Sweep FX
			// the Sweep FX buttons (tap one to select it) and the style of the selected one.
			Popup {
				id: scCfxPopup
				objectName: "ControlCenter_ColorFx_Popup"
				parent: root
				anchors.centerIn: parent
				width: Math.min((parent && parent.width > 0 ? parent.width : 800) - 48, 640)
				// 800x480 screens: smaller buttons and gaps, the Per Sweep FX layout stays about 410 px tall.
				readonly property bool compact: (parent && parent.height > 0 ? parent.height : 800) < 620
				readonly property int btnH: compact ? 40 : 48
				padding: compact ? 14 : 20
				z: typeof ZValues !== "undefined" ? ZValues.Modal : 1000
				modal: true
				dim: true
				closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
				background: Rectangle {
					radius: 16
					color: Style.surface02Color
					border { width: 1; color: "#68707c" }
				}
				contentItem: Column {
					spacing: scCfxPopup.compact ? 8 : 12
					Item {
						width: parent.width
						height: 38
						Text {
							anchors.left: parent.left
							anchors.verticalCenter: parent.verticalCenter
							width: parent.width - 52
							elide: Text.ElideRight
							text: "Color FX"
							font: Style.fontH2
							color: Style.font01Color
						}
						Rectangle {
							objectName: "ControlCenter_ColorFx_Close"
							anchors.right: parent.right
							anchors.verticalCenter: parent.verticalCenter
							width: 40
							height: 36
							radius: 8
							color: cfxCloseTap.pressed ? "#6a6a6a" : "#3a3f48"
							border { width: 1; color: "#707884" }
							Text {
								anchors.centerIn: parent
								text: "×"
								font: Style.fontH2
								color: "#ffffff"
							}
							MouseArea {
								id: cfxCloseTap
								anchors.fill: parent
								onClicked: scCfxPopup.close()
							}
						}
					}
					Text {
						width: parent.width
						text: root.scT((Math.scI18n ? Math.scI18n.t("Color FX Button") : "Color FX Button"))
						font: Style.fontH4
						color: "#b8c0cc"
					}
					Grid {
						id: cfxSlotGrid
						width: parent.width
						columns: width >= 500 ? Math.ceil(scColorFxTile.slotIds.length / 2) : 3
						spacing: 8
						Repeater {
							model: scColorFxTile.slotIds.length
							Rectangle {
								objectName: "ControlCenter_ColorFx_Slot_" + scColorFxTile.slotIds[index]
								width: Math.floor((cfxSlotGrid.width - (cfxSlotGrid.columns - 1) * cfxSlotGrid.spacing) / cfxSlotGrid.columns)
								height: scCfxPopup.btnH
								radius: 8
								readonly property bool chosen: root.scColorFxSlot === scColorFxTile.slotIds[index]
								color: chosen ? (cfxSlotTap.pressed ? scColorFxTile.selPressedColor : scColorFxTile.selColor) : cfxSlotTap.pressed ? "#5e6570" : "#353a42"
								border { width: 1; color: chosen ? "#7ef0ff" : "#5c6470" }
								Text {
									anchors.fill: parent
									anchors.leftMargin: 4
									anchors.rightMargin: 4
									horizontalAlignment: Text.AlignHCenter
									verticalAlignment: Text.AlignVCenter
									elide: Text.ElideRight
									text: root.scT(scColorFxTile.slotLabels[index])
									font: Style.fontH4
									color: parent.chosen ? scColorFxTile.selTextColor : "#ffffff"
								}
								MouseArea {
									id: cfxSlotTap
									anchors.fill: parent
									onClicked: root.scCall("colorFxSlot=" + scColorFxTile.slotIds[index])
								}
							}
						}
					}
					Text {
						objectName: "ControlCenter_ColorFx_SlotHint"
						width: parent.width
						visible: !scColorFxTile.perSweep
						wrapMode: Text.WordWrap
						text: root.scT((Math.scI18n ? Math.scI18n.t("Color FX plays on the chosen Sweep FX button only; All = any button") : "Color FX plays on the chosen Sweep FX button only; All = any button"))
						font.pixelSize: 13
						color: "#8d96a4"
					}
					Text {
						width: parent.width
						visible: scColorFxTile.perSweep
						text: root.scT((Math.scI18n ? Math.scI18n.t("Sweep FX Button") : "Sweep FX Button"))
						font: Style.fontH4
						color: "#b8c0cc"
					}
					// Per Sweep FX: one button per Sweep FX type with what its filter knob plays; a tap selects it.
					Grid {
						id: cfxTypeGrid
						objectName: "ControlCenter_ColorFx_Types"
						width: parent.width
						visible: scColorFxTile.perSweep
						columns: width >= 500 ? root.scCfxTypeIds.length : 2
						spacing: 8
						Repeater {
							model: root.scCfxTypeIds.length
							Rectangle {
								readonly property string typeId: root.scCfxTypeIds[index]
								readonly property string value: root.scCfxOverride(typeId)
								readonly property bool chosen: scColorFxTile.selTypeId === typeId
								readonly property color ink: chosen ? scColorFxTile.selTextColor : "#ffffff"
								objectName: "ControlCenter_ColorFx_Type_" + typeId
								width: Math.floor((cfxTypeGrid.width - (cfxTypeGrid.columns - 1) * cfxTypeGrid.spacing) / cfxTypeGrid.columns)
								height: scCfxPopup.btnH + 6
								radius: 8
								color: chosen ? (cfxTypeTap.pressed ? scColorFxTile.selPressedColor : scColorFxTile.selColor) : cfxTypeTap.pressed ? "#5e6570" : "#353a42"
								border { width: chosen || value !== "off" ? 2 : 1; color: chosen ? "#7ef0ff" : value !== "off" ? "#00c3e3" : "#5c6470" }
								Column {
									anchors.centerIn: parent
									width: parent.width - 8
									Text {
										width: parent.width
										horizontalAlignment: Text.AlignHCenter
										elide: Text.ElideRight
										text: root.scT(root.scCfxTypeLabels[index]) + ":"
										font.pixelSize: 13
										color: parent.parent.ink
									}
									Text {
										width: parent.width
										horizontalAlignment: Text.AlignHCenter
										elide: Text.ElideRight
										text: root.scT(root.scCfxStyleLabel(value))
										font: Style.fontH4
										color: parent.parent.ink
									}
								}
								MouseArea {
									id: cfxTypeTap
									anchors.fill: parent
									onClicked: scColorFxTile.selType = typeId
								}
							}
						}
					}
					Text {
						width: parent.width
						elide: Text.ElideRight
						text: scColorFxTile.perSweep ? root.scT((Math.scI18n ? Math.scI18n.t("Style for %1") : "Style for %1")).replace("%1", root.scT(scColorFxTile.scTypeLabel(scColorFxTile.selTypeId))) : root.scT((Math.scI18n ? Math.scI18n.t("Global Color FX Style") : "Global Color FX Style"))
						font: Style.fontH4
						color: "#b8c0cc"
					}
					// The global style, or with Per Sweep FX the selected button's style (Off + the six styles). Off takes two
					// cells (wide) or the whole row (narrow) so the six effects form even rows of four+two / three+three.
					Flow {
						id: cfxStyleGrid
						width: parent.width
						readonly property int columns: width >= 500 ? 4 : 3
						spacing: 8
						readonly property int cell: Math.floor((width - (columns - 1) * spacing) / columns)
						Repeater {
							model: scColorFxTile.styleIds.length
							Rectangle {
								objectName: "ControlCenter_ColorFx_Style_" + scColorFxTile.styleIds[index]
								width: index === 0 ? (cfxStyleGrid.columns === 4 ? cfxStyleGrid.cell * 2 + cfxStyleGrid.spacing : cfxStyleGrid.width) : cfxStyleGrid.cell
								height: scCfxPopup.btnH
								radius: 10
								readonly property bool chosen: scColorFxTile.shownStyle === scColorFxTile.styleIds[index]
								color: chosen ? (cfxStyleTap.pressed ? scColorFxTile.selPressedColor : scColorFxTile.selColor) : cfxStyleTap.pressed ? "#5e6570" : "#3a3f48"
								border { width: 1; color: chosen ? "#7ef0ff" : "#666e7a" }
								Text {
									anchors.fill: parent
									anchors.leftMargin: 6
									anchors.rightMargin: 6
									horizontalAlignment: Text.AlignHCenter
									verticalAlignment: Text.AlignVCenter
									elide: Text.ElideRight
									text: root.scT(scColorFxTile.styleLabels[index])
									font: Style.fontH3
									color: parent.chosen ? scColorFxTile.selTextColor : "#ffffff"
								}
								MouseArea {
									id: cfxStyleTap
									anchors.fill: parent
									onClicked: scColorFxTile.scSetStyle(scColorFxTile.styleIds[index])
								}
							}
						}
					}
				}
			}
		}
    }

	UberEntries {
		id: scUber
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: 32
        }
    }
}
