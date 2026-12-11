# Omarchy Hot Corners (`hardik88t.hotcorners`)

Native [Omarchy](https://omarchy.org/) shell (Quickshell) plugin that adds **mouse scroll, click, right-click, middle-click, and hover-dwell actions** to all **4 screen corners** plus **2 optional side edge zones** — built for effortless mouse-only or mobile remote desktop (RustDesk) control on a keyboard-first Hyprland desktop.

## Features

- **6 configurable zones:** Bottom-Left, Bottom-Right, Top-Left, Top-Right, Left Edge, Right Edge
- **5 triggers per zone:** Scroll Wheel, Left Click, Right Click, Middle Click, and Hover (with configurable dwell delay)
- **Smart bar clearance:** Top corners automatically offset below reserved bar space so bar buttons remain clickable
- **Bar widget + mouse-only Settings Popup:** Click the `󰆟` bar icon to configure every corner, size, hint visibility, scroll inversion, and fullscreen behavior without touching a keyboard; right-click the bar icon to pause/resume
- **Zero extra daemons:** Runs natively inside `omarchy-shell` with zero timers running while idle
- **Persistent JSON config:** Stored in `~/.config/omarchy/hotcorners.json` (hot-reloaded on edit)
- **CLI IPC control:** `omarchy-shell hardik88t.hotcorners <toggle|on|off|status>`

## Default Mapping

| Zone | Active | Scroll | Left Click | Right Click | Middle Click |
|------|--------|--------|------------|-------------|--------------|
| **Bottom-Left** | On | Cycle Windows | Apps Grid (Dock) | Omarchy Menu | Clipboard History |
| **Bottom-Right** | On | Workspaces (Open) | Close Window | Quake Terminal | Toggle Fullscreen |
| **Top-Left** | On | Brightness | App Launcher | Toggle Floating | Previous Workspace |
| **Top-Right** | On | Volume | Mute Audio | Toggle Scratchpad | Play / Pause |
| **Left Edge** | Off | Cycle Windows | None | None | None |
| **Right Edge** | Off | Workspaces (Open) | None | None | None |

## Available Actions

### Scroll Actions
- `cycle-windows` — Cycle open windows/apps
- `switch-workspace` — Switch between open workspaces (`m+1` / `m-1`)
- `switch-workspace-all` — Switch workspaces including empty ones (`r+1` / `r-1`)
- `volume` — Output volume with Omarchy OSD
- `brightness` — Display brightness with Omarchy OSD
- `media-track` — Next / previous media track
- `cycle-layout` — Cycle workspace layout (dwindle / floating / scrolling)
- `focus-lr` — Move window focus left / right
- `none` — Disabled

### Click / Hover Actions
`overview-dock`, `app-launcher`, `omarchy-menu`, `close-window`, `minimize-window`, `toggle-fullscreen`, `toggle-maximize`, `toggle-floating`, `pop-window`, `quake-terminal`, `scratchpad`, `move-to-scratchpad`, `previous-workspace`, `clipboard`, `emoji-picker`, `screenshot`, `media-play-pause`, `mute`, `toggle-split`, `cycle-layout`, `toggle-bar`, `lock-screen`, `none`.

## Installation

```bash
omarchy plugin add https://github.com/hardik88t/omarchy-hotcorners.git --enable
```

Or manually:

```bash
git clone https://github.com/hardik88t/omarchy-hotcorners.git ~/.config/omarchy/plugins/hardik88t.hotcorners
omarchy plugin enable hardik88t.hotcorners
```

## Configuration

Use the **Hot Corners** popup card in the bar, or edit `~/.config/omarchy/hotcorners.json` directly (changes reload automatically).

## CLI Control

```bash
omarchy-shell hardik88t.hotcorners toggle
omarchy-shell hardik88t.hotcorners on
omarchy-shell hardik88t.hotcorners off
omarchy-shell hardik88t.hotcorners status
```

## License

MIT
