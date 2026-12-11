import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// Invisible overlay hitbox anchored to one screen corner or edge.
// Reacts to scroll wheel, left/right/middle click, and optional hover dwell,
// with subtle theme-matched visual hints and zero idle timers.
PanelWindow {
  id: zoneWindow

  property var service: null
  property string zoneId: "bottom-left"
  property bool isEdge: false

  readonly property var cfg: service ? service.config : null
  readonly property var zoneCfg: cfg && cfg.zones && cfg.zones[zoneId] ? cfg.zones[zoneId] : null
  readonly property bool masterActive: !!cfg && !!cfg.active
  readonly property bool zoneActive: !!zoneCfg && !!zoneCfg.active

  readonly property var monitor: Hyprland.monitorFor(screen)
  readonly property var reserved: monitor && monitor.lastIpcObject && monitor.lastIpcObject.reserved
    ? monitor.lastIpcObject.reserved : [0, 0, 0, 0]

  readonly property bool hiddenByFullscreen: {
    if (!cfg || !cfg.respectFullscreen) return false
    var ws = monitor ? monitor.activeWorkspace : null
    if (!ws) return false
    var toplevels = Hyprland.toplevels.values
    for (var i = 0; i < toplevels.length; i++) {
      var t = toplevels[i]
      if (!t.workspace || t.workspace.id !== ws.id) continue
      var ipc = t.lastIpcObject
      if (ipc && Number(ipc.fullscreen || 0) >= 2) return true
    }
    return false
  }

  readonly property int cornerSize: cfg ? cfg.cornerSize : 32
  readonly property int edgeLength: cfg ? cfg.edgeLength : 220
  readonly property int edgeThickness: cfg ? cfg.edgeThickness : 12
  readonly property string hintMode: cfg ? cfg.hintMode : "hover"
  readonly property int hoverDelayMs: cfg ? cfg.hoverDelayMs : 450
  readonly property int scrollCooldownMs: cfg ? cfg.scrollCooldownMs : 140
  readonly property bool invertScroll: !!cfg && !!cfg.invertScroll

  readonly property bool isTop: zoneId === "top-left" || zoneId === "top-right"
  readonly property bool isBottom: zoneId === "bottom-left" || zoneId === "bottom-right"
  readonly property bool isLeft: zoneId === "bottom-left" || zoneId === "top-left" || zoneId === "left-edge"
  readonly property bool isRight: zoneId === "bottom-right" || zoneId === "top-right" || zoneId === "right-edge"

  visible: masterActive && zoneActive && !hiddenByFullscreen
  color: "transparent"

  WlrLayershell.namespace: "hardik88t-hotcorners-" + zoneId
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  implicitWidth: isEdge ? edgeThickness : cornerSize
  implicitHeight: isEdge ? edgeLength : cornerSize

  anchors {
    top: isTop
    bottom: isBottom
    left: isLeft
    right: isRight
  }

  margins {
    top: isTop ? reserved[1] : 0
    bottom: isBottom ? reserved[3] : 0
    left: isLeft ? reserved[0] : 0
    right: isRight ? reserved[2] : 0
  }

  property real wheelAccumulator: 0
  property double lastScrollMs: 0
  property bool hoverTriggered: false
  property bool flashActive: false

  function triggerFlash() {
    flashActive = true
    flashTimer.restart()
  }

  Timer {
    id: flashTimer
    interval: 160
    repeat: false
    onTriggered: zoneWindow.flashActive = false
  }

  Timer {
    id: hoverTimer
    interval: zoneWindow.hoverDelayMs
    repeat: false
    onTriggered: {
      if (!mouseArea.containsMouse || !zoneWindow.service || !zoneWindow.zoneCfg) return
      var action = zoneWindow.zoneCfg.hover
      if (action && action !== "none") {
        zoneWindow.hoverTriggered = true
        zoneWindow.triggerFlash()
        zoneWindow.service.runTrigger(action)
      }
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    onContainsMouseChanged: {
      if (containsMouse) {
        zoneWindow.hoverTriggered = false
        zoneWindow.wheelAccumulator = 0
        if (zoneWindow.zoneCfg && zoneWindow.zoneCfg.hover && zoneWindow.zoneCfg.hover !== "none") {
          hoverTimer.restart()
        }
      } else {
        hoverTimer.stop()
        zoneWindow.hoverTriggered = false
      }
    }

    onClicked: function(mouse) {
      if (!zoneWindow.service || !zoneWindow.zoneCfg) return
      hoverTimer.stop()
      var action = "none"
      if (mouse.button === Qt.LeftButton) action = zoneWindow.zoneCfg.click
      else if (mouse.button === Qt.RightButton) action = zoneWindow.zoneCfg.rightClick
      else if (mouse.button === Qt.MiddleButton) action = zoneWindow.zoneCfg.middleClick

      if (action && action !== "none") {
        zoneWindow.triggerFlash()
        zoneWindow.service.runTrigger(action)
      }
    }

    onWheel: function(wheel) {
      if (!zoneWindow.service || !zoneWindow.zoneCfg) return
      var action = zoneWindow.zoneCfg.scroll
      if (!action || action === "none") return

      var rawDelta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x
      if (rawDelta === 0) return

      var stepped = Util.wheelSteps(zoneWindow.wheelAccumulator, rawDelta)
      zoneWindow.wheelAccumulator = stepped.remainder
      if (stepped.steps === 0) return

      var now = Date.now()
      if (now - zoneWindow.lastScrollMs < zoneWindow.scrollCooldownMs) return
      zoneWindow.lastScrollMs = now

      // Standard convention: wheel down (delta < 0) = forward (+1), wheel up (delta > 0) = backward (-1)
      var dir = stepped.steps > 0 ? -1 : 1
      if (zoneWindow.invertScroll) dir = -dir

      hoverTimer.stop()
      zoneWindow.triggerFlash()
      zoneWindow.service.runScroll(action, dir)
    }
  }

  // Subtle corner/edge visual indicator (shown on hover, always, or flash on trigger)
  Item {
    anchors.fill: parent
    readonly property real targetOpacity: {
      if (zoneWindow.flashActive) return 0.92
      if (zoneWindow.hintMode === "off") return 0.0
      if (mouseArea.containsMouse) return 0.65
      if (zoneWindow.hintMode === "always") return 0.22
      return 0.0
    }
    opacity: targetOpacity
    Behavior on opacity {
      NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic }
    }

    // Edge pill indicator for left-edge / right-edge
    Rectangle {
      visible: zoneWindow.isEdge
      width: 4
      height: Math.min(parent.height * 0.45, 72)
      radius: 2
      color: Commons.Color.accent
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: zoneWindow.isLeft ? parent.left : undefined
      anchors.right: zoneWindow.isRight ? parent.right : undefined
      anchors.leftMargin: zoneWindow.isLeft ? 2 : 0
      anchors.rightMargin: zoneWindow.isRight ? 2 : 0
    }

    // L-shaped corner accent for the 4 corners
    Rectangle {
      visible: !zoneWindow.isEdge
      width: Math.min(parent.width * 0.6, 18)
      height: 3
      radius: 1.5
      color: Commons.Color.accent
      anchors.top: zoneWindow.isTop ? parent.top : undefined
      anchors.bottom: zoneWindow.isBottom ? parent.bottom : undefined
      anchors.left: zoneWindow.isLeft ? parent.left : undefined
      anchors.right: zoneWindow.isRight ? parent.right : undefined
      anchors.margins: 2
    }

    Rectangle {
      visible: !zoneWindow.isEdge
      width: 3
      height: Math.min(parent.height * 0.6, 18)
      radius: 1.5
      color: Commons.Color.accent
      anchors.top: zoneWindow.isTop ? parent.top : undefined
      anchors.bottom: zoneWindow.isBottom ? parent.bottom : undefined
      anchors.left: zoneWindow.isLeft ? parent.left : undefined
      anchors.right: zoneWindow.isRight ? parent.right : undefined
      anchors.margins: 2
    }
  }
}
