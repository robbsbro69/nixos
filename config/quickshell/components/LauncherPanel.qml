import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Qt5Compat.GraphicalEffects

PanelWindow {
	id: launcherPanel
	screen: Quickshell.screens.length > 0 ? (root.focusedScreen ?? Quickshell.screens[0]) : undefined
	visible: root.launcherVisible || cardFade.running
	exclusionMode: ExclusionMode.Ignore
	anchors {
		top: true
		bottom: true
		left: true
		right: true
	}
	color: "transparent"
	focusable: true
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "quickshell:launcher"
	WlrLayershell.keyboardFocus: root.launcherVisible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	Rectangle {
		id: backdrop
		anchors.fill: parent
		color: Qt.rgba(0, 0, 0, 0.45)
		opacity: root.launcherVisible ? 1 : 0
		Behavior on opacity {
			NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
		}
		MouseArea {
			anchors.fill: parent
			onClicked: root.launcherVisible = false
		}
	}

	Rectangle {
		id: card
		anchors.centerIn: parent
		width: Math.min(800, parent.width - 80)
		height: Math.min(560, parent.height - 80)
		radius: 24
		color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.96)
		border.width: 1
		border.color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.45)
		scale: root.launcherVisible ? 1 : 0.96
		opacity: root.launcherVisible ? 1 : 0
		Behavior on scale {
			NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
		}
		Behavior on opacity {
			NumberAnimation { id: cardFade; duration: 180; easing.type: Easing.OutCubic }
		}

		// clicks inside the card must not fall through to the backdrop
		MouseArea {
			anchors.fill: parent
			onClicked: {}
		}

		ColumnLayout {
			anchors.fill: parent
			anchors.margins: 22
			spacing: 14
			Item {
				Layout.fillWidth: true
                		Layout.fillHeight: true
				ColumnLayout {
					anchors.fill: parent
                    			spacing: 15
                    			visible: root.activeTab === 0
                    			opacity: root.activeTab === 0 ? 1 : 0
                    			Behavior on opacity { 
						NumberAnimation { 
							duration: 200; 
							easing.type: Easing.OutCubic 
						} 
					}
					Rectangle {
						Layout.fillWidth: true
                        			Layout.preferredHeight: 42
                        			color: root.card(0.5)
                        			radius: 12
                        			border.width: searchInput.activeFocus ? 1 : 0
                        			border.color: root.walColor5
						RowLayout {
							anchors.fill: parent
                            				anchors.leftMargin: 14
                            				anchors.rightMargin: 14
                            				spacing: 10
							Text {
								text: root.launcherModeIcon
                                				color: root.walColor8
                                				font.pixelSize: 14
                                				font.family: "JetBrainsMono Nerd Font"
							}
							TextInput {
								id: searchInput
                                				Layout.fillWidth: true
                                				Layout.fillHeight: true
                                				color: root.walForeground
                                				font.pixelSize: 14
                                				font.family: "JetBrainsMono Nerd Font"
                                				verticalAlignment: TextInput.AlignVCenter
                                				selectByMouse: true
                                				clip: true
								Text {
									text: root.launcherPlaceholder
                                    					color: root.walColor8
                                    					visible: !parent.text
                                    					anchors.left: parent.left
                                    					anchors.verticalCenter: parent.verticalCenter
                                    					font: parent.font
                                    					opacity: 0.6
								}
								onTextChanged: {
									root.searchTerm = text
                                    					root.selectedIndex = 0
                                    					appListView.contentY = 0
								}
								Keys.onPressed: function(event) {
									if (event.key === Qt.Key_Down) {
										root.selectedIndex = Math.min(root.selectedIndex + 1, root.launcherResults.length - 1)
                                        					appListView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                                        					event.accepted = true
									} else if (event.key === Qt.Key_Up) {
										root.selectedIndex = Math.max(root.selectedIndex - 1, 0)
                                        					appListView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                                        					event.accepted = true
									} else if (event.key === Qt.Key_Tab) {
										var pick = root.launcherResults[root.selectedIndex]
										if (pick && pick.kind === "command" && pick.needArg) {
											root.runLauncherCommand(pick.cmd, true)
											event.accepted = true
										}
									} else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
										if (root.launcherResults.length > 0 && root.selectedIndex >= 0 && root.selectedIndex < root.launcherResults.length)
										root.runLauncherResult(root.launcherResults[root.selectedIndex])
										event.accepted = true
									} else if (event.key === Qt.Key_Escape) {
										root.launcherVisible = false
                                        					searchInput.text = ""
                                        					event.accepted = true
								}
							}
							}
							Text {
								visible: searchInput.text.length > 0
                                				text: "󰅖"
                                				color: root.walColor8
                                				font.pixelSize: 12
                                				font.family: "JetBrainsMono Nerd Font"
                                				opacity: clearAppMouse.containsMouse ? 1.0 : 0.7
                                				Behavior on opacity { 
									NumberAnimation { 
										duration: 100 
									} 
								}
								MouseArea {
									id: clearAppMouse
                                    					anchors.fill: parent
                                    					anchors.margins: -4
                                    					hoverEnabled: true
                                    					cursorShape: Qt.PointingHandCursor
									onClicked: {
										searchInput.text = ""
                                        					searchInput.forceActiveFocus()
									}
								}
							}
						}
					}
					Rectangle {
						Layout.fillWidth: true
                        			Layout.fillHeight: true
                        			color: root.card(0.5)
                        			radius: 15
                        			clip: true
						ListView {
							id: appListView
                           				anchors.fill: parent
                            				anchors.margins: 8
                            				spacing: 4
                            				boundsBehavior: Flickable.StopAtBounds
                            				currentIndex: root.selectedIndex
                            				highlightFollowsCurrentItem: true
                            				highlightMoveDuration: 100
                            				model: root.launcherResults

                            				property real targetContentY: 0
                            				property bool animatingScroll: false
							NumberAnimation {
								id: appScrollAnim
                                				target: appListView
                                				property: "contentY"
                                				duration: 300
                                				easing.type: Easing.OutCubic
                                				onFinished: appListView.animatingScroll = false
							}
							function smoothScrollTo(newY) {
								var maxY = Math.max(0, contentHeight - height)
                                				newY = Math.max(0, Math.min(newY, maxY))
                                				if (animatingScroll) {
									appScrollAnim.stop()
								}
								animatingScroll = true
                                				appScrollAnim.from = contentY
                                				appScrollAnim.to = newY
                                				targetContentY = newY
                                				appScrollAnim.start()
							}
							function smoothScrollBy(delta) {
								var base = animatingScroll ? targetContentY : contentY
                                				smoothScrollTo(base + delta)
							}
							MouseArea {
								anchors.fill: parent
                                				propagateComposedEvents: true
                                				onWheel: function(wheel) {
									var step = -wheel.angleDelta.y / 120.0 * 60
                                    					appListView.smoothScrollBy(step)
								}
								onClicked: function(mouse) { 
									mouse.accepted = false 
								}
								onPressed: function(mouse) { 
									mouse.accepted = false 
								}
								onReleased: function(mouse) { 
									mouse.accepted = false 
								}
							}
							delegate: Rectangle {
								width: appListView.width
                                				height: 52
                                				radius: 12
                                				color: {
									if (index === root.selectedIndex)
                                        				return Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.2)
                                    					if (appItemMouse.containsMouse)
                                        				return root.hover(0.05)
                                    					return "transparent"
								}
								Behavior on color { 
									ColorAnimation { 
										duration: 120 
									} 
								}
								Rectangle {
									visible: index === root.selectedIndex
                                    					width: 3
                                    					height: 22
                                    					radius: 2
                                    					color: root.walColor5
                                    					anchors.left: parent.left
                                    					anchors.leftMargin: 4
                                    					anchors.verticalCenter: parent.verticalCenter
								}
								RowLayout {
									anchors.fill: parent
                                    					anchors.leftMargin: 14
                                    					anchors.rightMargin: 14
                                    					anchors.topMargin: 6
                                    					anchors.bottomMargin: 6
                                    					spacing: 12
									Rectangle {
										width: 34
                                        					height: 34
                                        					radius: 8
                                        					color: root.card(0.2)
										Image {
											anchors.centerIn: parent
                                            						width: 24
                                            						height: 24
											source: {
												var icon = modelData.icon
                                                						if (!icon || icon === "") return "image://icon/application-x-executable"
                                                						if (icon.indexOf("/") === 0) return "file://" + icon
                                                						return "image://icon/" + icon
											}
											fillMode: Image.PreserveAspectFit
                                            						asynchronous: true
                                            						cache: true
											onStatusChanged: if (status === Image.Error) { var alt = root.iconFor(modelData.cls || modelData.name); if (alt && alt !== source) source = alt }
										}
									}
									ColumnLayout {
										Layout.fillWidth: true
                                        					spacing: 1
										Text {
											Layout.fillWidth: true
                                            						text: modelData.name
                                            						color: index === root.selectedIndex ? root.walColor5 : root.walForeground
                                            						font.pixelSize: 13
                                            						font.family: modelData.font || "JetBrainsMono Nerd Font"
                                            						font.bold: index === root.selectedIndex
                                            						elide: Text.ElideRight
                                            						Behavior on color { 
												ColorAnimation { 
												duration: 120 
												} 
											}
										}
										Text {
											Layout.fillWidth: true
                                            						text: modelData.sub
                                            						color: root.walColor8
                                            						font.pixelSize: 9
                                            						font.family: "JetBrainsMono Nerd Font"
                                            						elide: Text.ElideRight
                                            						opacity: 0.7
										}
									}
									Text {
										visible: index === root.selectedIndex
                                        					text: "↵"
                                        					color: root.walColor5
                                        					font.pixelSize: 14
                                        					font.family: "JetBrainsMono Nerd Font"
                                       						font.bold: true
									}
								}
								MouseArea {
									id: appItemMouse
                                    					anchors.fill: parent
                                    					hoverEnabled: true
                                    					cursorShape: Qt.PointingHandCursor
                                    					onClicked: root.runLauncherResult(modelData)
                                    					onContainsMouseChanged: {
										if (containsMouse) root.selectedIndex = index
									}
								}
							}
							ScrollBar.vertical: ScrollBar {
								active: true
                                				width: 4
                                				policy: ScrollBar.AsNeeded
							}
						}
						Text {
							anchors.centerIn: parent
                            				visible: root.launcherResults.length === 0
                            				text: root.launcherEmptyText
                            				color: root.walColor8
                            				font.pixelSize: 14
                            				font.family: "JetBrainsMono Nerd Font"
						}
					}
					Rectangle {
						Layout.fillWidth: true
                        			Layout.preferredHeight: 28
                        			color: root.card(0.5)
                        			radius: 10
						RowLayout {
							anchors.fill: parent
                            				anchors.leftMargin: 12
                            				anchors.rightMargin: 12
                            				Text { 
								text: "↑↓ nav"; 
								color: root.walColor8; 
								font.pixelSize: 10; 
								font.family: "JetBrainsMono Nerd Font"; 
								opacity: 0.7 
							}
							Item { 
								Layout.fillWidth: true 
							}
							Text { 
								text: root.launcherActionHint; 
								color: root.walColor8; 
								font.pixelSize: 10; 
								font.family: "JetBrainsMono Nerd Font"; 
								opacity: 0.7 
							}
							Item { 
								Layout.fillWidth: true 
							}
							Text { 
								text: "esc close"; 
								color: root.walColor8; 
								font.pixelSize: 10; 
								font.family: "JetBrainsMono Nerd Font"; 
								opacity: 0.7 
							}
						}
					}
				}
				ColumnLayout {
					anchors.fill: parent
                    			spacing: 15
                    			visible: root.activeTab === 1
                    			opacity: root.activeTab === 1 ? 1 : 0
                    			Behavior on opacity { 
						NumberAnimation { 
							duration: 200; 
							easing.type: Easing.OutCubic 
						} 
					}
					Rectangle {
						Layout.fillWidth: true
                        			Layout.preferredHeight: 42
                        			color: root.card(0.5)
                        			radius: 12
                        			border.width: wallSearchInput.activeFocus ? 1 : 0
                        			border.color: root.walColor13
						RowLayout {
							anchors.fill: parent
                            				anchors.leftMargin: 14
                            				anchors.rightMargin: 14
                           				spacing: 10
							Text {
								text: ""
								color: root.walColor8
                                				font.pixelSize: 14
                                				font.family: "JetBrainsMono Nerd Font"
							}
							TextInput {
								id: wallSearchInput
                                				Layout.fillWidth: true
                                				Layout.fillHeight: true
                                				color: root.walForeground
                                				font.pixelSize: 14
                                				font.family: "JetBrainsMono Nerd Font"
                                				verticalAlignment: TextInput.AlignVCenter
                                				selectByMouse: true
                                				clip: true
                                				Text {
									text: "Search wallpapers..."
                                    					color: root.walColor8
                                    					visible: !parent.text
                                    					anchors.left: parent.left
                                    					anchors.verticalCenter: parent.verticalCenter
                                    					font: parent.font
                                    					opacity: 0.6
								}
								onTextChanged: {
									root.wallSearchTerm = text.toLowerCase()
                                    					root.wallSelectedIndex = 0
                                    					wallGridView.contentY = 0
								}
								Keys.onPressed: function(event) {
									var cols = 4
                                    					var total = root.filteredWallpapers.length
									if (event.key === Qt.Key_Right) {
										root.wallSelectedIndex = Math.min(root.wallSelectedIndex + 1, total - 1)
                                        					wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        					event.accepted = true
									} else if (event.key === Qt.Key_Left) {
										root.wallSelectedIndex = Math.max(root.wallSelectedIndex - 1, 0)
                                        					wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        					event.accepted = true
									} else if (event.key === Qt.Key_Down) {
										root.wallSelectedIndex = Math.min(root.wallSelectedIndex + cols, total - 1)
                                        					wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        					event.accepted = true
									} else if (event.key === Qt.Key_Up) {
										root.wallSelectedIndex = Math.max(root.wallSelectedIndex - cols, 0)
                                        					wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        					event.accepted = true
									} else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
										if (total > 0 && root.wallSelectedIndex >= 0 && root.wallSelectedIndex < total)
                                            					root.applyWallpaper(root.filteredWallpapers[root.wallSelectedIndex])
                                        					event.accepted = true
									} else if (event.key === Qt.Key_Escape) {
										root.launcherVisible = false
                                        					wallSearchInput.text = ""
                                        					event.accepted = true
								}
							}
							}
							Rectangle {
								id: wallCatButton
								Layout.preferredHeight: 26
								Layout.preferredWidth: wallCatLabel.implicitWidth + 34
								radius: 8
								color: (wallCatButtonMouse.containsMouse || wallCatPopup.visible) ? root.hover(0.12) : root.card(0.25)
								border.width: wallCatPopup.visible ? 1 : 0
								border.color: root.walColor13
								RowLayout {
									anchors.fill: parent
									anchors.leftMargin: 10
									anchors.rightMargin: 8
									spacing: 6
									Text {
										id: wallCatLabel
										text: root.wallCategory
										color: root.walForeground
										font.pixelSize: 11
										font.family: "JetBrainsMono Nerd Font"
										elide: Text.ElideRight
									}
									Text {
										text: "󰅀"
										color: root.walColor8
										font.pixelSize: 10
										font.family: "JetBrainsMono Nerd Font"
									}
								}
								MouseArea {
									id: wallCatButtonMouse
									anchors.fill: parent
									hoverEnabled: true
									cursorShape: Qt.PointingHandCursor
									onClicked: wallCatPopup.opened ? wallCatPopup.close() : wallCatPopup.open()
								}
								Popup {
									id: wallCatPopup
									y: wallCatButton.height + 6
									x: wallCatButton.width - width
									width: Math.max(160, wallCatButton.width)
									padding: 6
									background: Rectangle {
										color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.98)
										radius: 10
										border.width: 1
										border.color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.45)
									}
									contentItem: Column {
										spacing: 2
										Repeater {
											model: root.wallpaperCategories
											delegate: Rectangle {
												width: wallCatPopup.width - 12
												height: 28
												radius: 6
												color: {
													if (modelData === root.wallCategory) return Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.25)
													if (catItemMouse.containsMouse) return root.hover(0.08)
													return "transparent"
												}
												Text {
													anchors.fill: parent
													anchors.leftMargin: 10
													verticalAlignment: Text.AlignVCenter
													text: modelData
													color: modelData === root.wallCategory ? root.walColor5 : root.walForeground
													font.pixelSize: 11
													font.family: "JetBrainsMono Nerd Font"
													elide: Text.ElideRight
												}
												MouseArea {
													id: catItemMouse
													anchors.fill: parent
													hoverEnabled: true
													cursorShape: Qt.PointingHandCursor
													onClicked: {
														root.setWallCategory(modelData)
														wallGridView.contentY = 0
														wallCatPopup.close()
														wallSearchInput.forceActiveFocus()
													}
												}
											}
										}
									}
								}
							}
							Text {
								visible: wallSearchInput.text.length > 0
                                				text: "󰅖"
                                				color: root.walColor8
                                				font.pixelSize: 12
                                				font.family: "JetBrainsMono Nerd Font"
                                				opacity: clearWallMouse.containsMouse ? 1.0 : 0.7
                                				Behavior on opacity { 
									NumberAnimation { 
										duration: 100 
									} 
								}
								MouseArea {
									id: clearWallMouse
                                    					anchors.fill: parent
                                    					anchors.margins: -4
                                    					hoverEnabled: true
                                    					cursorShape: Qt.PointingHandCursor
                                    					onClicked: {
										wallSearchInput.text = ""
                                        					wallSearchInput.forceActiveFocus()
									}
								}
							}
						}
					}
					Rectangle {
						Layout.fillWidth: true
                        			Layout.fillHeight: true
                        			color: root.card(0.5)
                        			radius: 15
                        			clip: true
						GridView {
							id: wallGridView
                            				anchors.fill: parent
                            				anchors.margins: 10
							cellWidth: Math.floor(width / 4)
                            				cellHeight: cellWidth * 0.65 + 30
                            				boundsBehavior: Flickable.StopAtBounds
                            				clip: true
                            				cacheBuffer: 400
                            				model: root.filteredWallpapers
                            				property real targetContentY: 0
                            				property bool animatingScroll: false
							NumberAnimation {
								id: wallScrollAnim
                                				target: wallGridView
                                				property: "contentY"
                                				duration: 300
                                				easing.type: Easing.OutCubic
                                				onFinished: wallGridView.animatingScroll = false
							}
							function smoothScrollTo(newY) {
								var maxY = Math.max(0, contentHeight - height)
								newY = Math.max(0, Math.min(newY, maxY))
								if (animatingScroll) {
									wallScrollAnim.stop()
								}
								animatingScroll = true
                                				wallScrollAnim.from = contentY
                                				wallScrollAnim.to = newY
                                				targetContentY = newY
                                				wallScrollAnim.start()
							}
							function smoothScrollBy(delta) {
								var base = animatingScroll ? targetContentY : contentY
								smoothScrollTo(base + delta)
							}
							MouseArea {
								anchors.fill: parent
                                				propagateComposedEvents: true
                                				onWheel: function(wheel) {
									var step = -wheel.angleDelta.y / 120.0 * (wallGridView.cellHeight * 0.6)
                                    					wallGridView.smoothScrollBy(step)
								}
								onClicked: function(mouse) { 
									mouse.accepted = false 
								}
								onPressed: function(mouse) { 
									mouse.accepted = false 
								}
								onReleased: function(mouse) { 
									mouse.accepted = false 
								}
							}
							delegate: Item {
								width: wallGridView.cellWidth
                                				height: wallGridView.cellHeight
								Rectangle {
									anchors.fill: parent
                                    					anchors.margins: 4
                                    					radius: 10
									color: {
										if (index === root.wallSelectedIndex)
										return Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.25)
                                        					if (wallItemMouse.containsMouse)
                                            					return root.hover(0.08)
                                        					return root.card(0.2)
									}
									border.width: {
										if (modelData.path === root.currentWallpaper) return 2
										if (index === root.wallSelectedIndex) return 1
										return 0
									}
									border.color: modelData.path === root.currentWallpaper ? root.walColor2 : root.walColor13
									Behavior on color { 
										ColorAnimation { 
											duration: 120 
										} 
									}
									ColumnLayout {
										anchors.fill: parent
                                        					anchors.margins: 4
                                        					spacing: 2
										Item {
											Layout.fillWidth: true
                                            						Layout.fillHeight: true
											Rectangle {
												anchors.fill: parent
                                                						radius: 7
                                                						color: Qt.rgba(0.3, 0.3, 0.3, 0.3)
                                                						visible: wallThumbImage.status !== Image.Ready
											}
											Image {
												id: wallThumbImage
                                                						anchors.fill: parent
                                                						property string thumbHash: (root.wallpaperHashes && root.wallpaperHashes[modelData.path]) ? root.wallpaperHashes[modelData.path] : ""
                                                						source: thumbHash ? "file://" + Quickshell.env("HOME") + "/.cache/wallpaper-thumbs/" + thumbHash + ".jpg" : ""
                                                						fillMode: Image.PreserveAspectCrop
                                                						smooth: false
                                                						asynchronous: true
                                                						cache: true
                                                						sourceSize.width: 180
                                                						sourceSize.height: 120
                                               							visible: false
                                                						onStatusChanged: {
												if (status === Image.Error && modelData.path)
                                                        					source = "file://" + modelData.path
												}
											}
											Rectangle {
												id: wallThumbMaskRect
                                                						anchors.fill: parent
                                                						radius: 7
                                               							visible: false
											}
											OpacityMask {
												anchors.fill: parent
                                                						source: wallThumbImage
                                                						maskSource: wallThumbMaskRect
											}
											Rectangle {
												visible: modelData.path === root.currentWallpaper
                                                						anchors.top: parent.top
                                                						anchors.right: parent.right
                                                						anchors.margins: 3
                                                						width: 16
                                                						height: 16
                                                						radius: 8
                                                						color: root.walColor2
												Text {
												anchors.centerIn: parent
                                                    						text: "󰄬"
                                                    						color: root.walBackground
                                                    						font.pixelSize: 10
                                                    						font.family: "JetBrainsMono Nerd Font"
												}
											}
										}
										Text {
											Layout.fillWidth: true
                                            						Layout.preferredHeight: 22
                                            						text: modelData.name
                                            						color: {
												if (modelData.path === root.currentWallpaper) return root.walColor2
                                                						if (index === root.wallSelectedIndex) return root.walColor13
                                                						return root.walForeground
											}
											font.pixelSize: 8
                                            						font.family: "JetBrainsMono Nerd Font"
                                           						font.bold: index === root.wallSelectedIndex || modelData.path === root.currentWallpaper
                                            						elide: Text.ElideMiddle
                                            						horizontalAlignment: Text.AlignHCenter
                                            						verticalAlignment: Text.AlignVCenter
                                            						Behavior on color { 
												ColorAnimation { 
												duration: 120 
												} 
											}
										}
									}
									MouseArea {
										id: wallItemMouse
                                        					anchors.fill: parent
                                        					hoverEnabled: true
                                        					cursorShape: Qt.PointingHandCursor
                                        					onClicked: root.applyWallpaper(modelData)
                                        					onContainsMouseChanged: {
											if (containsMouse) root.wallSelectedIndex = index
										}
									}
								}
							}
							ScrollBar.vertical: ScrollBar {
								active: true
								width: 4
								policy: ScrollBar.AsNeeded
							}
						}
						Text {
							anchors.centerIn: parent
                            				visible: root.wallsLoaded && root.filteredWallpapers.length === 0
                            				text: "No wallpapers found"
                            				color: root.walColor8
                            				font.pixelSize: 14
                            				font.family: "JetBrainsMono Nerd Font"
						}
						Text {
							anchors.centerIn: parent
                            				visible: !root.wallsLoaded && root.wallpaperList.length === 0
                            				text: "Loading..."
                            				color: root.walColor8
                            				font.pixelSize: 13
                            				font.family: "JetBrainsMono Nerd Font"
                            				SequentialAnimation on opacity {
								loops: Animation.Infinite
                                				NumberAnimation { 
									from: 0.4; 
									to: 1.0; 
									duration: 600; 
									easing.type: Easing.InOutSine 
								}
								NumberAnimation { 
									from: 1.0; 
									to: 0.4; 
									duration: 600; 
									easing.type: Easing.InOutSine 
								}
							}
						}
					}
					Rectangle {
						Layout.fillWidth: true
                        			Layout.preferredHeight: 28
                        			color: root.card(0.5)
                        			radius: 10
						RowLayout {
							anchors.fill: parent
                            				anchors.leftMargin: 12
                            				anchors.rightMargin: 12
                            				Text { 
								text: "←→↑↓ nav"; 
								color: root.walColor8; 
								font.pixelSize: 10; 
								font.family: "JetBrainsMono Nerd Font"; opacity: 0.7 
							}
							Item { 
								Layout.fillWidth: true 
							}
                            				Text { 
								text: "↵ apply"; 
								color: root.walColor8; 
								font.pixelSize: 10; 
								font.family: "JetBrainsMono Nerd Font"; 
								opacity: 0.7 
							}
							Item { 
								Layout.fillWidth: true 
							}
                            				Text { 
								text: "esc close"; 
								color: root.walColor8; 
								font.pixelSize: 10; 
								font.family: "JetBrainsMono Nerd Font"; 
								opacity: 0.7 
							}
						}
					}
				}
			}
		}
	}
	Connections {
		target: root
		function onLauncherVisibleChanged() {
			if (root.launcherVisible) {
				searchInput.text = ""
				wallSearchInput.text = ""
				root.wallCategory = "All"
				root.selectedIndex = 0
				root.wallSelectedIndex = 0
				appListView.contentY = 0
				wallGridView.contentY = 0
				loadUsageProc.running = true
				currentWallProc.running = true
				Qt.callLater(function() {
					if (root.activeTab === 0) searchInput.forceActiveFocus()
					else {
						root.loadWallpapers()
						wallSearchInput.forceActiveFocus()
					}
				})
			} else {
				searchInput.text = ""
				wallSearchInput.text = ""
				searchInput.focus = false
				wallSearchInput.focus = false
			}
		}
		function onActiveTabChanged() {
			if (!root.launcherVisible) return
			if (root.activeTab === 1) {
				root.loadWallpapers()
				wallSearchInput.forceActiveFocus()
			} else {
				searchInput.forceActiveFocus()
			}
		}
		function onLauncherTextRequested(text) {
			searchInput.text = text
			searchInput.cursorPosition = text.length
			searchInput.forceActiveFocus()
		}
		function onLauncherResultsChanged() {
			if (root.selectedIndex >= root.launcherResults.length)
				root.selectedIndex = Math.max(0, root.launcherResults.length - 1)
		}
		function onWallSelectedIndexChanged() {
			if (root.activeTab === 1)
			wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
		}
	}
}
