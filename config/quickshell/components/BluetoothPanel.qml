import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

PanelWindow {
	id: btPanel
	screen: Quickshell.screens.length > 0 ? (root.focusedScreen ?? Quickshell.screens[0]) : undefined
    	visible: true
    	exclusionMode: ExclusionMode.Ignore
	anchors {
		top: root.barVertical ? true : root.barPosition === "top"
		bottom: root.barVertical ? false : root.barPosition !== "top"
		left: root.barVertical ? root.barPosition === "left" : false
		right: root.barVertical ? root.barPosition === "right" : true
	}
	margins {
		top: root.barVertical ? root.popTop(implicitHeight, screen) : (root.btVisible ? root.barGapV : -350)
		bottom: root.barVertical ? 0 : (root.btVisible ? root.barGapV : -350)
		left: root.barVertical && root.barPosition === "left" ? (root.btVisible ? root.sideOpenX() : root.sideClosedX(implicitWidth)) : 0
		right: root.barVertical && root.barPosition === "right" ? (root.btVisible ? root.sideOpenX() : root.sideClosedX(implicitWidth))
			: ((root.btVisible ? root.popRightAt(popC, implicitWidth, screen) : -350) + root.barInsetRight)
	}
	// remember where it was opened from (i3 style), so it doesn't follow later clicks
	property real popC: -1
	Connections { target: root; function onBtVisibleChanged() { if (root.btVisible) popC = root.popAnchor() } }
	// BlueZ device-class → Nerd Font glyph (falls back to the connection state icon)
	function btDevIcon(kind, connected) {
		if (kind === "input-keyboard") return "󰌌"
		if (kind === "input-mouse") return "󰍽"
		if (kind === "audio-headset" || kind === "audio-card") return "󰋋"
		if (kind === "phone") return "󰏲"
		return connected ? "󰂱" : "󰂲"
	}
	implicitHeight: 460
    	implicitWidth: 320
    	color: "transparent"
    	focusable: true
    	WlrLayershell.keyboardFocus: root.btVisible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    	Behavior on margins.right { 
		NumberAnimation { 
			duration: 300; 
			easing.type: Easing.OutCubic 
		} 
	}
	Behavior on margins.left { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
	Item {
		anchors.fill: parent
		focus: root.btVisible
		Keys.onPressed: function(event) {
			if (event.key === Qt.Key_Escape) {
				root.btVisible = false
				event.accepted = true
			}
		}
		Rectangle {
			anchors.fill: parent
			color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.95)
			radius: 20
border.width: 1
    border.color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.45)
			ColumnLayout {
				anchors.fill: parent
				anchors.margins: 18
				spacing: 12
				RowLayout {
					Layout.fillWidth: true
					Text {
						text: "󰂯"
						color: root.walColor5
						font.pixelSize: 22
						font.family: "JetBrainsMono Nerd Font"
					}
					Text {
						text: "Bluetooth"
						color: root.walColor5
						font.pixelSize: 16
						font.bold: true
						font.family: "JetBrainsMono Nerd Font"
					}
					Item { 
						Layout.fillWidth: true 
					}
					Rectangle {
						width: 44
                        			height: 24
                        			radius: 12
                        			color: root.btEnabled ? root.walColor5 : Qt.rgba(0.3, 0.3, 0.3, 0.5)
                        			Behavior on color { 
							ColorAnimation { 
								duration: 200 
							} 
						}
						Rectangle {
							width: 20
							height: 20
                            				radius: 10
                            				y: 2
                            				x: root.btEnabled ? 22 : 2
                            				color: root.walBackground
							Behavior on x { 
								NumberAnimation { 
									duration: 200; 
									easing.type: Easing.OutCubic 
								} 
							}
						}
						MouseArea {
							anchors.fill: parent
							cursorShape: Qt.PointingHandCursor
							onClicked: {
								if (root.btEnabled)
								btToggleOffProc.running = true
								else
								btToggleOnProc.running = true
							}
						}
					}
				}
				Text {
					text: "Paired Devices"
                    			color: root.walColor8
                    			font.pixelSize: 11
                    			font.family: "JetBrainsMono Nerd Font"
                    			visible: root.btEnabled
				}
				Rectangle {
					Layout.fillWidth: true
                    			Layout.preferredHeight: 180
                    			color: root.card(0.5)
                    			radius: 12
                    			clip: true
                    			visible: root.btEnabled
                    			ListView {
						anchors.fill: parent
                        			anchors.margins: 6
                        			spacing: 4
                        			boundsBehavior: Flickable.StopAtBounds
                        			model: root.btPairedDevices
                        			delegate: Rectangle {
							width: parent ? parent.width : 0
                            				height: 48
                            				radius: 10
                            				color: btPairedMa.containsMouse ? root.hover(0.08) : "transparent"
                            				Behavior on color { 
								ColorAnimation { 
									duration: 120 
								} 
							}
							RowLayout {
								anchors.fill: parent
                                				anchors.leftMargin: 10
                                				anchors.rightMargin: 10
                                				spacing: 10
								Text {
									text: btPanel.btDevIcon(modelData.icon, modelData.connected)
                                    					color: modelData.connected ? root.walColor2 : root.walColor8
                                    					font.pixelSize: 18
                                    					font.family: "JetBrainsMono Nerd Font"
								}
								ColumnLayout {
									Layout.fillWidth: true
									spacing: 1
									Text {
										text: modelData.name
                                        					color: modelData.connected ? root.walColor2 : root.walForeground
                                        					font.pixelSize: 12
                                        					font.bold: modelData.connected
                                        					font.family: "JetBrainsMono Nerd Font"
                                        					elide: Text.ElideRight
                                        					Layout.fillWidth: true
									}
									Text {
										text: {
											if (root.btConnectingMAC === modelData.mac) return "Connecting..."
											if (modelData.connected) return "Connected"
											var err = root.btErrors[modelData.mac]
											if (err) return err
											return "Paired"
										}
										color: (!modelData.connected && root.btErrors[modelData.mac]) ? root.walColor1 : root.walColor8
										font.pixelSize: 9
										font.family: "JetBrainsMono Nerd Font"
										elide: Text.ElideRight
										Layout.fillWidth: true
									}
								}
								Text {
									visible: modelData.connected && modelData.battery >= 0
									Layout.alignment: Qt.AlignVCenter
									text: {
										var b = modelData.battery
										var ic = "󰁹"
										if (b <= 10) ic = "󰂎"
										else if (b <= 20) ic = "󰁺"
										else if (b <= 30) ic = "󰁻"
										else if (b <= 40) ic = "󰁼"
										else if (b <= 50) ic = "󰁽"
										else if (b <= 60) ic = "󰁾"
										else if (b <= 70) ic = "󰁿"
										else if (b <= 80) ic = "󰂀"
										else if (b <= 90) ic = "󰂁"
										return ic + " " + b + "%"
									}
									color: modelData.battery <= 20 ? root.walColor1 : root.walColor8
									font.pixelSize: 10
									font.family: "JetBrainsMono Nerd Font"
								}
								Rectangle {
									width: 28
                                    					height: 28
                                    					radius: 8
                                    					color: btConnBtnMa.containsMouse ? root.hover(0.1) : "transparent"
									Text {
										anchors.centerIn: parent
										text: modelData.connected ? "󰅖" : "󰐕"
										color: modelData.connected ? root.walColor1 : root.walColor5
										font.pixelSize: 12
										font.family: "JetBrainsMono Nerd Font"
									}
									MouseArea {
										id: btConnBtnMa
										anchors.fill: parent
                                        					hoverEnabled: true
                                        					cursorShape: Qt.PointingHandCursor
                                        					onClicked: {
											if (modelData.connected)
                                                					root.disconnectBt(modelData.mac)
											else
                                                					root.connectBt(modelData.mac)
										}
									}
								}
								Rectangle {
									visible: !modelData.connected && (btPairedMa.containsMouse || !!root.btErrors[modelData.mac])
									width: 28
									height: 28
									radius: 8
									color: btRepairMa.containsMouse ? root.hover(0.1) : "transparent"
									Text {
										anchors.centerIn: parent
										text: "󰑓"
										color: root.walColor5
										font.pixelSize: 12
										font.family: "JetBrainsMono Nerd Font"
									}
									MouseArea {
										id: btRepairMa
										anchors.fill: parent
										hoverEnabled: true
										cursorShape: Qt.PointingHandCursor
										onClicked: root.repairBt(modelData.mac)
									}
								}
								Rectangle {
									width: 28
									height: 28
                                    					radius: 8
                                    					color: btForgetMa.containsMouse ? root.hover(0.1) : "transparent"
									Text {
										anchors.centerIn: parent
                                        					text: "󰆴"
                                        					color: root.walColor8
                                        					font.pixelSize: 12
                                        					font.family: "JetBrainsMono Nerd Font"
									}
									MouseArea {
										id: btForgetMa
                                        					anchors.fill: parent
                                        					hoverEnabled: true
                                        					cursorShape: Qt.PointingHandCursor
                                        					onClicked: root.forgetBt(modelData.mac)
									}
								}
							}
							MouseArea {
								id: btPairedMa
                                				anchors.fill: parent
                                				hoverEnabled: true
                                				z: -1
								onClicked: {
									if (modelData.connected)
                                        				root.disconnectBt(modelData.mac)
                                    					else
                                        				root.connectBt(modelData.mac)
								}
							}
						}
						ScrollBar.vertical: ScrollBar { 
							active: true; 
							width: 4 
						}
					}
					Text {
						anchors.centerIn: parent
						visible: root.btPairedDevices.length === 0
						text: "No paired devices"
						color: root.walColor8
						font.pixelSize: 12
						font.family: "JetBrainsMono Nerd Font"
					}
				}
				RowLayout {
					Layout.fillWidth: true
					visible: root.btEnabled
					Text {
						text: "Available Devices"
						color: root.walColor8
						font.pixelSize: 11
						font.family: "JetBrainsMono Nerd Font"
					}
					Item { 
						Layout.fillWidth: true 
					}
					Rectangle {
						width: 60
						height: 24
						radius: 6
						color: btScanBtnMa.containsMouse ? Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.2) : root.card(0.5)
						Text {
							anchors.centerIn: parent
							text: root.btScanning ? "Scanning" : "Scan"
							color: root.walColor5
							font.pixelSize: 10
							font.family: "JetBrainsMono Nerd Font"
						}
						MouseArea {
							id: btScanBtnMa
                            				anchors.fill: parent
                            				hoverEnabled: true
                            				cursorShape: Qt.PointingHandCursor
							onClicked: {
								if (!root.btScanning) {
									root.btScanning = true
                                    					root.btAvailableDevices = []
                                    					btScanProc.running = true
								}
							}
						}
					}
				}
				Rectangle {
					Layout.fillWidth: true
                    			Layout.fillHeight: true
                    			color: root.card(0.5)
                    			radius: 12
                    			clip: true
                    			visible: root.btEnabled
					ListView {
						anchors.fill: parent
                        			anchors.margins: 6
                        			spacing: 4
                        			boundsBehavior: Flickable.StopAtBounds
                        			model: root.btAvailableDevices
						delegate: Rectangle {
							width: parent ? parent.width : 0
                            				height: 44
                            				radius: 10
                            				color: btAvailMa.containsMouse ? root.hover(0.08) : "transparent"
                            				Behavior on color { 
								ColorAnimation { 
									duration: 120 
								} 
							}
							RowLayout {
								anchors.fill: parent
                                				anchors.leftMargin: 10
                                				anchors.rightMargin: 10
                                				spacing: 10
								Text {
									text: "󰂲"
                                    					color: root.walColor8
                                    					font.pixelSize: 16
                                    					font.family: "JetBrainsMono Nerd Font"
								}
								Text {
									text: modelData.name
                                    					color: root.walForeground
                                    					font.pixelSize: 12
                                    					font.family: "JetBrainsMono Nerd Font"
                                    					elide: Text.ElideRight
                                    					Layout.fillWidth: true
								}
								Text {
									visible: root.btConnectingMAC === modelData.mac
									text: "..."
                                    					color: root.walColor8
                                    					font.pixelSize: 12
                                    					font.family: "JetBrainsMono Nerd Font"
								}
							}
							MouseArea {
								id: btAvailMa
                                				anchors.fill: parent
                                				hoverEnabled: true
                                				cursorShape: Qt.PointingHandCursor
                                				onClicked: root.pairBt(modelData.mac)
							}
						}
						ScrollBar.vertical: ScrollBar { 
							active: true; 
							width: 4 
						}
					}
					Text {
						anchors.centerIn: parent
                        			visible: root.btAvailableDevices.length === 0 && !root.btScanning
                        			text: "Press Scan to find devices"
                        			color: root.walColor8
                        			font.pixelSize: 11
                        			font.family: "JetBrainsMono Nerd Font"
					}
					Text {
						anchors.centerIn: parent
						visible: root.btScanning
                        			text: "Scanning..."
                        			color: root.walColor8
                        			font.pixelSize: 11
                        			font.family: "JetBrainsMono Nerd Font"
					}
				}
				Rectangle {
					Layout.fillWidth: true
					Layout.fillHeight: true
                    			visible: !root.btEnabled
                    			color: "transparent"
                    			Text {
						anchors.centerIn: parent
                        			text: "Bluetooth is off"
                        			color: root.walColor8
                        			font.pixelSize: 13
                        			font.family: "JetBrainsMono Nerd Font"
					}
				}
			}
		}
	}
	Connections {
		target: root
		function onBtVisibleChanged() {
			if (root.btVisible) {
				focusTimer.start()
			}
		}
	}
	Timer {
		id: focusTimer
		interval: 50
		repeat: false
		onTriggered: {
			btPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.Exclusive
			releaseTimer.start()
		}
	}
	Timer {
		id: releaseTimer
		interval: 100
		repeat: false
		onTriggered: {
			btPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.OnDemand
		}
	}
}
