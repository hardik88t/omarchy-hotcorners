.pragma library

var ZONES = [
  { id: "bottom-left",  shortKey: "zone.bl.short", nameKey: "zone.bl.name", isEdge: false },
  { id: "bottom-right", shortKey: "zone.br.short", nameKey: "zone.br.name", isEdge: false },
  { id: "top-left",     shortKey: "zone.tl.short", nameKey: "zone.tl.name", isEdge: false },
  { id: "top-right",    shortKey: "zone.tr.short", nameKey: "zone.tr.name", isEdge: false },
  { id: "left-edge",    shortKey: "zone.le.short", nameKey: "zone.le.name", isEdge: true  },
  { id: "right-edge",   shortKey: "zone.re.short", nameKey: "zone.re.name", isEdge: true  }
];

var SCROLL_ACTIONS = [
  "none",
  "cycle-windows",
  "switch-workspace",
  "switch-workspace-all",
  "volume",
  "brightness",
  "media-track",
  "cycle-layout",
  "focus-lr"
];

var TRIGGER_ACTIONS = [
  "none",
  "overview-dock",
  "app-launcher",
  "omarchy-menu",
  "close-window",
  "minimize-window",
  "toggle-fullscreen",
  "toggle-maximize",
  "toggle-floating",
  "pop-window",
  "quake-terminal",
  "scratchpad",
  "move-to-scratchpad",
  "previous-workspace",
  "clipboard",
  "emoji-picker",
  "screenshot",
  "media-play-pause",
  "mute",
  "toggle-split",
  "cycle-layout",
  "toggle-bar",
  "lock-screen"
];

var CORNER_SIZES = [20, 32, 48];
var HINT_MODES = ["hover", "always", "off"];
var HOVER_DELAYS = [250, 450, 700];
var SCROLL_COOLDOWNS = [80, 140, 240];

function defaultConfig() {
  return {
    version: 1,
    active: true,
    cornerSize: 32,
    edgeLength: 220,
    edgeThickness: 12,
    hintMode: "hover",
    hoverDelayMs: 450,
    scrollCooldownMs: 140,
    invertScroll: false,
    respectFullscreen: false,
    zones: {
      "bottom-left": {
        active: true,
        scroll: "cycle-windows",
        click: "overview-dock",
        rightClick: "omarchy-menu",
        middleClick: "clipboard",
        hover: "none"
      },
      "bottom-right": {
        active: true,
        scroll: "switch-workspace",
        click: "close-window",
        rightClick: "quake-terminal",
        middleClick: "toggle-fullscreen",
        hover: "none"
      },
      "top-left": {
        active: true,
        scroll: "brightness",
        click: "app-launcher",
        rightClick: "toggle-floating",
        middleClick: "previous-workspace",
        hover: "none"
      },
      "top-right": {
        active: true,
        scroll: "volume",
        click: "mute",
        rightClick: "scratchpad",
        middleClick: "media-play-pause",
        hover: "none"
      },
      "left-edge": {
        active: false,
        scroll: "cycle-windows",
        click: "none",
        rightClick: "none",
        middleClick: "none",
        hover: "none"
      },
      "right-edge": {
        active: false,
        scroll: "switch-workspace",
        click: "none",
        rightClick: "none",
        middleClick: "none",
        hover: "none"
      }
    }
  };
}

function validScrollAction(value, fallback) {
  return SCROLL_ACTIONS.indexOf(value) !== -1 ? value : fallback;
}

function validTriggerAction(value, fallback) {
  return TRIGGER_ACTIONS.indexOf(value) !== -1 ? value : fallback;
}

function clampInt(value, min, max, fallback) {
  var n = Number(value);
  if (!isFinite(n)) return fallback;
  n = Math.round(n);
  if (n < min) return min;
  if (n > max) return max;
  return n;
}

function sanitizeConfig(raw) {
  var def = defaultConfig();
  if (!raw || typeof raw !== "object") return def;

  var out = defaultConfig();
  if (typeof raw.active === "boolean") out.active = raw.active;
  out.cornerSize = clampInt(raw.cornerSize, 12, 80, def.cornerSize);
  out.edgeLength = clampInt(raw.edgeLength, 80, 600, def.edgeLength);
  out.edgeThickness = clampInt(raw.edgeThickness, 6, 36, def.edgeThickness);
  if (HINT_MODES.indexOf(raw.hintMode) !== -1) out.hintMode = raw.hintMode;
  out.hoverDelayMs = clampInt(raw.hoverDelayMs, 100, 2000, def.hoverDelayMs);
  out.scrollCooldownMs = clampInt(raw.scrollCooldownMs, 40, 1000, def.scrollCooldownMs);
  if (typeof raw.invertScroll === "boolean") out.invertScroll = raw.invertScroll;
  if (typeof raw.respectFullscreen === "boolean") out.respectFullscreen = raw.respectFullscreen;

  if (raw.zones && typeof raw.zones === "object") {
    for (var i = 0; i < ZONES.length; i++) {
      var id = ZONES[i].id;
      var rz = raw.zones[id];
      var dz = def.zones[id];
      if (!rz || typeof rz !== "object") continue;
      out.zones[id] = {
        active: typeof rz.active === "boolean" ? rz.active : dz.active,
        scroll: validScrollAction(rz.scroll, dz.scroll),
        click: validTriggerAction(rz.click, dz.click),
        rightClick: validTriggerAction(rz.rightClick, dz.rightClick),
        middleClick: validTriggerAction(rz.middleClick, dz.middleClick),
        hover: validTriggerAction(rz.hover, dz.hover)
      };
    }
  }
  return out;
}

function parseConfig(text) {
  if (!text || typeof text !== "string" || text.length > 65536) {
    return defaultConfig();
  }
  try {
    return sanitizeConfig(JSON.parse(text));
  } catch (e) {
    return defaultConfig();
  }
}

function cycleInList(list, current, delta) {
  var idx = list.indexOf(current);
  if (idx === -1) idx = 0;
  var next = (idx + delta) % list.length;
  if (next < 0) next += list.length;
  return list[next];
}

function activeZoneCount(cfg) {
  if (!cfg || !cfg.zones) return 0;
  var count = 0;
  for (var i = 0; i < ZONES.length; i++) {
    var z = cfg.zones[ZONES[i].id];
    if (z && z.active) count++;
  }
  return count;
}

function zoneMeta(id) {
  for (var i = 0; i < ZONES.length; i++) {
    if (ZONES[i].id === id) return ZONES[i];
  }
  return ZONES[0];
}
