import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import "HotCornersModel.js" as Model

// Background service for hardik88t.hotcorners.
// Manages persistent config (~/.config/omarchy/hotcorners.json), spawns corner
// and edge hitboxes on every connected screen, exposes IPC controls, and runs
// whitelisted Hyprland/Omarchy actions.
Item {
  id: root

  property var shell: null
  property var manifest: null

  readonly property string configPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/omarchy/hotcorners.json"
  property var config: Model.defaultConfig()
  property int configRevision: 0

  readonly property bool hotCornersActive: !!config && !!config.active
  readonly property int enabledZonesCount: Model.activeZoneCount(config)

  FileView {
    id: configFile
    path: root.configPath
    watchChanges: true
    blockLoading: true

    onLoaded: {
      root.config = Model.parseConfig(configFile.text())
      root.configRevision++
    }
    onFileChanged: reload()
    onLoadFailed: {
      root.config = Model.defaultConfig()
      root.configRevision++
    }
  }

  function saveConfig(nextCfg) {
    var clean = Model.sanitizeConfig(nextCfg)
    root.config = clean
    root.configRevision++
    configFile.setText(JSON.stringify(clean, null, 2) + "\n")
  }

  function cloneConfig() {
    return Model.sanitizeConfig(root.config)
  }

  function toggleMaster() {
    var next = cloneConfig()
    next.active = !next.active
    saveConfig(next)
  }

  function setMasterActive(val) {
    var next = cloneConfig()
    next.active = !!val
    saveConfig(next)
  }

  function setCornerSize(px) {
    var next = cloneConfig()
    next.cornerSize = px
    saveConfig(next)
  }

  function setHintMode(mode) {
    var next = cloneConfig()
    next.hintMode = mode
    saveConfig(next)
  }

  function setHoverDelay(ms) {
    var next = cloneConfig()
    next.hoverDelayMs = ms
    saveConfig(next)
  }

  function setScrollCooldown(ms) {
    var next = cloneConfig()
    next.scrollCooldownMs = ms
    saveConfig(next)
  }

  function toggleInvertScroll() {
    var next = cloneConfig()
    next.invertScroll = !next.invertScroll
    saveConfig(next)
  }

  function toggleRespectFullscreen() {
    var next = cloneConfig()
    next.respectFullscreen = !next.respectFullscreen
    saveConfig(next)
  }

  function toggleAvoidBar() {
    var next = cloneConfig()
    next.avoidBar = !next.avoidBar
    saveConfig(next)
  }

  function toggleZoneActive(zoneId) {
    var next = cloneConfig()
    if (!next.zones[zoneId]) return
    next.zones[zoneId].active = !next.zones[zoneId].active
    saveConfig(next)
  }

  function toggleZoneRequireShift(zoneId) {
    var next = cloneConfig()
    if (!next.zones[zoneId]) return
    next.zones[zoneId].requireShift = !next.zones[zoneId].requireShift
    saveConfig(next)
  }

  function setZoneAction(zoneId, triggerKey, actionId) {
    var next = cloneConfig()
    if (!next.zones[zoneId]) return
    next.zones[zoneId][triggerKey] = actionId
    saveConfig(next)
  }

  function cycleZoneAction(zoneId, triggerKey, delta) {
    var next = cloneConfig()
    if (!next.zones[zoneId]) return
    var isScroll = triggerKey === "scroll" || triggerKey === "ctrlScroll"
    var list = isScroll ? Model.SCROLL_ACTIONS : Model.TRIGGER_ACTIONS
    next.zones[zoneId][triggerKey] = Model.cycleInList(list, next.zones[zoneId][triggerKey], delta || 1)
    saveConfig(next)
  }

  function resetDefaults() {
    saveConfig(Model.defaultConfig())
  }

  // Strict whitelisted scroll action execution (dir: +1 forward/down, -1 backward/up)
  function runScroll(action, dir) {
    var forward = dir >= 0
    switch (action) {
      case "cycle-windows":
        if (forward) {
          Hyprland.dispatch("hl.dsp.window.cycle_next()")
          Hyprland.dispatch("hl.dsp.window.bring_to_top()")
        } else {
          Hyprland.dispatch("hl.dsp.window.alter_zorder({ mode = \"bottom\" })")
          Hyprland.dispatch("hl.dsp.window.cycle_next({ next = false })")
        }
        break
      case "switch-workspace":
        Hyprland.dispatch(forward
          ? "hl.dsp.focus({ workspace = \"m+1\" })"
          : "hl.dsp.focus({ workspace = \"m-1\" })")
        break
      case "switch-workspace-all":
        Hyprland.dispatch(forward
          ? "hl.dsp.focus({ workspace = \"r+1\" })"
          : "hl.dsp.focus({ workspace = \"r-1\" })")
        break
      case "volume":
        Util.execArgv(["omarchy-audio-output-volume", forward ? "lower" : "raise"])
        break
      case "brightness":
        Util.execArgv(["omarchy-brightness-display", forward ? "5%-" : "+5%"])
        break
      case "media-track":
        Util.execArgv(["omarchy-shell", "media", forward ? "next" : "previous"])
        break
      case "cycle-layout":
        Util.execArgv(forward
          ? ["omarchy-hyprland-workspace-layout-toggle"]
          : ["omarchy-hyprland-workspace-layout-toggle", "back"])
        break
      case "focus-lr":
        Hyprland.dispatch(forward
          ? "hl.dsp.focus({ direction = \"r\" })"
          : "hl.dsp.focus({ direction = \"l\" })")
        break
      default:
        break
    }
  }

  // Strict whitelisted click/hover action execution
  function runTrigger(action) {
    switch (action) {
      case "overview-dock":
        Util.execArgv(["omarchy-shell", "omarchy.dock", "apps"])
        break
      case "app-launcher":
        Util.execArgv(["omarchy-menu", "toggle", "apps"])
        break
      case "omarchy-menu":
        Util.execArgv(["omarchy-menu", "toggle"])
        break
      case "close-window":
        Hyprland.dispatch("hl.dsp.window.close()")
        break
      case "minimize-window":
        Util.execArgv(["omarchy-hyprland-window-minimize"])
        break
      case "toggle-fullscreen":
        Hyprland.dispatch("hl.dsp.window.fullscreen({ mode = \"fullscreen\" })")
        break
      case "toggle-maximize":
        Hyprland.dispatch("hl.dsp.window.fullscreen({ mode = \"maximized\" })")
        break
      case "toggle-floating":
        Hyprland.dispatch("hl.dsp.window.float({ action = \"toggle\" })")
        break
      case "pop-window":
        Util.execArgv(["omarchy-hyprland-window-pop"])
        break
      case "quake-terminal":
        Hyprland.dispatch("hl.dsp.workspace.toggle_special(\"qconsole\")")
        break
      case "scratchpad":
        Hyprland.dispatch("hl.dsp.workspace.toggle_special(\"scratchpad\")")
        break
      case "move-to-scratchpad":
        Hyprland.dispatch("hl.dsp.window.move({ workspace = \"special:scratchpad\", follow = false })")
        break
      case "previous-workspace":
        Hyprland.dispatch("hl.dsp.focus({ workspace = \"previous_per_monitor\" })")
        break
      case "clipboard":
        Util.execArgv(["omarchy-shell", "shell", "toggle", "omarchy.clipboard"])
        break
      case "emoji-picker":
        Util.execArgv(["omarchy-shell", "shell", "toggle", "omarchy.emojis"])
        break
      case "screenshot":
        Util.execArgv(["omarchy-capture-screenshot"])
        break
      case "media-play-pause":
        Util.execArgv(["omarchy-shell", "media", "playPause"])
        break
      case "mute":
        Util.execArgv(["omarchy-audio-output-volume", "mute-toggle"])
        break
      case "toggle-split":
        Hyprland.dispatch("hl.dsp.layout(\"togglesplit\")")
        break
      case "cycle-layout":
        Util.execArgv(["omarchy-hyprland-workspace-layout-toggle"])
        break
      case "toggle-bar":
        Util.execArgv(["omarchy-toggle-bar"])
        break
      case "lock-screen":
        Util.execArgv(["omarchy-system-lock"])
        break
      default:
        break
    }
  }

  IpcHandler {
    target: "hardik88t.hotcorners"

    function toggle(): string {
      root.toggleMaster()
      return root.hotCornersActive ? "on" : "off"
    }

    function on(): string {
      root.setMasterActive(true)
      return "on"
    }

    function off(): string {
      root.setMasterActive(false)
      return "off"
    }

    function status(): string {
      return JSON.stringify({
        active: root.hotCornersActive,
        enabledZones: root.enabledZonesCount,
        avoidBar: !!root.config.avoidBar,
        configPath: root.configPath
      })
    }
  }

  Variants {
    model: Quickshell.screens

    Item {
      required property var modelData
      readonly property var targetScreen: modelData

      CornerZone { screen: targetScreen; service: root; zoneId: "bottom-left";  isEdge: false }
      CornerZone { screen: targetScreen; service: root; zoneId: "bottom-right"; isEdge: false }
      CornerZone { screen: targetScreen; service: root; zoneId: "top-left";     isEdge: false }
      CornerZone { screen: targetScreen; service: root; zoneId: "top-right";    isEdge: false }
      CornerZone { screen: targetScreen; service: root; zoneId: "left-edge";    isEdge: true  }
      CornerZone { screen: targetScreen; service: root; zoneId: "right-edge";   isEdge: true  }
    }
  }
}
