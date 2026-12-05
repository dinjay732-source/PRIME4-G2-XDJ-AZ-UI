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
                const rows = Math.ceil(visibleChildren.length / Math.floor(parent.width / f / (tileWidth + spacing)))
                if ((rows * 104 + (rows - 1) * spacing) * f <= room) return f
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
							Rectangle {
								visible: seg.waveId === "blue"
							x: 1; y: 1; width: 42; height: 10
								color: "#0068ff"
							}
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
							onClicked: if (!seg.selected) { Math.azBlueWaveLocked = (seg.waveId === "blue"); root.scWave = seg.waveId; root.scCall("waveform=" + seg.waveId) }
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
			readonly property var styleIds: ["off", "spiral", "pitch_echo", "slip_roll", "dub_echo", "space", "filter"]
			readonly property var styleLabels: ["Off", "Spiral", "Pitch Echo", "Slip Roll", "Dub Echo", "Space", "Filter"]
			readonly property var slotIds: ["all", "filter", "echo", "wash", "noise", "reverb"]
			readonly property var slotLabels: ["All", "Filter", "Echo", "Wash", "Noise", "Reverb"]
			readonly property int curIdx: Math.max(0, styleIds.indexOf(root.scPioneerFx))
			readonly property int curSlotIdx: Math.max(0, slotIds.indexOf(root.scColorFxSlot))
			readonly property bool activeOn: root.scPioneerFx !== "off"
			onVisibleChanged: if (!visible && scCfxPopup.opened) scCfxPopup.close()
			Component.onDestruction: if (scCfxPopup.opened) scCfxPopup.close()
			function scStepStyle(delta) {
				const n = styleIds.length
				const next = (curIdx + delta + n) % n
				root.scCall("pioneerFx=" + styleIds[next])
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
					anchors.right: parent.right
					anchors.verticalCenter: parent.verticalCenter
					visible: scColorFxTile.activeOn
					text: root.scT(scColorFxTile.slotLabels[scColorFxTile.curSlotIdx])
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
					color: scColorFxTile.activeOn ? (cfxPickTap.pressed ? "#009bb5" : "#00c3e3") : (cfxPickTap.pressed ? "#6a6a6a" : "#4a4a4a")
					border { width: 1; color: "#a8a8a8" }
					Row {
						anchors.centerIn: parent
						spacing: 6
						Text {
							width: Math.min(implicitWidth, cfxPicker.width - 26)
							anchors.verticalCenter: parent.verticalCenter
							horizontalAlignment: Text.AlignHCenter
							elide: Text.ElideRight
							text: root.scT(scColorFxTile.styleLabels[scColorFxTile.curIdx])
							font: Style.fontH4
							color: "#ffffff"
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
								color: "#ffffff"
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
			Popup {
				id: scCfxPopup
				objectName: "ControlCenter_ColorFx_Popup"
				parent: root
				anchors.centerIn: parent
				width: Math.min((parent && parent.width > 0 ? parent.width : 800) - 48, 640)
				padding: 20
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
					spacing: 14
					Item {
						width: parent.width
						height: 38
						Text {
							anchors.left: parent.left
							anchors.verticalCenter: parent.verticalCenter
							width: parent.width - 52
							elide: Text.ElideRight
							text: root.scT((Math.scI18n ? Math.scI18n.t("Color FX Style") : "Color FX Style"))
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
					Grid {
						id: cfxStyleGrid
						width: parent.width
						columns: width >= 500 ? 4 : 3
						spacing: 10
						Repeater {
							model: scColorFxTile.styleIds.length
							Rectangle {
								objectName: "ControlCenter_ColorFx_Style_" + scColorFxTile.styleIds[index]
								width: Math.floor((cfxStyleGrid.width - (cfxStyleGrid.columns - 1) * cfxStyleGrid.spacing) / cfxStyleGrid.columns)
								height: 54
								radius: 10
								readonly property bool chosen: root.scPioneerFx === scColorFxTile.styleIds[index]
								color: chosen ? "#00c3e3" : cfxStyleTap.pressed ? "#5e6570" : "#3a3f48"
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
									color: "#ffffff"
								}
								MouseArea {
									id: cfxStyleTap
									anchors.fill: parent
									onClicked: root.scCall("pioneerFx=" + scColorFxTile.styleIds[index])
								}
							}
						}
					}
					Rectangle {
						width: parent.width
						height: 1
						color: "#444b55"
						visible: scColorFxTile.activeOn
					}
					Text {
						width: parent.width
						visible: scColorFxTile.activeOn
						text: root.scT((Math.scI18n ? Math.scI18n.t("Color FX Button") : "Color FX Button"))
						font: Style.fontH4
						color: "#b8c0cc"
					}
					Grid {
						id: cfxSlotGrid
						width: parent.width
						visible: scColorFxTile.activeOn
						columns: width >= 500 ? 6 : 3
						spacing: 8
						Repeater {
							model: scColorFxTile.slotIds.length
							Rectangle {
								objectName: "ControlCenter_ColorFx_Slot_" + scColorFxTile.slotIds[index]
								width: Math.floor((cfxSlotGrid.width - (cfxSlotGrid.columns - 1) * cfxSlotGrid.spacing) / cfxSlotGrid.columns)
								height: 46
								radius: 8
								readonly property bool chosen: root.scColorFxSlot === scColorFxTile.slotIds[index]
								color: chosen ? "#00c3e3" : cfxSlotTap.pressed ? "#5e6570" : "#353a42"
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
									color: "#ffffff"
								}
								MouseArea {
									id: cfxSlotTap
									anchors.fill: parent
									onClicked: root.scCall("colorFxSlot=" + scColorFxTile.slotIds[index])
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
