import QtQuick 2.15
import airQuick 1.0
import StateMap 1.0

Loader {
    id: splashscreenLoader
    anchors.fill: parent

    property url source

    active: !Planck.hasCommandLineArgument("noSplashScreen")
    sourceComponent: FocusScope {
        id: splashscreen

        AIRMouseEventBlocker {}

        property string geometryTag: `${PlanckGUI.views.isPortrait ? "_portrait" : PlanckGUI.views.isAspect16x9 ? "_16x9" : ""}`

        readonly property bool hasConfirmation: PlanckGUI.views.splashScreenController.viewModel.hasConfirmation
        readonly property bool isReady: PlanckGUI.views.splashScreenController.viewModel.isReady

		Image {
			anchors.fill: parent
			source: (!scBootAnim.visible || scBootAnim.bgFailed) ? (splashscreen.hasConfirmation && splashscreen.isReady
                ? Qt.resolvedUrl(`../img/SplashScreen_NoText${geometryTag}.png`)
                : splashscreenLoader.source) : ""
			visible: !scBootAnim.visible || scBootAnim.opacity < 1
        }

        Rectangle {
            anchors.fill: parent
            z: 999
            color: "#050507"
            visible: !(splashscreen.hasConfirmation && splashscreen.isReady)
            Image {
                anchors.fill: parent
                source: "file:///data/enginex/ui/icons/splash/custom_splash.png"
                fillMode: Image.PreserveAspectCrop
                cache: false
                asynchronous: false
                smooth: true
            }
            Column {
                anchors.centerIn: parent
                spacing: 30
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 28
                    Canvas {
                        width: 88
                        height: 88
                        anchors.verticalCenter: parent.verticalCenter
                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = "#FFFFFF";
                            ctx.fillStyle = "#FFFFFF";
                            ctx.lineWidth = 8.0;
                            ctx.lineCap = "round";
                            ctx.beginPath();
                            ctx.arc(44, 46, 32, Math.PI, 0, false);
                            ctx.stroke();
                            var bars = [[17,40,12,30,6],[30,30,9,46,4],[44,24,9,54,4],[58,30,9,46,4],[71,40,12,30,6]];
                            for (var i = 0; i < bars.length; i++) {
                                var b = bars[i];
                                ctx.beginPath();
                                ctx.roundedRect(b[0]-b[2]/2, b[1], b[2], b[3], b[4], b[4]);
                                ctx.fill();
                            }
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "engine dj"
                        color: "#FFFFFF"
                        font.pixelSize: 96
                        font.bold: true
                        font.letterSpacing: 2
                    }
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 480
                    height: 1.5
                    color: "#33FFFFFF"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "DENON DJ"
                    color: "#F2F5FA"
                    font.pixelSize: 38
                    font.bold: true
                    font.letterSpacing: 10
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "PRIME 4 G2  •  XDJ-AZ UI"
                    color: "#00C3E3"
                    font.pixelSize: 16
                    font.bold: true
                    font.letterSpacing: 4
                }
            }
        }
		Item {
			id: scBootAnim
			objectName: "EngineX_BootAnimation"
			anchors.fill: parent
			clip: true
			visible: false
			readonly property bool bgFailed: scBootAnimLoader.status === Loader.Error || (scBootAnimLoader.item !== null && scBootAnimLoader.item.bgFailed)
			opacity: scBootAnimLoader.item !== null && scBootAnimLoader.item.bgReady ? 1 : 0
			readonly property bool handOverReady: !scBootAnimLoader.active || scBootAnimLoader.status === Loader.Error || (scBootAnimLoader.item !== null && (scBootAnimLoader.item.bgFailed || !scBootAnimLoader.item.animActive || scBootAnimLoader.item.finaleShown))
			Loader {
				id: scBootAnimLoader
				anchors.fill: parent
				active: scBootAnim.visible && splashscreenLoader.active
				sourceComponent: (PlanckGUI.views.isPortrait || parent.height > parent.width) ? scBootAnimPortrait : scBootAnimLandscape
			}
			Component {
				id: scBootAnimLandscape
				Item {
					id: scBootView
					anchors.fill: parent
					readonly property bool bgReady: scBootBg.status === Image.Ready && scProStock.status === Image.Ready
					readonly property bool bgFailed: scBootBg.status === Image.Error || scProStock.status === Image.Error
					readonly property bool animActive: scBootAnim.visible && splashscreenLoader.active && bgReady
					readonly property bool vidUnlocked: scLockedAtStart && PlanckGUI.views.splashScreenController.viewModel.isUnlocked
					readonly property bool vidReady: scBootVidTex.status === Image.Ready
					readonly property bool vidFailed: scBootVidTex.status === Image.Error
					property bool vidDone: false
					property bool vidEndedNormally: false
					readonly property bool vidActive: animActive && vidReady && !vidDone
					property int finalePath: 0
					function scPickFinalePath() { if (!animActive) return; if (vidUnlocked && !vidEndedNormally) { finalePath = 3; return } if (finalePath !== 0) return; if (vidReady) finalePath = 1; else if (vidFailed) finalePath = 2 }
					property bool scLockedAtStart: false
					property bool finaleShown: false
					onAnimActiveChanged: scPickFinalePath()
					onVidUnlockedChanged: scPickFinalePath()
					onVidReadyChanged: scPickFinalePath()
					onVidFailedChanged: scPickFinalePath()
					Component.onCompleted: { scLockedAtStart = !PlanckGUI.views.splashScreenController.viewModel.isUnlocked; scPickFinalePath() }
					Rectangle { anchors.fill: parent; color: "#0a0a0a" }
					Item { id: scHandOverClockItem; width: 1; height: 1; opacity: 0 }
					Image {
						id: scBootVidTex
						objectName: "EngineX_BootVideoTex"
						source: scBootView.vidDone ? "" : "file:///tmp/enginex-bootvid-surface.png"
						x: 0; y: 0; width: 2; height: 2; z: -10
						opacity: scBootView.vidActive ? 0.001 : 0
						visible: scBootView.vidActive
						cache: false; asynchronous: false; smooth: true
					}
					Item {
						id: scBootStage
						objectName: "EngineX_BootStage"
						width: 1280; height: 800
						anchors.centerIn: parent
						scale: Math.max(parent.width / 1280, parent.height / 800)
						Item {
							id: scFinale; objectName: "EngineX_BootFinale"; anchors.fill: parent; z: 0
							Image { id: scBootBg; source: "file:///data/enginex/ui/icons/splash/1280x800/finale_bg.jpg"; x: 0; y: 0; width: 1280; height: 800; cache: false; asynchronous: false; smooth: true }
							Item {
								id: scAmbGate_0; opacity: 0.001
								Image {
									id: scAmb_0; source: "file:///data/enginex/ui/icons/splash/1280x800/gust_1.png"
									x: 619.764; y: -53.749; width: 373; height: 218
									scale: 2.003; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Item {
								id: scAmbGate_1; opacity: 0.001
								Image {
									id: scAmb_1; source: "file:///data/enginex/ui/icons/splash/1280x800/gust_2.png"
									x: 1209.993; y: -504.354; width: 373; height: 218
									scale: 2.003; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Item {
								id: scAmbGate_2; opacity: 0.001
								Image {
									id: scAmb_2; source: "file:///data/enginex/ui/icons/splash/1280x800/gust_3.png"
									x: -659.643; y: 491.321; width: 373; height: 218
									scale: 2.003; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Item {
								id: scAmbGate_3; opacity: 0.001
								Image {
									id: scAmb_3; source: "file:///data/enginex/ui/icons/splash/1280x800/cloud_shadow.png"
									x: 117.684; y: -165; width: 744; height: 485
									scale: 2; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Image { id: scCarHazardOff; objectName: "EngineX_CarOff"; source: "file:///data/enginex/ui/icons/splash/1280x800/car_hazard_off.png"; x: 141.333; y: 701.333; width: 189.333; height: 74.667; cache: false; asynchronous: false; smooth: true }
							Image { id: scCarHazardOn; objectName: "EngineX_CarOn"; source: "file:///data/enginex/ui/icons/splash/1280x800/car_hazard_on.png"; x: 141.333; y: 701.333; width: 189.333; height: 74.667; opacity: 1; cache: false; asynchronous: false; smooth: true }
							Image { id: scFinaleVignette; source: "file:///data/enginex/ui/icons/splash/1280x800/vignette.png"; x: 0; y: 0; width: 1280; height: 800; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
						}
						Item {
							id: scPrologue; objectName: "EngineX_BootPrologue"; anchors.fill: parent; z: 20; opacity: 1
							Item { id: scProPreLogo; anchors.fill: parent; opacity: 0; visible: false
								Image { id: scProStock; source: "file:///data/enginex/ui/icons/splash/1280x800/stock.png"; x: 0; y: 0; width: 1280; height: 800; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
								Rectangle { id: scProDjCover; x: 953; y: 336; width: 152; height: 121; color: "#0a0a0a"; opacity: 0 }
								Rectangle { id: scProSlideMask; x: 169; y: 322; width: 784; height: 150; color: "#0a0a0a"; opacity: 0 }
								Item { id: scProSlideGroup; x: 0; y: 0
									Image { id: scProSlideImg; source: "file:///data/enginex/ui/icons/splash/1280x800/slide_part.png"; x: 169; y: 322; width: 784; height: 150; opacity: 0.001; cache: false; asynchronous: false; smooth: true }
									Item { id: scProXaBox; x: 955; y: 366; width: 96; height: 61; clip: true; opacity: 0.001
										Image { source: "file:///data/enginex/ui/icons/splash/1280x800/x_stroke_a.png"; anchors.fill: parent; cache: false; asynchronous: false; smooth: true }
										Rectangle { id: scProXaCover; x: 0; y: 0; width: 96; height: 61; color: "#0a0a0a" }
									}
									Item { id: scProXbBox; x: 955; y: 366; width: 96; height: 61; clip: true; opacity: 0.001
										Image { source: "file:///data/enginex/ui/icons/splash/1280x800/x_stroke_b.png"; anchors.fill: parent; cache: false; asynchronous: false; smooth: true }
										Rectangle { id: scProXbCover; x: 0; y: 0; width: 96; height: 61; color: "#0a0a0a" }
									}
								}
							Item {
								id: scProVerTrans; anchors.fill: parent; opacity: 0.001
								Rectangle { x: 1060; y: 700; width: 220; height: 100; color: "#0a0a0a" }
								Image { id: scProVerStock; source: "file:///data/enginex/ui/icons/splash/1280x800/version_stock.png"; x: 1060; y: 700; width: 220; height: 100; cache: false; asynchronous: false }
								Item { x: 1210; y: 700; width: 70; height: 100; clip: true
									Image { id: scProVerNew; source: "file:///data/enginex/ui/icons/splash/1280x800/version_new.png"; x: -150; y: 0; width: 220; height: 100; opacity: 0.001; cache: false; asynchronous: false }
								}
							}
							}
							Item { id: scProMidLogo; anchors.fill: parent; opacity: 1
								Image { id: scProLogo; source: "file:///data/enginex/ui/icons/splash/1280x800/logo.png"; x: 0; y: 0; width: 1280; height: 800; opacity: 1; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
								Rectangle { id: scProEngCover; x: 379; y: 336; width: 601; height: 121; color: "#0a0a0a"; opacity: 0 }
								Rectangle { id: scProXCover; x: 980; y: 336; width: 104; height: 121; color: "#0a0a0a"; opacity: 0 }
								Rectangle { id: scProVerCover; x: 1040; y: 700; width: 240; height: 100; color: "#0a0a0a"; opacity: 0 }
								Item { id: scProFlyIn; anchors.fill: parent; opacity: 0.001
									Item { id: scProFlyOut; anchors.fill: parent; opacity: 1
										Item { id: scProFlyPos; x: 1031; y: 396.5; width: 0; height: 0
											Item { id: scProFlyLiftUp; x: 0; y: 0
												Item { id: scProFlyLiftDown; x: 0; y: 0
													Image { id: scProFlyStartImg; source: "file:///data/enginex/ui/icons/splash/1280x800/fly_x_start.png"; x: -48; y: -30.5; width: 96; height: 61; opacity: 1; cache: false; asynchronous: false; smooth: true }
													Image { id: scProFlyEndImg; source: "file:///data/enginex/ui/icons/splash/1280x800/fly_x_end.png"; x: -31; y: -36.5; width: 62; height: 73; opacity: 0.001; cache: false; asynchronous: false; smooth: true }
												}
											}
										}
									}
								}
							}
							Item { id: scProMarkStage; anchors.fill: parent; opacity: 0.001
								Item { id: scProMarkInner; anchors.fill: parent; opacity: 1
									Rectangle { anchors.fill: parent; color: "#0a0a0a" }
									Item { id: scProZoom; x: 258.5; y: 399.102; width: 0; height: 0; transformOrigin: Item.TopLeft; scale: 1
										Image { id: scProFieldVis; source: "file:///data/enginex/ui/icons/splash/1280x800/field_canvas.jpg"; x: -366.979; y: -271.976; width: 733.958; height: 596.341; opacity: 0.001; cache: false; asynchronous: false; smooth: true }
										Image { id: scProMarkX; source: "file:///data/enginex/ui/icons/splash/1280x800/mark_x.png"; x: -59.561; y: -73.163; width: 119.122; height: 146.326; opacity: 1; cache: false; asynchronous: false; smooth: true }
									}
									Item { id: scProIris; x: 258.5; y: 399.102; width: 0; height: 0; transformOrigin: Item.TopLeft; scale: 0.389; opacity: 0.001
										Image { source: "file:///data/enginex/ui/icons/splash/1280x800/iris.png"; x: -1024; y: -1024; width: 2048; height: 2048; cache: false; asynchronous: false; smooth: true }
										Rectangle { x: -5120; y: -5120; width: 10240; height: 4096; color: "#0a0a0a" }
										Rectangle { x: -5120; y: 1024; width: 10240; height: 4096; color: "#0a0a0a" }
										Rectangle { x: -5120; y: -1024; width: 4096; height: 2048; color: "#0a0a0a" }
										Rectangle { x: 1024; y: -1024; width: 4096; height: 2048; color: "#0a0a0a" }
									}
								}
								Item { id: scProEndGroup; anchors.fill: parent; opacity: 0.001
									Image { source: "file:///data/enginex/ui/icons/splash/1280x800/end_still.jpg"; x: 0; y: 0; width: 1280; height: 800; cache: false; asynchronous: false; smooth: true }
									Image { source: "file:///data/enginex/ui/icons/splash/1280x800/vignette.png"; x: 0; y: 0; width: 1280; height: 800; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
								}
							}
						}
						Item {
							id: scBootVidReveal
							anchors.fill: parent; z: 50
							visible: scBootView.vidActive
							opacity: scBootView.vidReady ? 0.001 : 0
							ShaderEffect {
								id: scBootVid
								objectName: "EngineX_BootVideo"
								anchors.fill: parent
								opacity: 1
								property variant source: scBootVidTex
								fragmentShader: "file:///data/enginex/ui/icons/splash/bootvid.frag.qsb"
							}
						}
						Image {
							id: scBootTitle
							objectName: "EngineX_BootTitle"
							source: "file:///data/enginex/ui/icons/splash/title.png"
							x: 339; y: 641; width: 598; height: 119
							z: 60; opacity: 0.001
							cache: false; asynchronous: false; smooth: scBootStage.scale !== 1
						}
						Image {
							id: scBootVersion
							objectName: "EngineX_BootVersion"
							source: "file:///data/enginex/ui/icons/splash/version.png"
							anchors.right: parent.right
							anchors.bottom: parent.bottom
							z: 65; opacity: 0.001
							visible: status === Image.Ready && scBootAnim.opacity > 0
							cache: false; asynchronous: false; smooth: scBootStage.scale !== 1
						}
						XAnimator {
							target: scAmb_0; from: 619.764; to: 619.754; duration: 13000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.101538, -23084.548495, 0.203077, -46169.09699, 0.304615, -69253.645485, 0.331256, -69253.645485, 0.357897, -69253.645485, 0.384538, -69253.645485, 0.38459, 460.525084, 0.384641, 70174.695652, 0.384692, 139888.866221, 0.589795, 93259.244147, 0.794897, 46629.622074, 1, 1]
						}
						YAnimator {
							target: scAmb_0; from: -53.749; to: -53.739; duration: 13000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.101538, -7501.705686, 0.203077, -15003.411371, 0.304615, -22505.117057, 0.331256, -22505.117057, 0.357897, -22505.117057, 0.384538, -22505.117057, 0.38459, 149.65524, 0.384641, 22804.427536, 0.384692, 45459.199833, 0.589795, 30306.133222, 0.794897, 15153.066611, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_0; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						XAnimator {
							target: scAmb_1; from: 1209.993; to: 1209.983; duration: 16000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.015, -3410.217391, 0.03, -6820.434783, 0.045, -10230.652174, 0.071646, -10230.652174, 0.098292, -10230.652174, 0.124938, -10230.652174, 0.124979, 59484.611413, 0.125021, 129199.875, 0.125062, 198915.138587, 0.416708, 132610.092391, 0.708354, 66305.046196, 1, 1]
						}
						YAnimator {
							target: scAmb_1; from: -504.354; to: -504.344; duration: 16000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.015, -1108.206522, 0.03, -2216.413043, 0.045, -3324.619565, 0.071646, -3324.619565, 0.098292, -3324.619565, 0.124938, -3324.619565, 0.124979, 19330.507926, 0.125021, 41985.635417, 0.125062, 64640.762908, 0.416708, 43093.841938, 0.708354, 21546.920969, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_1; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						XAnimator {
							target: scAmb_2; from: -659.643; to: -659.633; duration: 19000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.289123, 65731.441648, 0.578246, 131462.883295, 0.867368, 197194.324943, 0.894018, 197194.324943, 0.920667, 197194.324943, 0.947316, 197194.324943, 0.947351, 127478.313501, 0.947386, 57762.302059, 0.947421, -11953.709382, 0.964947, -7969.139588, 0.982474, -3984.569794, 1, 1]
						}
						YAnimator {
							target: scAmb_2; from: 491.321; to: 491.311; duration: 19000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.289123, 21357.376049, 0.578246, 42714.752098, 0.867368, 64072.128146, 0.894018, 64072.128146, 0.920667, 64072.128146, 0.947316, 64072.128146, 0.947351, 41420.09077, 0.947386, 18768.053394, 0.947421, -3883.983982, 0.964947, -2589.322654, 0.982474, -1294.661327, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_2; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						XAnimator {
							target: scAmb_3; from: 117.684; to: 117.674; duration: 40000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.133333, -39410.526316, 0.266667, -78821.052632, 0.4, -118231.578947, 0.416658, -118231.578947, 0.433317, -118231.578947, 0.449975, -118231.578947, 0.449992, -24634.042105, 0.450008, 68963.494737, 0.450025, 162561.031579, 0.63335, 108374.021053, 0.816675, 54187.010526, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_3; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						OpacityAnimator {
							target: scCarHazardOn; from: 1; to: 0.999; duration: 1000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.094667, 0, 0.189333, 0, 0.284, 0, 0.289333, 333.333333, 0.294667, 666.666667, 0.3, 1000, 0.461333, 1000, 0.622667, 1000, 0.784, 1000, 0.789333, 666.666667, 0.794667, 333.333333, 0.8, 0, 0.866667, 0, 0.933333, 0, 1, 1]
						}
						OpacityAnimator {
							target: scProEngCover; from: 0; to: 1; duration: 2780; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.311751, 0, 0.623501, 0, 0.935252, 0, 0.976017, -0.0183, 0.971116, 0.3886, 1, 1]
						}
						OpacityAnimator {
							target: scProXCover; from: 0; to: 1; duration: 2600; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.331282, 0, 0.662564, 0, 0.993846, 0, 0.995897, 0.333333, 0.997949, 0.666667, 1, 1]
						}
						OpacityAnimator {
							target: scProVerCover; from: 0; to: 1; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.284153, 0, 0.568306, 0, 0.852459, 0, 0.901634, 0, 0.950825, 1, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyIn; from: 0.001; to: 1; duration: 2600; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.002051, -0.000334, 0.004103, -0.000667, 0.006154, -0.001001, 0.335385, -0.001001, 0.664615, -0.001001, 0.993846, -0.001001, 0.995897, 0.332666, 0.997949, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyOut; from: 1; to: 0; duration: 3066; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.331594, 0, 0.663188, 0, 0.994781, 0, 0.996521, 0.333333, 0.99826, 0.666667, 1, 1]
						}
						XAnimator {
							target: scProFlyPos; from: 1031; to: 259; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.284153, 0, 0.568306, 0, 0.852459, 0, 0.901634, 0, 0.950825, 1, 1, 1]
						}
						YAnimator {
							target: scProFlyPos; from: 396.5; to: 433.5; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.284153, 0, 0.568306, 0, 0.852459, 0, 0.901634, 0, 0.950825, 1, 1, 1]
						}
						YAnimator {
							target: scProFlyLiftUp; from: 0; to: -110; duration: 2825; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.306785, 0, 0.613569, 0, 0.920354, 0, 0.951416, -0.0017, 0.971224, 0.9773, 1, 1]
						}
						YAnimator {
							target: scProFlyLiftDown; from: 0; to: 110; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.308743, 0, 0.617486, 0, 0.92623, 0, 0.950847, -0.0053, 0.970934, 0.9896, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyStartImg; from: 1; to: 0; duration: 2960; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.307995, 0, 0.615991, 0, 0.923986, 0, 0.959918, -0.1568, 0.957318, 1.1609, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyEndImg; from: 0.001; to: 1; duration: 2960; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001802, -0.000334, 0.003604, -0.000667, 0.005405, -0.001001, 0.311599, -0.001001, 0.617793, -0.001001, 0.923986, -0.001001, 0.959918, -0.157958, 0.957318, 1.161061, 1, 1]
						}
						OpacityAnimator {
							target: scProMarkStage; from: 0.001; to: 1; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001749, -0.000334, 0.003497, -0.000667, 0.005246, -0.001001, 0.335082, -0.001001, 0.664918, -0.001001, 0.994754, -0.001001, 0.996503, 0.332666, 0.998251, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProMidLogo; from: 1; to: 0; duration: 3082; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.331603, 0, 0.663206, 0, 0.994809, 0, 0.996539, 0.333333, 0.99827, 0.666667, 1, 1]
						}
						OpacityAnimator {
							target: scProFieldVis; from: 0.001; to: 1; duration: 3350; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001592, -0.000334, 0.003184, -0.000667, 0.004776, -0.001001, 0.334925, -0.001001, 0.665075, -0.001001, 0.995224, -0.001001, 0.996816, 0.332666, 0.998408, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProIris; from: 0.001; to: 1; duration: 3350; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001592, -0.000334, 0.003184, -0.000667, 0.004776, -0.001001, 0.334925, -0.001001, 0.665075, -0.001001, 0.995224, -0.001001, 0.996816, 0.332666, 0.998408, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProMarkInner; from: 1; to: 0; duration: 4582; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.332169, 0, 0.664339, 0, 0.996508, 0, 0.997672, 0.333333, 0.998836, 0.666667, 1, 1]
						}
						XAnimator {
							target: scProZoom; from: 258.5; to: 640; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						YAnimator {
							target: scProZoom; from: 399.102; to: 308.637; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						ScaleAnimator {
							target: scProZoom; from: 1; to: 3.488; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.858374, -0.0228, 0.895297, 0.7705, 1, 1]
						}
						OpacityAnimator {
							target: scProMarkX; from: 1; to: 0; duration: 4257; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.299786, 0, 0.599572, 0, 0.899359, 0, 0.935298, 0.0328, 0.957751, 0.9818, 1, 1]
						}
						XAnimator {
							target: scProIris; from: 258.5; to: 640; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						YAnimator {
							target: scProIris; from: 399.102; to: 308.637; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						ScaleAnimator {
							target: scProIris; from: 0.389; to: 2.745; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.748176, -0.003459, 0.763785, 0.143116, 0.767912, 0.185985, 0.931859, 0.552618, 0.859169, 0.64916, 1, 1]
						}
						OpacityAnimator {
							target: scProEndGroup; from: 0.001; to: 1; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001172, -0.000334, 0.002344, -0.000667, 0.003516, -0.001001, 0.31419, -0.001001, 0.624864, -0.001001, 0.935538, -0.001001, 0.95839, 0.639439, 0.979746, 1.002703, 1, 1]
						}
						OpacityAnimator {
							id: scPrologueVidHide
							target: scPrologue; from: 1; to: 0; duration: 5066; running: scBootView.vidActive && !scBootView.vidUnlocked
							easing.type: Easing.Bezier; easing.bezierCurve: [0.332281, 0, 0.664561, 0, 0.996842, 0, 0.997894, 0.333333, 0.998947, 0.666667, 1, 1]
						}
						OpacityAnimator {
							id: scPrologueFallbackOut
							target: scPrologue; from: 1; to: 0; duration: 5350; running: scBootView.animActive && scBootView.finalePath === 2
							easing.type: Easing.Bezier; easing.bezierCurve: [0.311526, 0, 0.623053, 0, 0.934579, 0, 0.956386, 0.666667, 0.978193, 1, 1, 1]
						}
						OpacityAnimator {
							id: scPrologueEarlyCut
							target: scPrologue; to: 0; duration: 220
							running: scBootView.animActive && scBootView.vidUnlocked
							easing.type: Easing.OutQuad
						}
						OpacityAnimator {
							id: scBootVidDelayGate
							target: scBootVidReveal; from: 0.001; to: 1; duration: 5000; running: scBootView.vidActive && !scBootView.vidUnlocked
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001067, -0.000334, 0.002133, -0.000667, 0.0032, -0.001001, 0.3344, -0.001001, 0.6656, -0.001001, 0.9968, -0.001001, 0.997867, 0.332666, 0.998933, 0.666333, 1, 1]
						}
						OpacityAnimator {
							id: scBootVidHoldFade
							target: scBootVid; from: 1; to: 0; duration: 17737; running: scBootView.vidActive && !scBootView.vidUnlocked
							easing.type: Easing.Bezier; easing.bezierCurve: [0.329199, 0.000333, 0.658398, 0.000667, 0.987597, 0.001, 0.991731, 0.667, 0.995866, 1, 1, 1]
							onFinished: if (!scBootView.vidUnlocked) { scBootView.vidEndedNormally = true; scBootView.vidDone = true }
						}
						OpacityAnimator {
							id: scBootVidEarlyCut
							target: scBootVid; to: 0; duration: 350
							running: scBootView.vidActive && scBootView.vidUnlocked
							easing.type: Easing.OutQuad
							onFinished: scBootView.vidDone = true
						}
						OpacityAnimator {
							id: scTitleNormalIn
							target: scBootTitle; from: 0.001; to: 1; duration: 18600; running: scBootView.animActive && scBootView.finalePath === 1
							easing.type: Easing.Bezier; easing.bezierCurve: [0.000287, -0.000334, 0.000573, -0.000667, 0.00086, -0.001001, 0.315986, -0.001001, 0.631111, -0.001001, 0.946237, -0.001001, 0.964158, 1, 0.982079, 1, 1, 1]
						}
						OpacityAnimator {
							id: scTitleFallbackIn
							target: scBootTitle; from: 0.001; to: 1; duration: 6100; running: scBootView.animActive && scBootView.finalePath === 2
							easing.type: Easing.Bezier; easing.bezierCurve: [0.000874, -0.000334, 0.001749, -0.000667, 0.002623, -0.001001, 0.280437, -0.001001, 0.558251, -0.001001, 0.836066, -0.001001, 0.89071, 1, 0.945355, 1, 1, 1]
						}
						OpacityAnimator {
							id: scTitleEarlyIn
							target: scBootTitle; to: 1; duration: 420; running: scBootView.animActive && scBootView.finalePath === 3
							easing.type: Easing.Bezier; easing.bezierCurve: [0.012698, -0.000334, 0.025397, -0.000667, 0.038095, -0.001001, 0.168254, -0.001001, 0.298413, -0.001001, 0.428571, -0.001001, 0.619048, 1, 0.809524, 1, 1, 1]
						}
						OpacityAnimator {
							id: scHandOverClock
							target: scHandOverClockItem; from: 0; to: 1; duration: 24000; running: scBootView.animActive
							onFinished: scBootView.finaleShown = true
						}
						OpacityAnimator {
							id: scVersionNormalIn
							target: scBootVersion; from: 0.001; to: 1; duration: 18700; running: scBootView.animActive && scBootView.finalePath === 1
							easing.type: Easing.Bezier; easing.bezierCurve: [0.000285, -0.000334, 0.00057, -0.000667, 0.000856, -0.001001, 0.324991, -0.001001, 0.649127, -0.001001, 0.973262, -0.001001, 0.982175, 0.666333, 0.991087, 1, 1, 1]
							onFinished: scBootView.finaleShown = true
						}
						OpacityAnimator {
							id: scVersionFallbackIn
							target: scBootVersion; from: 0.001; to: 1; duration: 6200; running: scBootView.animActive && scBootView.finalePath === 2
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00086, -0.000334, 0.00172, -0.000667, 0.002581, -0.001001, 0.308172, -0.001001, 0.613763, -0.001001, 0.919355, -0.001001, 0.946237, 0.666333, 0.973118, 1, 1, 1]
							onFinished: scBootView.finaleShown = true
						}
						OpacityAnimator {
							id: scVersionEarlyIn
							target: scBootVersion; to: 1; duration: 420; running: scBootView.animActive && scBootView.finalePath === 3
							easing.type: Easing.Bezier; easing.bezierCurve: [0.012698, -0.000334, 0.025397, -0.000667, 0.038095, -0.001001, 0.168254, -0.001001, 0.298413, -0.001001, 0.428571, -0.001001, 0.619048, 0.666333, 0.809524, 1, 1, 1]
							onFinished: scBootView.finaleShown = true
						}
					}
				}
			}
			Component {
				id: scBootAnimPortrait
				Item {
					id: scBootView
					anchors.fill: parent
					readonly property bool bgReady: scBootBg.status === Image.Ready && scProStock.status === Image.Ready
					readonly property bool bgFailed: scBootBg.status === Image.Error || scProStock.status === Image.Error
					readonly property bool animActive: scBootAnim.visible && splashscreenLoader.active && bgReady
					readonly property bool vidUnlocked: scLockedAtStart && PlanckGUI.views.splashScreenController.viewModel.isUnlocked
					readonly property bool vidReady: scBootVidTex.status === Image.Ready
					readonly property bool vidFailed: scBootVidTex.status === Image.Error
					property bool vidDone: false
					property bool vidEndedNormally: false
					readonly property bool vidActive: animActive && vidReady && !vidDone
					property int finalePath: 0
					function scPickFinalePath() { if (!animActive) return; if (vidUnlocked && !vidEndedNormally) { finalePath = 3; return } if (finalePath !== 0) return; if (vidReady) finalePath = 1; else if (vidFailed) finalePath = 2 }
					property bool scLockedAtStart: false
					property bool finaleShown: false
					onAnimActiveChanged: scPickFinalePath()
					onVidUnlockedChanged: scPickFinalePath()
					onVidReadyChanged: scPickFinalePath()
					onVidFailedChanged: scPickFinalePath()
					Component.onCompleted: { scLockedAtStart = !PlanckGUI.views.splashScreenController.viewModel.isUnlocked; scPickFinalePath() }
					Rectangle { anchors.fill: parent; color: "#000000" }
					Item { id: scHandOverClockItem; width: 1; height: 1; opacity: 0 }
					Image {
						id: scBootVidTex
						objectName: "EngineX_BootVideoTex"
						source: scBootView.vidDone ? "" : "file:///tmp/enginex-bootvid-surface.png"
						x: 0; y: 0; width: 2; height: 2; z: -10
						opacity: scBootView.vidActive ? 0.001 : 0
						visible: scBootView.vidActive
						cache: false; asynchronous: false; smooth: true
					}
					Item {
						id: scBootStage
						objectName: "EngineX_BootStage"
						width: 800; height: 1280
						anchors.centerIn: parent
						scale: Math.max(parent.width / 800, parent.height / 1280)
						Item {
							id: scFinale; objectName: "EngineX_BootFinale"; anchors.fill: parent; z: 0
							Image { id: scBootBg; source: "file:///data/enginex/ui/icons/splash/800x1280/finale_bg.jpg"; x: 0; y: 0; width: 800; height: 1280; cache: false; asynchronous: false; smooth: true }
							Item {
								id: scAmbGate_0; opacity: 0.001
								Image {
									id: scAmb_0; source: "file:///data/enginex/ui/icons/splash/800x1280/gust_1.png"
									x: 232.864; y: 273.002; width: 477; height: 278
									scale: 2.002; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Item {
								id: scAmbGate_1; opacity: 0.001
								Image {
									id: scAmb_1; source: "file:///data/enginex/ui/icons/splash/800x1280/gust_2.png"
									x: 751.417; y: -226.094; width: 477; height: 278
									scale: 2.002; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Item {
								id: scAmbGate_2; opacity: 0.001
								Image {
									id: scAmb_2; source: "file:///data/enginex/ui/icons/splash/800x1280/gust_3.png"
									x: -891.174; y: 803.641; width: 477; height: 278
									scale: 2.002; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Item {
								id: scAmbGate_3; opacity: 0.001
								Image {
									id: scAmb_3; source: "file:///data/enginex/ui/icons/splash/800x1280/cloud_shadow.png"
									x: -334.105; y: -108; width: 950; height: 620
									scale: 2.001; opacity: 1
									cache: false; asynchronous: false; smooth: true
								}
							}
							Image { id: scCarHazardOff; objectName: "EngineX_CarOff"; source: "file:///data/enginex/ui/icons/splash/800x1280/car_hazard_off.png"; x: 37; y: 1076; width: 232; height: 92; cache: false; asynchronous: false; smooth: true }
							Image { id: scCarHazardOn; objectName: "EngineX_CarOn"; source: "file:///data/enginex/ui/icons/splash/800x1280/car_hazard_on.png"; x: 36; y: 1076; width: 233; height: 92; opacity: 1; cache: false; asynchronous: false; smooth: true }
							Image { id: scFinaleVignette; source: "file:///data/enginex/ui/icons/splash/800x1280/vignette.png"; x: 0; y: 0; width: 800; height: 1280; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
						}
						Item {
							id: scPrologue; objectName: "EngineX_BootPrologue"; anchors.fill: parent; z: 20; opacity: 1
							Item { id: scProPreLogo; anchors.fill: parent; opacity: 0; visible: false
								Image { id: scProStock; source: "file:///data/enginex/ui/icons/splash/800x1280/stock.png"; x: 0; y: 0; width: 800; height: 1280; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
								Rectangle { id: scProDjCover; x: 513; y: 717; width: 80; height: 90; color: "#000000"; opacity: 0 }
								Rectangle { id: scProSlideMask; x: 205; y: 717; width: 308; height: 90; color: "#000000"; opacity: 0 }
								Item { id: scProSlideGroup; x: 0; y: 0
									Image { id: scProSlideImg; source: "file:///data/enginex/ui/icons/splash/800x1280/slide_part.png"; x: 205; y: 717; width: 308; height: 90; opacity: 0.001; cache: false; asynchronous: false; smooth: true }
									Item { id: scProXaBox; x: 515; y: 747; width: 50; height: 30; clip: true; opacity: 0.001
										Image { source: "file:///data/enginex/ui/icons/splash/800x1280/x_stroke_a.png"; anchors.fill: parent; cache: false; asynchronous: false; smooth: true }
										Rectangle { id: scProXaCover; x: 0; y: 0; width: 50; height: 30; color: "#000000" }
									}
									Item { id: scProXbBox; x: 515; y: 747; width: 50; height: 30; clip: true; opacity: 0.001
										Image { source: "file:///data/enginex/ui/icons/splash/800x1280/x_stroke_b.png"; anchors.fill: parent; cache: false; asynchronous: false; smooth: true }
										Rectangle { id: scProXbCover; x: 0; y: 0; width: 50; height: 30; color: "#000000" }
									}
								}
							Rectangle { id: scProVerMaskPort; x: 560; y: 1170; width: 240; height: 110; color: "#000000"; opacity: 0 }
							Image { id: scProVerGreyPort; source: "file:///data/enginex/ui/icons/splash/800x1280/version_grey.png"; x: 580; y: 1180; width: 220; height: 100; opacity: 0.001; cache: false; asynchronous: false }
							}
							Item { id: scProMidLogo; anchors.fill: parent; opacity: 1
								Image { id: scProLogo; source: "file:///data/enginex/ui/icons/splash/800x1280/logo.png"; x: 0; y: 0; width: 800; height: 1280; opacity: 1; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
								Rectangle { id: scProEngCover; x: 218; y: 717; width: 308; height: 90; color: "#000000"; opacity: 0 }
								Rectangle { id: scProXCover; x: 526; y: 717; width: 58; height: 90; color: "#000000"; opacity: 0 }
								Rectangle { id: scProVerCover; x: 560; y: 1170; width: 240; height: 110; color: "#000000"; opacity: 0 }
							Item { id: scProRmz2Bridge; anchors.fill: parent; opacity: 0.001
								Rectangle { x: 320; y: 480; width: 160; height: 190; color: "#000000" }
								Item { id: scProRmz2Mark; x: 399.5; y: 569.156; width: 0; height: 0; transformOrigin: Item.TopLeft; scale: 1.104
									Image { source: "file:///data/enginex/ui/icons/splash/800x1280/mark.png"; x: -55.418; y: -68.073; width: 110.835; height: 136.147; cache: false; asynchronous: false; smooth: true }
								}
							}
								Item { id: scProFlyIn; anchors.fill: parent; opacity: 0.001
									Item { id: scProFlyOut; anchors.fill: parent; opacity: 1
										Item { id: scProFlyPos; x: 554; y: 762; width: 0; height: 0
											Item { id: scProFlyLiftUp; x: 0; y: 0
												Item { id: scProFlyLiftDown; x: 0; y: 0
													Image { id: scProFlyStartImg; source: "file:///data/enginex/ui/icons/splash/800x1280/fly_x_start.png"; x: -25; y: -15; width: 50; height: 30; opacity: 1; cache: false; asynchronous: false; smooth: true }
													Image { id: scProFlyEndImg; source: "file:///data/enginex/ui/icons/splash/800x1280/fly_x_end.png"; x: -28.5; y: -33.5; width: 57; height: 67; opacity: 0.001; cache: false; asynchronous: false; smooth: true }
												}
											}
										}
									}
								}
							}
							Item { id: scProMarkStage; anchors.fill: parent; opacity: 0.001
								Item { id: scProMarkInner; anchors.fill: parent; opacity: 1
									Rectangle { anchors.fill: parent; color: "#000000" }
									Item { id: scProZoom; x: 399.5; y: 569.156; width: 0; height: 0; transformOrigin: Item.TopLeft; scale: 1
										Image { id: scProFieldVis; source: "file:///data/enginex/ui/icons/splash/800x1280/field_canvas.jpg"; x: -207.097; y: -236.781; width: 414.194; height: 517.742; opacity: 0.001; cache: false; asynchronous: false; smooth: true }
										Image { id: scProMarkX; source: "file:///data/enginex/ui/icons/splash/800x1280/mark_x.png"; x: -55.418; y: -68.073; width: 110.835; height: 136.147; opacity: 1; cache: false; asynchronous: false; smooth: true }
									}
									Item { id: scProIris; x: 399.5; y: 569.156; width: 0; height: 0; transformOrigin: Item.TopLeft; scale: 0.362; opacity: 0.001
										Image { source: "file:///data/enginex/ui/icons/splash/800x1280/iris.png"; x: -1024; y: -1024; width: 2048; height: 2048; cache: false; asynchronous: false; smooth: true }
										Rectangle { x: -5120; y: -5120; width: 10240; height: 4096; color: "#000000" }
										Rectangle { x: -5120; y: 1024; width: 10240; height: 4096; color: "#000000" }
										Rectangle { x: -5120; y: -1024; width: 4096; height: 2048; color: "#000000" }
										Rectangle { x: 1024; y: -1024; width: 4096; height: 2048; color: "#000000" }
									}
								}
								Item { id: scProEndGroup; anchors.fill: parent; opacity: 0.001
									Image { source: "file:///data/enginex/ui/icons/splash/800x1280/end_still.jpg"; x: 0; y: 0; width: 800; height: 1280; cache: false; asynchronous: false; smooth: true }
									Image { source: "file:///data/enginex/ui/icons/splash/800x1280/vignette.png"; x: 0; y: 0; width: 800; height: 1280; cache: false; asynchronous: false; smooth: scBootStage.scale !== 1 }
								}
							}
						}
						Item {
							id: scBootVidReveal
							anchors.fill: parent; z: 50
							visible: scBootView.vidActive
							opacity: scBootView.vidReady ? 0.001 : 0
							ShaderEffect {
								id: scBootVid
								objectName: "EngineX_BootVideo"
								anchors.fill: parent
								opacity: 1
								property variant source: scBootVidTex
								fragmentShader: "file:///data/enginex/ui/icons/splash/bootvid.frag.qsb"
							}
						}
						Image {
							id: scBootTitle
							objectName: "EngineX_BootTitle"
							source: "file:///data/enginex/ui/icons/splash/title.png"
							x: 99; y: 962; width: 598; height: 119
							z: 60; opacity: 0.001
							cache: false; asynchronous: false; smooth: scBootStage.scale !== 1
						}
						Image {
							id: scBootVersion
							objectName: "EngineX_BootVersion"
							source: "file:///data/enginex/ui/icons/splash/version.png"
							anchors.right: parent.right
							anchors.bottom: parent.bottom
							z: 65; opacity: 0.001
							visible: status === Image.Ready && scBootAnim.opacity > 0
							cache: false; asynchronous: false; smooth: scBootStage.scale !== 1
						}
						XAnimator {
							target: scAmb_0; from: 232.864; to: 232.854; duration: 13000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.101538, -20281.204013, 0.203077, -40562.408027, 0.304615, -60843.61204, 0.331256, -60843.61204, 0.357897, -60843.61204, 0.384538, -60843.61204, 0.38459, 404.599777, 0.384641, 61652.811594, 0.384692, 122901.023411, 0.589795, 81934.015608, 0.794897, 40967.007804, 1, 1]
						}
						YAnimator {
							target: scAmb_0; from: 273.002; to: 273.012; duration: 13000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.101538, -6590.06689, 0.203077, -13180.133779, 0.304615, -19770.200669, 0.331256, -19770.200669, 0.357897, -19770.200669, 0.384538, -19770.200669, 0.38459, 131.468506, 0.384641, 20033.137681, 0.384692, 39934.806856, 0.589795, 26623.204571, 0.794897, 13311.602285, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_0; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						XAnimator {
							target: scAmb_1; from: 751.417; to: 751.407; duration: 16000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.015, -2996.086957, 0.03, -5992.173913, 0.045, -8988.26087, 0.071646, -8988.26087, 0.098292, -8988.26087, 0.124938, -8988.26087, 0.124979, 52260.911232, 0.125021, 113510.083333, 0.125062, 174759.255435, 0.416708, 116506.17029, 0.708354, 58253.085145, 1, 1]
						}
						YAnimator {
							target: scAmb_1; from: -226.094; to: -226.084; duration: 16000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.015, -973.532609, 0.03, -1947.065217, 0.045, -2920.597826, 0.071646, -2920.597826, 0.098292, -2920.597826, 0.124938, -2920.597826, 0.124979, 16981.383379, 0.125021, 36883.364583, 0.125062, 56785.345788, 0.416708, 37856.897192, 0.708354, 18928.448596, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_1; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						XAnimator {
							target: scAmb_2; from: -891.174; to: -891.164; duration: 19000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.289123, 57749.138063, 0.578246, 115498.276125, 0.867368, 173247.414188, 0.894018, 173247.414188, 0.920667, 173247.414188, 0.947316, 173247.414188, 0.947351, 111997.58505, 0.947386, 50747.755912, 0.947421, -10502.073227, 0.964947, -7001.382151, 0.982474, -3500.691076, 1, 1]
						}
						YAnimator {
							target: scAmb_2; from: 803.641; to: 803.631; duration: 19000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.289123, 18764.698703, 0.578246, 37529.397407, 0.867368, 56294.09611, 0.894018, 56294.09611, 0.920667, 56294.09611, 0.947316, 56294.09611, 0.947351, 36391.901411, 0.947386, 16489.706712, 0.947421, -3412.487986, 0.964947, -2274.991991, 0.982474, -1137.495995, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_2; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						XAnimator {
							target: scAmb_3; from: -334.105; to: -334.115; duration: 40000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.133333, -38470.175439, 0.266667, -76940.350877, 0.4, -115410.526316, 0.416658, -115410.526316, 0.433317, -115410.526316, 0.449975, -115410.526316, 0.449992, -24046.264035, 0.450008, 67317.998246, 0.450025, 158682.260526, 0.63335, 105788.173684, 0.816675, 52894.086842, 1, 1]
						}
						OpacityAnimator {
							target: scAmbGate_3; from: 0.001; to: 1; duration: 18400; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00029, -0.000334, 0.00058, -0.000667, 0.00087, -0.001001, 0.326667, -0.001001, 0.652464, -0.001001, 0.978261, -0.001001, 0.985507, 0.666333, 0.992754, 1, 1, 1]
						}
						OpacityAnimator {
							target: scCarHazardOn; from: 1; to: 0.999; duration: 1000; running: scBootView.animActive; loops: Animation.Infinite
							easing.type: Easing.Bezier; easing.bezierCurve: [0.094667, 0, 0.189333, 0, 0.284, 0, 0.289333, 333.333333, 0.294667, 666.666667, 0.3, 1000, 0.461333, 1000, 0.622667, 1000, 0.784, 1000, 0.789333, 666.666667, 0.794667, 333.333333, 0.8, 0, 0.866667, 0, 0.933333, 0, 1, 1]
						}
						OpacityAnimator {
							target: scProEngCover; from: 0; to: 1; duration: 2780; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.311751, 0, 0.623501, 0, 0.935252, 0, 0.976017, -0.0183, 0.971116, 0.3886, 1, 1]
						}
						OpacityAnimator {
							target: scProXCover; from: 0; to: 1; duration: 2600; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.331282, 0, 0.662564, 0, 0.993846, 0, 0.995897, 0.333333, 0.997949, 0.666667, 1, 1]
						}
						OpacityAnimator {
							target: scProVerCover; from: 0; to: 1; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.284153, 0, 0.568306, 0, 0.852459, 0, 0.901634, 0, 0.950825, 1, 1, 1]
						}
						OpacityAnimator {
							target: scProRmz2Bridge; from: 0.001; to: 1; duration: 2600; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.002051, -0.000334, 0.004103, -0.000667, 0.006154, -0.001001, 0.335385, -0.001001, 0.664615, -0.001001, 0.993846, -0.001001, 0.995897, 0.332666, 0.997949, 0.666333, 1, 1]
						}
						ScaleAnimator {
							target: scProRmz2Mark; from: 1.104; to: 1; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.284153, 0, 0.568306, 0, 0.852459, 0, 0.901639, 0, 0.95082, 1, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyIn; from: 0.001; to: 1; duration: 2600; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.002051, -0.000334, 0.004103, -0.000667, 0.006154, -0.001001, 0.335385, -0.001001, 0.664615, -0.001001, 0.993846, -0.001001, 0.995897, 0.332666, 0.997949, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyOut; from: 1; to: 0; duration: 3066; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.331594, 0, 0.663188, 0, 0.994781, 0, 0.996521, 0.333333, 0.99826, 0.666667, 1, 1]
						}
						XAnimator {
							target: scProFlyPos; from: 554; to: 399.5; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.284153, 0, 0.568306, 0, 0.852459, 0, 0.901634, 0, 0.950825, 1, 1, 1]
						}
						YAnimator {
							target: scProFlyPos; from: 762; to: 601.5; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.284153, 0, 0.568306, 0, 0.852459, 0, 0.901634, 0, 0.950825, 1, 1, 1]
						}
						YAnimator {
							target: scProFlyLiftUp; from: 0; to: -60; duration: 2825; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.306785, 0, 0.613569, 0, 0.920354, 0, 0.951416, -0.0017, 0.971224, 0.9773, 1, 1]
						}
						YAnimator {
							target: scProFlyLiftDown; from: 0; to: 60; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.308743, 0, 0.617486, 0, 0.92623, 0, 0.950847, -0.0053, 0.970934, 0.9896, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyStartImg; from: 1; to: 0; duration: 2960; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.307995, 0, 0.615991, 0, 0.923986, 0, 0.959918, -0.1568, 0.957318, 1.1609, 1, 1]
						}
						OpacityAnimator {
							target: scProFlyEndImg; from: 0.001; to: 1; duration: 2960; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001802, -0.000334, 0.003604, -0.000667, 0.005405, -0.001001, 0.311599, -0.001001, 0.617793, -0.001001, 0.923986, -0.001001, 0.959918, -0.157958, 0.957318, 1.161061, 1, 1]
						}
						OpacityAnimator {
							target: scProMarkStage; from: 0.001; to: 1; duration: 3050; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001749, -0.000334, 0.003497, -0.000667, 0.005246, -0.001001, 0.335082, -0.001001, 0.664918, -0.001001, 0.994754, -0.001001, 0.996503, 0.332666, 0.998251, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProMidLogo; from: 1; to: 0; duration: 3082; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.331603, 0, 0.663206, 0, 0.994809, 0, 0.996539, 0.333333, 0.99827, 0.666667, 1, 1]
						}
						OpacityAnimator {
							target: scProFieldVis; from: 0.001; to: 1; duration: 3350; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001592, -0.000334, 0.003184, -0.000667, 0.004776, -0.001001, 0.334925, -0.001001, 0.665075, -0.001001, 0.995224, -0.001001, 0.996816, 0.332666, 0.998408, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProIris; from: 0.001; to: 1; duration: 3350; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001592, -0.000334, 0.003184, -0.000667, 0.004776, -0.001001, 0.334925, -0.001001, 0.665075, -0.001001, 0.995224, -0.001001, 0.996816, 0.332666, 0.998408, 0.666333, 1, 1]
						}
						OpacityAnimator {
							target: scProMarkInner; from: 1; to: 0; duration: 4582; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.332169, 0, 0.664339, 0, 0.996508, 0, 0.997672, 0.333333, 0.998836, 0.666667, 1, 1]
						}
						XAnimator {
							target: scProZoom; from: 399.5; to: 400; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						YAnimator {
							target: scProZoom; from: 569.156; to: 537.6; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						ScaleAnimator {
							target: scProZoom; from: 1; to: 4.636; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.922593, 0.2266, 0.862382, 0.5968, 1, 1]
						}
						OpacityAnimator {
							target: scProMarkX; from: 1; to: 0; duration: 4257; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.299786, 0, 0.599572, 0, 0.899359, 0, 0.935298, 0.0328, 0.957751, 0.9818, 1, 1]
						}
						XAnimator {
							target: scProIris; from: 399.5; to: 400; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						YAnimator {
							target: scProIris; from: 569.156; to: 537.6; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.824167, 0, 0.912097, 1, 1, 1]
						}
						ScaleAnimator {
							target: scProIris; from: 0.362; to: 2.778; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.245421, 0, 0.490842, 0, 0.736264, 0, 0.745457, -0.000651, 0.756551, 0.082003, 0.75956, 0.106788, 0.894952, 0.203612, 0.952153, 1.069938, 1, 1]
						}
						OpacityAnimator {
							target: scProEndGroup; from: 0.001; to: 1; duration: 4550; running: scBootView.animActive
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001172, -0.000334, 0.002344, -0.000667, 0.003516, -0.001001, 0.31419, -0.001001, 0.624864, -0.001001, 0.935538, -0.001001, 0.95839, 0.639439, 0.979746, 1.002703, 1, 1]
						}
						OpacityAnimator {
							id: scPrologueVidHide
							target: scPrologue; from: 1; to: 0; duration: 5066; running: scBootView.vidActive && !scBootView.vidUnlocked
							easing.type: Easing.Bezier; easing.bezierCurve: [0.332281, 0, 0.664561, 0, 0.996842, 0, 0.997894, 0.333333, 0.998947, 0.666667, 1, 1]
						}
						OpacityAnimator {
							id: scPrologueFallbackOut
							target: scPrologue; from: 1; to: 0; duration: 5350; running: scBootView.animActive && scBootView.finalePath === 2
							easing.type: Easing.Bezier; easing.bezierCurve: [0.311526, 0, 0.623053, 0, 0.934579, 0, 0.956386, 0.666667, 0.978193, 1, 1, 1]
						}
						OpacityAnimator {
							id: scPrologueEarlyCut
							target: scPrologue; to: 0; duration: 220
							running: scBootView.animActive && scBootView.vidUnlocked
							easing.type: Easing.OutQuad
						}
						OpacityAnimator {
							id: scBootVidDelayGate
							target: scBootVidReveal; from: 0.001; to: 1; duration: 5000; running: scBootView.vidActive && !scBootView.vidUnlocked
							easing.type: Easing.Bezier; easing.bezierCurve: [0.001067, -0.000334, 0.002133, -0.000667, 0.0032, -0.001001, 0.3344, -0.001001, 0.6656, -0.001001, 0.9968, -0.001001, 0.997867, 0.332666, 0.998933, 0.666333, 1, 1]
						}
						OpacityAnimator {
							id: scBootVidHoldFade
							target: scBootVid; from: 1; to: 0; duration: 17737; running: scBootView.vidActive && !scBootView.vidUnlocked
							easing.type: Easing.Bezier; easing.bezierCurve: [0.329199, 0.000333, 0.658398, 0.000667, 0.987597, 0.001, 0.991731, 0.667, 0.995866, 1, 1, 1]
							onFinished: if (!scBootView.vidUnlocked) { scBootView.vidEndedNormally = true; scBootView.vidDone = true }
						}
						OpacityAnimator {
							id: scBootVidEarlyCut
							target: scBootVid; to: 0; duration: 350
							running: scBootView.vidActive && scBootView.vidUnlocked
							easing.type: Easing.OutQuad
							onFinished: scBootView.vidDone = true
						}
						OpacityAnimator {
							id: scTitleNormalIn
							target: scBootTitle; from: 0.001; to: 1; duration: 18600; running: scBootView.animActive && scBootView.finalePath === 1
							easing.type: Easing.Bezier; easing.bezierCurve: [0.000287, -0.000334, 0.000573, -0.000667, 0.00086, -0.001001, 0.315986, -0.001001, 0.631111, -0.001001, 0.946237, -0.001001, 0.964158, 1, 0.982079, 1, 1, 1]
						}
						OpacityAnimator {
							id: scTitleFallbackIn
							target: scBootTitle; from: 0.001; to: 1; duration: 6100; running: scBootView.animActive && scBootView.finalePath === 2
							easing.type: Easing.Bezier; easing.bezierCurve: [0.000874, -0.000334, 0.001749, -0.000667, 0.002623, -0.001001, 0.280437, -0.001001, 0.558251, -0.001001, 0.836066, -0.001001, 0.89071, 1, 0.945355, 1, 1, 1]
						}
						OpacityAnimator {
							id: scTitleEarlyIn
							target: scBootTitle; to: 1; duration: 420; running: scBootView.animActive && scBootView.finalePath === 3
							easing.type: Easing.Bezier; easing.bezierCurve: [0.012698, -0.000334, 0.025397, -0.000667, 0.038095, -0.001001, 0.168254, -0.001001, 0.298413, -0.001001, 0.428571, -0.001001, 0.619048, 1, 0.809524, 1, 1, 1]
						}
						OpacityAnimator {
							id: scHandOverClock
							target: scHandOverClockItem; from: 0; to: 1; duration: 24000; running: scBootView.animActive
							onFinished: scBootView.finaleShown = true
						}
						OpacityAnimator {
							id: scVersionNormalIn
							target: scBootVersion; from: 0.001; to: 1; duration: 18700; running: scBootView.animActive && scBootView.finalePath === 1
							easing.type: Easing.Bezier; easing.bezierCurve: [0.000285, -0.000334, 0.00057, -0.000667, 0.000856, -0.001001, 0.324991, -0.001001, 0.649127, -0.001001, 0.973262, -0.001001, 0.982175, 0.666333, 0.991087, 1, 1, 1]
							onFinished: scBootView.finaleShown = true
						}
						OpacityAnimator {
							id: scVersionFallbackIn
							target: scBootVersion; from: 0.001; to: 1; duration: 6200; running: scBootView.animActive && scBootView.finalePath === 2
							easing.type: Easing.Bezier; easing.bezierCurve: [0.00086, -0.000334, 0.00172, -0.000667, 0.002581, -0.001001, 0.308172, -0.001001, 0.613763, -0.001001, 0.919355, -0.001001, 0.946237, 0.666333, 0.973118, 1, 1, 1]
							onFinished: scBootView.finaleShown = true
						}
						OpacityAnimator {
							id: scVersionEarlyIn
							target: scBootVersion; to: 1; duration: 420; running: scBootView.animActive && scBootView.finalePath === 3
							easing.type: Easing.Bezier; easing.bezierCurve: [0.012698, -0.000334, 0.025397, -0.000667, 0.038095, -0.001001, 0.168254, -0.001001, 0.298413, -0.001001, 0.428571, -0.001001, 0.619048, 0.666333, 0.809524, 1, 1, 1]
							onFinished: scBootView.finaleShown = true
						}
					}
				}
			}
		}

		Image {
			id: overlay
			anchors.fill: parent
            visible: planckQuickView.isMainScreen &&
                source.toString().length > 0 &&
                !(splashscreen.hasConfirmation && !splashscreen.isReady)

            states: [
                State {
                    when: Planck.isInternalBuild()
                    PropertyChanges {
                        target: overlay
                        source: Qt.resolvedUrl(`../img/SplashScreen_InternalOverlay${geometryTag}.png`)
                    }
                },
                State {
                    when: Planck.isBetaBuild()
                    PropertyChanges {
                        target: overlay
                        source: Qt.resolvedUrl(`../img/SplashScreen_BetaOverlay${geometryTag}.png`)
                    }
                }
            ]
        }

        Timer {
            id: scHandOverCap
            property bool expired: false
            interval: 60000; running: true
            onTriggered: expired = true
        }

        SequentialAnimation {
            running: PlanckGUI.views.splashScreenController.viewModel.isUnlocked && (scBootAnim.handOverReady || scHandOverCap.expired)

            PauseAnimation {
                duration: PlanckGUI.views.splashScreenController.viewModel.hasConfirmation ? 0 : 500
            }

            NumberAnimation {
                target: splashscreen
                property: "opacity"
                duration: PlanckGUI.views.splashScreenController.viewModel.hasConfirmation ? 1000 : 2000
                from: 1
                to: 0
                easing.type: Easing.OutQuad
            }

            PropertyAction {
                target: splashscreenLoader
                property: "active"
                value: false
            }
        }

        Loader {
            anchors.fill: parent
            sourceComponent: SplashScreenWithAcknowledgement {}
            active: splashscreen.hasConfirmation && splashscreen.isReady
        }
    }
}
