import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "HotCornersModel.js" as Model

// Bar widget & mouse-friendly configuration popup for hardik88t.hotcorners.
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

  function close() { popupOpen = false }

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
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(330))
    contentHeight: popup.fittedContentHeight(contentCol.implicitHeight)

    Column {
      id: contentCol
      width: parent.width
      spacing: Style.space(10)

      // Header: title + master on/off pill
      Row {
        width: parent.width
        spacing: Style.space(8)

        Text {
          textFormat: Text.PlainText
          text: strings.t("title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
          width: parent.width - masterBtn.width - parent.spacing
          anchors.verticalCenter: parent.verticalCenter
          elide: Text.ElideRight
        }

        Rectangle {
          id: masterBtn
          height: Style.space(24)
          width: masterLabel.implicitWidth + Style.space(18)
          radius: Style.space(6)
          color: root.hotCornersActive
            ? Util.alpha(Commons.Color.accent, 0.22)
            : Util.alpha(Commons.Color.popups.text, 0.08)
          border.width: 1
          border.color: root.hotCornersActive
            ? Commons.Color.accent
            : Util.alpha(Commons.Color.popups.text, 0.2)

          Text {
            id: masterLabel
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

      // Global settings row 1: Size, Hints, Hover delay
      Row {
        width: parent.width
        spacing: Style.space(6)

        Repeater {
          model: [
            { key: "size", label: strings.t("setting.size"), val: Commons.I18n.formatNumber(root.cfg.cornerSize) + "px" },
            { key: "hints", label: strings.t("setting.hints"), val: root.hintLabel(root.cfg.hintMode) },
            { key: "hover", label: strings.t("setting.hoverDelay"), val: Commons.I18n.formatNumber(root.cfg.hoverDelayMs) + "ms" }
          ]

          Rectangle {
            required property var modelData
            width: (contentCol.width - Style.space(12)) / 3
            height: Style.space(40)
            radius: Style.space(6)
            color: chipMouse.containsMouse
              ? Util.alpha(Commons.Color.popups.text, 0.12)
              : Util.alpha(Commons.Color.popups.text, 0.06)
            border.width: 1
            border.color: Util.alpha(Commons.Color.popups.text, 0.12)

            Column {
              anchors.centerIn: parent
              spacing: 1

              Text {
                anchors.horizontalCenter: parent.horizontalCenter
                textFormat: Text.PlainText
                text: modelData.label
                color: Util.alpha(Commons.Color.popups.text, 0.65)
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
              }

              Text {
                anchors.horizontalCenter: parent.horizontalCenter
                textFormat: Text.PlainText
                text: modelData.val
                color: Commons.Color.popups.text
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: true
              }
            }

            MouseArea {
              id: chipMouse
              anchors.fill: parent
              hoverEnabled: true
              acceptedButtons: Qt.LeftButton | Qt.RightButton
              cursorShape: Qt.PointingHandCursor
              onClicked: function(mouse) {
                if (!root.hcService) return
                var delta = mouse.button === Qt.RightButton ? -1 : 1
                if (modelData.key === "size") root.hcService.cycleCornerSize(delta)
                else if (modelData.key === "hints") root.hcService.cycleHintMode(delta)
                else if (modelData.key === "hover") root.hcService.cycleHoverDelay(delta)
              }
            }
          }
        }
      }

      // Global toggles row 2: Invert Scroll + Hide in Fullscreen
      Row {
        width: parent.width
        spacing: Style.space(6)

        Repeater {
          model: [
            { key: "invert", label: strings.t("setting.invertScroll"), active: !!root.cfg.invertScroll },
            { key: "fullscreen", label: strings.t("setting.fullscreen"), active: !!root.cfg.respectFullscreen }
          ]

          Rectangle {
            required property var modelData
            width: (contentCol.width - Style.space(6)) / 2
            height: Style.space(26)
            radius: Style.space(6)
            color: modelData.active
              ? Util.alpha(Commons.Color.accent, 0.18)
              : (toggleMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.10) : Util.alpha(Commons.Color.popups.text, 0.05))
            border.width: 1
            border.color: modelData.active ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.12)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: modelData.label
              color: modelData.active ? Commons.Color.accent : Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            MouseArea {
              id: toggleMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                if (!root.hcService) return
                if (modelData.key === "invert") root.hcService.toggleInvertScroll()
                else if (modelData.key === "fullscreen") root.hcService.toggleRespectFullscreen()
              }
            }
          }
        }
      }

      // Divider
      Rectangle {
        width: parent.width
        height: 1
        color: Util.alpha(Commons.Color.popups.text, 0.12)
      }

      // Zone selector tabs (BL, BR, TL, TR, Left, Right)
      Row {
        width: parent.width
        spacing: Style.space(4)

        Repeater {
          model: Model.ZONES

          Rectangle {
            required property var modelData
            readonly property bool selected: root.selectedZone === modelData.id
            readonly property bool zoneOn: !!(root.cfg.zones && root.cfg.zones[modelData.id] && root.cfg.zones[modelData.id].active)

            width: (contentCol.width - Style.space(20)) / Model.ZONES.length
            height: Style.space(28)
            radius: Style.space(6)
            color: selected
              ? Util.alpha(Commons.Color.accent, 0.22)
              : (tabMouse.containsMouse ? Util.alpha(Commons.Color.popups.text, 0.10) : Util.alpha(Commons.Color.popups.text, 0.05))
            border.width: 1
            border.color: selected ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.10)

            Row {
              anchors.centerIn: parent
              spacing: 4

              Rectangle {
                width: 5
                height: 5
                radius: 2.5
                anchors.verticalCenter: parent.verticalCenter
                color: zoneOn ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.25)
              }

              Text {
                textFormat: Text.PlainText
                text: strings.t(modelData.shortKey)
                color: selected ? Commons.Color.accent : Commons.Color.popups.text
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: selected
              }
            }

            MouseArea {
              id: tabMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.selectedZone = modelData.id
            }
          }
        }
      }

      // Selected zone header + active toggle
      Row {
        width: parent.width
        spacing: Style.space(8)
        readonly property var zCfg: root.cfg.zones && root.cfg.zones[root.selectedZone] ? root.cfg.zones[root.selectedZone] : null
        readonly property bool zActive: !!zCfg && !!zCfg.active

        Text {
          textFormat: Text.PlainText
          text: strings.t(Model.zoneMeta(root.selectedZone).nameKey)
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
          font.bold: true
          width: parent.width - zoneToggle.width - parent.spacing
          anchors.verticalCenter: parent.verticalCenter
        }

        Rectangle {
          id: zoneToggle
          height: Style.space(22)
          width: zoneToggleText.implicitWidth + Style.space(14)
          radius: Style.space(5)
          color: parent.zActive
            ? Util.alpha(Commons.Color.accent, 0.22)
            : Util.alpha(Commons.Color.popups.text, 0.08)
          border.width: 1
          border.color: parent.zActive ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.16)

          Text {
            id: zoneToggleText
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: parent.parent.zActive ? strings.t("state.on") : strings.t("state.off")
            color: parent.parent.zActive ? Commons.Color.accent : Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: if (root.hcService) root.hcService.toggleZoneActive(root.selectedZone)
          }
        }
      }

      // Per-zone action rows (Scroll, Left Click, Right Click, Middle Click, Hover)
      Column {
        width: parent.width
        spacing: Style.space(5)
        readonly property var zCfg: root.cfg.zones && root.cfg.zones[root.selectedZone] ? root.cfg.zones[root.selectedZone] : null
        opacity: zCfg && zCfg.active ? 1.0 : 0.45

        Repeater {
          model: [
            { key: "scroll",      labelKey: "trigger.scroll" },
            { key: "click",       labelKey: "trigger.click" },
            { key: "rightClick",  labelKey: "trigger.rightClick" },
            { key: "middleClick", labelKey: "trigger.middleClick" },
            { key: "hover",       labelKey: "trigger.hover" }
          ]

          Rectangle {
            required property var modelData
            readonly property string currentAction: parent.zCfg ? (parent.zCfg[modelData.key] || "none") : "none"

            width: contentCol.width
            height: Style.space(28)
            radius: Style.space(6)
            color: rowMouse.containsMouse
              ? Util.alpha(Commons.Color.popups.text, 0.12)
              : Util.alpha(Commons.Color.popups.text, 0.05)
            border.width: 1
            border.color: currentAction !== "none"
              ? Util.alpha(Commons.Color.accent, 0.25)
              : Util.alpha(Commons.Color.popups.text, 0.08)

            Row {
              anchors.fill: parent
              anchors.leftMargin: Style.space(8)
              anchors.rightMargin: Style.space(8)
              spacing: Style.space(8)

              Text {
                textFormat: Text.PlainText
                text: strings.t(modelData.labelKey)
                color: Util.alpha(Commons.Color.popups.text, 0.72)
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
                width: Style.space(86)
                anchors.verticalCenter: parent.verticalCenter
              }

              Text {
                textFormat: Text.PlainText
                text: root.actionLabel(currentAction)
                color: currentAction !== "none" ? Commons.Color.popups.text : Util.alpha(Commons.Color.popups.text, 0.45)
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: currentAction !== "none"
                horizontalAlignment: Text.AlignRight
                width: parent.width - Style.space(86) - parent.spacing
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
              }
            }

            MouseArea {
              id: rowMouse
              anchors.fill: parent
              hoverEnabled: true
              acceptedButtons: Qt.LeftButton | Qt.RightButton
              cursorShape: Qt.PointingHandCursor
              onClicked: function(mouse) {
                if (!root.hcService) return
                var delta = mouse.button === Qt.RightButton ? -1 : 1
                root.hcService.cycleZoneAction(root.selectedZone, modelData.key, delta)
              }
            }
          }
        }
      }

      // Footer: usage hint + reset button
      Row {
        width: parent.width
        spacing: Style.space(8)

        Text {
          textFormat: Text.PlainText
          text: strings.t("hint.cycle")
          color: Util.alpha(Commons.Color.popups.text, 0.55)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          width: parent.width - resetBtn.width - parent.spacing
          anchors.verticalCenter: parent.verticalCenter
          elide: Text.ElideRight
        }

        Rectangle {
          id: resetBtn
          height: Style.space(22)
          width: resetText.implicitWidth + Style.space(12)
          radius: Style.space(5)
          color: resetMouse.containsMouse
            ? Util.alpha(Commons.Color.popups.text, 0.14)
            : Util.alpha(Commons.Color.popups.text, 0.06)

          Text {
            id: resetText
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
