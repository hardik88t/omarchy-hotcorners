import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "HotCornersModel.js" as Model

// Bar widget & visual mouse-first configuration card for hardik88t.hotcorners.
// Features an interactive mini-screen corner map, Normal / Ctrl+ mode tabs,
// per-zone Shift Lock toggle, direct inline action picker, and settings view.
BarWidget {
  id: root
  moduleName: "hardik88t.hotcorners"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property var hcService: bar && bar.shell ? bar.shell.serviceFor("hardik88t.hotcorners") : null
  readonly property var cfg: hcService ? hcService.config : Model.defaultConfig()
  readonly property bool hotCornersActive: hcService ? hcService.hotCornersActive : true
  readonly property int enabledZonesCount: hcService ? hcService.enabledZonesCount : 4

  property bool popupOpen: false
  property string selectedZone: "bottom-left"
  property string activeModeTab: "normal"   // "normal" | "ctrl"
  property string viewMode: "zones"         // "zones" | "picker" | "settings"
  property string pickerTriggerKey: ""
  property string pickerTriggerLabel: ""
  property bool pickerIsScroll: false

  readonly property var currentZoneCfg: cfg && cfg.zones && cfg.zones[selectedZone]
    ? cfg.zones[selectedZone]
    : Model.defaultConfig().zones["bottom-left"]

  function close() {
    popupOpen = false
    viewMode = "zones"
  }

  function openPicker(triggerKey, triggerLabel, isScroll) {
    pickerTriggerKey = triggerKey
    pickerTriggerLabel = triggerLabel
    pickerIsScroll = isScroll
    viewMode = "picker"
  }

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  function actionLabel(actionId) {
    return strings.t("action." + (actionId || "none"))
  }

  function hintLabel(mode) {
    return strings.t("hint." + (mode || "hover"))
  }

  function zoneCfgFor(id) {
    return root.cfg && root.cfg.zones && root.cfg.zones[id] ? root.cfg.zones[id] : null
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰆟"
    opacity: root.hotCornersActive ? 1.0 : 0.45
    tooltipText: root.hotCornersActive
      ? strings.t("tooltip.on").arg(Commons.I18n.formatNumber(root.enabledZonesCount))
      : strings.t("tooltip.off")

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic }
    }

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        if (root.hcService) root.hcService.toggleMaster()
      } else {
        root.popupOpen = !root.popupOpen
        if (root.popupOpen) root.viewMode = "zones"
      }
    }
  }

  // Reusable corner/edge hotspot button inside the mini-screen preview
  component ScreenHotspot: Rectangle {
    property string zoneId: ""
    property string label: ""
    readonly property var zc: root.zoneCfgFor(zoneId)
    readonly property bool isOn: !!zc && !!zc.active
    readonly property bool isShift: !!zc && !!zc.requireShift
    readonly property bool isSelected: root.selectedZone === zoneId

    radius: Style.space(5)
    color: isSelected
      ? Util.alpha(Commons.Color.accent, 0.34)
      : (isOn
          ? (spotMouse.containsMouse ? Util.alpha(Commons.Color.accent, 0.22) : Util.alpha(Commons.Color.accent, 0.14))
          : (spotMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.12) : Util.alpha(Commons.Color.popups.text, 0.05)))
    border.width: isSelected ? 1.5 : 1
    border.color: isSelected
      ? Commons.Color.accent
      : (isOn ? Util.alpha(Commons.Color.accent, 0.45) : Util.alpha(Commons.Color.popups.text, 0.14))

    Behavior on color {
      ColorAnimation { duration: Style.duration(120) }
    }

    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: isShift ? (label + " ⇧") : label
      color: isSelected || isOn ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.55)
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: isSelected || isOn
    }

    MouseArea {
      id: spotMouse
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      onClicked: function(mouse) {
        if (mouse.button === Qt.RightButton) {
          if (root.hcService) root.hcService.toggleZoneActive(zoneId)
        }
        root.selectedZone = zoneId
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(348))
    contentHeight: popup.fittedContentHeight(mainCol.implicitHeight)

    Column {
      id: mainCol
      width: parent.width
      spacing: Style.space(10)

      // ─── Top Header ───
      Row {
        width: parent.width
        spacing: Style.space(6)

        Text {
          textFormat: Text.PlainText
          text: root.viewMode === "settings"
            ? strings.t("setting.title")
            : strings.t("title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
          width: parent.width - settingsBtn.width - masterPill.width - parent.spacing * 2
          anchors.verticalCenter: parent.verticalCenter
          elide: Text.ElideRight
        }

        // Settings gear / Back button
        Rectangle {
          id: settingsBtn
          height: Style.space(24)
          width: root.viewMode === "zones" ? Style.space(26) : (settingsBtnText.implicitWidth + Style.space(14))
          radius: Style.space(6)
          color: settingsMouse.containsMouse
            ? Util.alpha(Commons.Color.popups.text, 0.14)
            : Util.alpha(Commons.Color.popups.text, 0.07)
          border.width: 1
          border.color: root.viewMode !== "zones"
            ? Util.alpha(Commons.Color.accent, 0.45)
            : Util.alpha(Commons.Color.popups.text, 0.12)

          Text {
            id: settingsBtnText
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: root.viewMode === "zones" ? "󰒓" : ("← " + strings.t("tab.back"))
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: root.viewMode !== "zones"
          }

          MouseArea {
            id: settingsMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              if (root.viewMode === "zones") root.viewMode = "settings"
              else root.viewMode = "zones"
            }
          }
        }

        // Master On/Off pill
        Rectangle {
          id: masterPill
          height: Style.space(24)
          width: masterPillLabel.implicitWidth + Style.space(16)
          radius: Style.space(6)
          color: root.hotCornersActive
            ? Util.alpha(Commons.Color.accent, 0.22)
            : Util.alpha(Commons.Color.popups.text, 0.08)
          border.width: 1
          border.color: root.hotCornersActive
            ? Commons.Color.accent
            : Util.alpha(Commons.Color.popups.text, 0.2)

          Text {
            id: masterPillLabel
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: root.hotCornersActive ? strings.t("state.on") : strings.t("state.off")
            color: root.hotCornersActive ? Commons.Color.accent : Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: if (root.hcService) root.hcService.toggleMaster()
          }
        }
      }

      // ═══════════════════════════════════════════════════
      // VIEW 1: ZONES (Mini-Screen Map + Trigger Rows)
      // ═══════════════════════════════════════════════════
      Column {
        visible: root.viewMode === "zones"
        width: parent.width
        spacing: Style.space(10)

        // Visual Mini-Screen Map
        Rectangle {
          id: screenMap
          width: parent.width
          height: Style.space(116)
          radius: Style.space(10)
          color: Util.alpha(Commons.Color.popups.text, 0.04)
          border.width: 1
          border.color: Util.alpha(Commons.Color.popups.text, 0.14)

          // Top-Left corner
          ScreenHotspot {
            zoneId: "top-left"
            label: strings.t("zone.tl.short")
            width: Style.space(52)
            height: Style.space(26)
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: Style.space(6)
          }

          // Top-Right corner
          ScreenHotspot {
            zoneId: "top-right"
            label: strings.t("zone.tr.short")
            width: Style.space(52)
            height: Style.space(26)
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: Style.space(6)
          }

          // Left Edge strip
          ScreenHotspot {
            zoneId: "left-edge"
            label: strings.t("zone.le.short")
            width: Style.space(30)
            height: Style.space(40)
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: Style.space(6)
          }

          // Right Edge strip
          ScreenHotspot {
            zoneId: "right-edge"
            label: strings.t("zone.re.short")
            width: Style.space(30)
            height: Style.space(40)
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: Style.space(6)
          }

          // Bottom-Left corner
          ScreenHotspot {
            zoneId: "bottom-left"
            label: strings.t("zone.bl.short")
            width: Style.space(52)
            height: Style.space(26)
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: Style.space(6)
          }

          // Bottom-Right corner
          ScreenHotspot {
            zoneId: "bottom-right"
            label: strings.t("zone.br.short")
            width: Style.space(52)
            height: Style.space(26)
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.margins: Style.space(6)
          }

          // Center status label inside mini-screen
          Column {
            anchors.centerIn: parent
            width: parent.width - Style.space(96)
            spacing: 2

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              textFormat: Text.PlainText
              text: strings.t(Model.zoneMeta(root.selectedZone).nameKey)
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
            }

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              width: parent.width
              horizontalAlignment: Text.AlignHCenter
              textFormat: Text.PlainText
              text: root.currentZoneCfg.requireShift
                ? ("⇧ " + strings.t("zone.shiftLock"))
                : strings.t("zone.pickPrompt")
              color: root.currentZoneCfg.requireShift
                ? Commons.Color.accent
                : Util.alpha(Commons.Color.popups.text, 0.55)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              elide: Text.ElideRight
            }
          }
        }

        // Per-Zone Controls: Enable toggle + Shift Lock toggle
        Row {
          width: parent.width
          spacing: Style.space(6)

          // Zone Active toggle
          Rectangle {
            readonly property bool on: !!root.currentZoneCfg.active
            width: (parent.width - parent.spacing) / 2
            height: Style.space(28)
            radius: Style.space(6)
            color: on
              ? Util.alpha(Commons.Color.accent, 0.20)
              : (zActMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.11) : Util.alpha(Commons.Color.popups.text, 0.05))
            border.width: 1
            border.color: on ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.14)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: (parent.on ? "● " : "○ ") + strings.t(Model.zoneMeta(root.selectedZone).nameKey) + ": " + (parent.on ? strings.t("state.on") : strings.t("state.off"))
              color: parent.on ? Commons.Color.accent : Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: parent.on
              elide: Text.ElideRight
              width: parent.width - Style.space(10)
              horizontalAlignment: Text.AlignHCenter
            }

            MouseArea {
              id: zActMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: if (root.hcService) root.hcService.toggleZoneActive(root.selectedZone)
            }
          }

          // Shift Lock toggle
          Rectangle {
            readonly property bool on: !!root.currentZoneCfg.requireShift
            width: (parent.width - parent.spacing) / 2
            height: Style.space(28)
            radius: Style.space(6)
            color: on
              ? Util.alpha(Commons.Color.accent, 0.20)
              : (zShiftMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.11) : Util.alpha(Commons.Color.popups.text, 0.05))
            border.width: 1
            border.color: on ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.14)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: "⇧ " + strings.t("zone.shiftLock") + ": " + (parent.on ? strings.t("state.on") : strings.t("state.off"))
              color: parent.on ? Commons.Color.accent : Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: parent.on
            }

            MouseArea {
              id: zShiftMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: if (root.hcService) root.hcService.toggleZoneRequireShift(root.selectedZone)
            }
          }
        }

        // Helper hint when Shift Lock is active
        Text {
          visible: !!root.currentZoneCfg.requireShift
          width: parent.width
          textFormat: Text.PlainText
          text: strings.t("zone.shiftHint")
          color: Util.alpha(Commons.Color.accent, 0.85)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }

        // Mode Tabs: Normal vs Ctrl+
        Rectangle {
          width: parent.width
          height: Style.space(28)
          radius: Style.space(7)
          color: Util.alpha(Commons.Color.popups.text, 0.06)

          Row {
            anchors.fill: parent
            anchors.margins: 2
            spacing: 2

            Repeater {
              model: [
                { id: "normal", label: strings.t("tab.normal"), count: Model.boundCount(root.currentZoneCfg, Model.NORMAL_TRIGGERS) },
                { id: "ctrl",   label: strings.t("tab.ctrl"),   count: Model.boundCount(root.currentZoneCfg, Model.CTRL_TRIGGERS) }
              ]

              Rectangle {
                required property var modelData
                readonly property bool sel: root.activeModeTab === modelData.id
                width: (parent.width - 2) / 2
                height: parent.height
                radius: Style.space(5)
                color: sel ? Util.alpha(Commons.Color.accent, 0.24) : "transparent"
                border.width: sel ? 1 : 0
                border.color: sel ? Util.alpha(Commons.Color.accent, 0.6) : "transparent"

                Text {
                  anchors.centerIn: parent
                  textFormat: Text.PlainText
                  text: modelData.label + " (" + Commons.I18n.formatNumber(modelData.count) + ")"
                  color: sel ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.72)
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: sel
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.activeModeTab = modelData.id
                }
              }
            }
          }
        }

        // Action Trigger Rows for the active tab (with < > arrows AND click-to-pick list)
        Column {
          width: parent.width
          spacing: Style.space(5)
          opacity: root.currentZoneCfg.active ? 1.0 : 0.45

          Repeater {
            model: root.activeModeTab === "normal" ? Model.NORMAL_TRIGGERS : Model.CTRL_TRIGGERS

            Rectangle {
              required property var modelData
              readonly property string currentAction: root.currentZoneCfg ? (root.currentZoneCfg[modelData.key] || "none") : "none"
              readonly property bool hasAction: currentAction !== "none"

              width: mainCol.width
              height: Style.space(30)
              radius: Style.space(6)
              color: Util.alpha(Commons.Color.popups.text, 0.05)
              border.width: 1
              border.color: hasAction
                ? Util.alpha(Commons.Color.accent, 0.28)
                : Util.alpha(Commons.Color.popups.text, 0.08)

              Row {
                anchors.fill: parent
                anchors.leftMargin: Style.space(8)
                anchors.rightMargin: Style.space(4)
                spacing: Style.space(4)

                // Trigger name
                Text {
                  textFormat: Text.PlainText
                  text: strings.t(modelData.labelKey)
                  color: Util.alpha(Commons.Color.popups.text, 0.74)
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  width: Style.space(96)
                  anchors.verticalCenter: parent.verticalCenter
                  elide: Text.ElideRight
                }

                // Prev arrow (<)
                Rectangle {
                  width: Style.space(22)
                  height: Style.space(22)
                  radius: Style.space(4)
                  anchors.verticalCenter: parent.verticalCenter
                  color: prevMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.14) : "transparent"

                  Text {
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: "‹"
                    color: Util.alpha(Commons.Color.popups.text, 0.75)
                    font.family: Style.font.family
                    font.pixelSize: Style.font.body
                  }

                  MouseArea {
                    id: prevMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.hcService) root.hcService.cycleZoneAction(root.selectedZone, modelData.key, -1)
                  }
                }

                // Clickable action name (opens inline picker list!)
                Rectangle {
                  width: parent.width - Style.space(96) - Style.space(44) - parent.spacing * 3
                  height: Style.space(22)
                  radius: Style.space(4)
                  anchors.verticalCenter: parent.verticalCenter
                  color: pickMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.12) : "transparent"

                  Text {
                    anchors.centerIn: parent
                    width: parent.width - Style.space(6)
                    horizontalAlignment: Text.AlignHCenter
                    textFormat: Text.PlainText
                    text: root.actionLabel(currentAction)
                    color: hasAction ? Commons.Color.popups.text : Util.alpha(Commons.Color.popups.text, 0.45)
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                    font.bold: hasAction
                    elide: Text.ElideRight
                  }

                  MouseArea {
                    id: pickMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.openPicker(modelData.key, strings.t(modelData.labelKey), modelData.isScroll)
                  }
                }

                // Next arrow (>)
                Rectangle {
                  width: Style.space(22)
                  height: Style.space(22)
                  radius: Style.space(4)
                  anchors.verticalCenter: parent.verticalCenter
                  color: nextMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.14) : "transparent"

                  Text {
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: "›"
                    color: Util.alpha(Commons.Color.popups.text, 0.75)
                    font.family: Style.font.family
                    font.pixelSize: Style.font.body
                  }

                  MouseArea {
                    id: nextMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.hcService) root.hcService.cycleZoneAction(root.selectedZone, modelData.key, 1)
                  }
                }
              }
            }
          }
        }
      }

      // ═══════════════════════════════════════════════════
      // VIEW 2: INLINE ACTION PICKER LIST
      // ═══════════════════════════════════════════════════
      Column {
        visible: root.viewMode === "picker"
        width: parent.width
        spacing: Style.space(8)

        Text {
          width: parent.width
          textFormat: Text.PlainText
          text: strings.t("picker.choose").arg(strings.t(Model.zoneMeta(root.selectedZone).nameKey) + " · " + root.pickerTriggerLabel)
          color: Util.alpha(Commons.Color.popups.text, 0.75)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          elide: Text.ElideRight
        }

        Flickable {
          id: pickerFlick
          width: parent.width
          height: Style.space(250)
          contentHeight: pickerListCol.implicitHeight
          clip: true
          boundsBehavior: Flickable.StopAtBounds

          Column {
            id: pickerListCol
            width: pickerFlick.width
            spacing: Style.space(4)

            Repeater {
              model: root.pickerIsScroll ? Model.SCROLL_ACTIONS : Model.TRIGGER_ACTIONS

              Rectangle {
                required property string modelData
                readonly property bool selected: root.currentZoneCfg && root.currentZoneCfg[root.pickerTriggerKey] === modelData

                width: pickerListCol.width
                height: Style.space(28)
                radius: Style.space(6)
                color: selected
                  ? Util.alpha(Commons.Color.accent, 0.22)
                  : (optMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.12) : Util.alpha(Commons.Color.popups.text, 0.04))
                border.width: 1
                border.color: selected ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.08)

                Row {
                  anchors.fill: parent
                  anchors.leftMargin: Style.space(10)
                  anchors.rightMargin: Style.space(10)
                  spacing: Style.space(6)

                  Text {
                    textFormat: Text.PlainText
                    text: root.actionLabel(modelData)
                    color: selected ? Commons.Color.accent : Commons.Color.popups.text
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                    font.bold: selected
                    width: parent.width - Style.space(18)
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                  }

                  Text {
                    visible: selected
                    textFormat: Text.PlainText
                    text: "✓"
                    color: Commons.Color.accent
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                  }
                }

                MouseArea {
                  id: optMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: {
                    if (root.hcService) root.hcService.setZoneAction(root.selectedZone, root.pickerTriggerKey, modelData)
                    root.viewMode = "zones"
                  }
                }
              }
            }
          }
        }
      }

      // ═══════════════════════════════════════════════════
      // VIEW 3: GLOBAL SETTINGS
      // ═══════════════════════════════════════════════════
      Column {
        visible: root.viewMode === "settings"
        width: parent.width
        spacing: Style.space(9)

        // Corner Size selector
        Column {
          width: parent.width
          spacing: Style.space(4)

          Text {
            textFormat: Text.PlainText
            text: strings.t("setting.size")
            color: Util.alpha(Commons.Color.popups.text, 0.72)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Row {
            width: parent.width
            spacing: Style.space(4)

            Repeater {
              model: Model.CORNER_SIZES

              Rectangle {
                required property int modelData
                readonly property bool sel: root.cfg.cornerSize === modelData
                width: (mainCol.width - Style.space(12)) / Model.CORNER_SIZES.length
                height: Style.space(26)
                radius: Style.space(5)
                color: sel ? Util.alpha(Commons.Color.accent, 0.22) : Util.alpha(Commons.Color.popups.text, 0.06)
                border.width: 1
                border.color: sel ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.10)

                Text {
                  anchors.centerIn: parent
                  textFormat: Text.PlainText
                  text: Commons.I18n.formatNumber(modelData) + "px"
                  color: sel ? Commons.Color.accent : Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: sel
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: if (root.hcService) root.hcService.setCornerSize(modelData)
                }
              }
            }
          }
        }

        // Visual Hints selector
        Column {
          width: parent.width
          spacing: Style.space(4)

          Text {
            textFormat: Text.PlainText
            text: strings.t("setting.hints")
            color: Util.alpha(Commons.Color.popups.text, 0.72)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Row {
            width: parent.width
            spacing: Style.space(4)

            Repeater {
              model: Model.HINT_MODES

              Rectangle {
                required property string modelData
                readonly property bool sel: root.cfg.hintMode === modelData
                width: (mainCol.width - Style.space(8)) / Model.HINT_MODES.length
                height: Style.space(26)
                radius: Style.space(5)
                color: sel ? Util.alpha(Commons.Color.accent, 0.22) : Util.alpha(Commons.Color.popups.text, 0.06)
                border.width: 1
                border.color: sel ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.10)

                Text {
                  anchors.centerIn: parent
                  textFormat: Text.PlainText
                  text: root.hintLabel(modelData)
                  color: sel ? Commons.Color.accent : Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: sel
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: if (root.hcService) root.hcService.setHintMode(modelData)
                }
              }
            }
          }
        }

        // Hover Delay selector
        Column {
          width: parent.width
          spacing: Style.space(4)

          Text {
            textFormat: Text.PlainText
            text: strings.t("setting.hoverDelay")
            color: Util.alpha(Commons.Color.popups.text, 0.72)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Row {
            width: parent.width
            spacing: Style.space(4)

            Repeater {
              model: Model.HOVER_DELAYS

              Rectangle {
                required property int modelData
                readonly property bool sel: root.cfg.hoverDelayMs === modelData
                width: (mainCol.width - Style.space(8)) / Model.HOVER_DELAYS.length
                height: Style.space(26)
                radius: Style.space(5)
                color: sel ? Util.alpha(Commons.Color.accent, 0.22) : Util.alpha(Commons.Color.popups.text, 0.06)
                border.width: 1
                border.color: sel ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.10)

                Text {
                  anchors.centerIn: parent
                  textFormat: Text.PlainText
                  text: Commons.I18n.formatNumber(modelData) + "ms"
                  color: sel ? Commons.Color.accent : Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: sel
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: if (root.hcService) root.hcService.setHoverDelay(modelData)
                }
              }
            }
          }
        }

        // Scroll Cooldown selector
        Column {
          width: parent.width
          spacing: Style.space(4)

          Text {
            textFormat: Text.PlainText
            text: strings.t("setting.scrollSpeed")
            color: Util.alpha(Commons.Color.popups.text, 0.72)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Row {
            width: parent.width
            spacing: Style.space(4)

            Repeater {
              model: Model.SCROLL_COOLDOWNS

              Rectangle {
                required property int modelData
                readonly property bool sel: root.cfg.scrollCooldownMs === modelData
                width: (mainCol.width - Style.space(8)) / Model.SCROLL_COOLDOWNS.length
                height: Style.space(26)
                radius: Style.space(5)
                color: sel ? Util.alpha(Commons.Color.accent, 0.22) : Util.alpha(Commons.Color.popups.text, 0.06)
                border.width: 1
                border.color: sel ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.10)

                Text {
                  anchors.centerIn: parent
                  textFormat: Text.PlainText
                  text: Commons.I18n.formatNumber(modelData) + "ms"
                  color: sel ? Commons.Color.accent : Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: sel
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: if (root.hcService) root.hcService.setScrollCooldown(modelData)
                }
              }
            }
          }
        }

        // Boolean toggles: Invert Scroll, Hide in Fullscreen, Offset Below Top Bar
        Column {
          width: parent.width
          spacing: Style.space(5)

          Repeater {
            model: [
              { key: "invert",     label: strings.t("setting.invertScroll"), active: !!root.cfg.invertScroll },
              { key: "fullscreen", label: strings.t("setting.fullscreen"),   active: !!root.cfg.respectFullscreen },
              { key: "avoidBar",   label: strings.t("setting.avoidBar"),     active: !!root.cfg.avoidBar }
            ]

            Rectangle {
              required property var modelData
              width: mainCol.width
              height: Style.space(28)
              radius: Style.space(6)
              color: modelData.active
                ? Util.alpha(Commons.Color.accent, 0.16)
                : (btMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.10) : Util.alpha(Commons.Color.popups.text, 0.05))
              border.width: 1
              border.color: modelData.active ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.10)

              Row {
                anchors.fill: parent
                anchors.leftMargin: Style.space(10)
                anchors.rightMargin: Style.space(10)

                Text {
                  textFormat: Text.PlainText
                  text: modelData.label
                  color: Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  width: parent.width - Style.space(34)
                  anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                  textFormat: Text.PlainText
                  text: modelData.active ? strings.t("state.on") : strings.t("state.off")
                  color: modelData.active ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.5)
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: modelData.active
                  width: Style.space(34)
                  horizontalAlignment: Text.AlignRight
                  anchors.verticalCenter: parent.verticalCenter
                }
              }

              MouseArea {
                id: btMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                  if (!root.hcService) return
                  if (modelData.key === "invert") root.hcService.toggleInvertScroll()
                  else if (modelData.key === "fullscreen") root.hcService.toggleRespectFullscreen()
                  else if (modelData.key === "avoidBar") root.hcService.toggleAvoidBar()
                }
              }
            }
          }
        }

        // Reset button
        Rectangle {
          width: parent.width
          height: Style.space(28)
          radius: Style.space(6)
          color: resetMouse.containsMouse
            ? Util.alpha(Commons.Color.popups.text, 0.14)
            : Util.alpha(Commons.Color.popups.text, 0.06)
          border.width: 1
          border.color: Util.alpha(Commons.Color.popups.text, 0.12)

          Text {
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: strings.t("button.reset")
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          MouseArea {
            id: resetMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (root.hcService) root.hcService.resetDefaults()
          }
        }
      }
    }
  }
}
