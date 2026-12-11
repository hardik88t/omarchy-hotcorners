# Omarchy Hot Corners (`hardik88t.hotcorners`)

Native [Omarchy](https://omarchy.org/) shell (Quickshell) plugin that adds **mouse scroll, click, right-click, middle-click, Ctrl+mouse, Shift-Lock guard, and hover-dwell actions** to all **4 true screen corners** plus **2 optional side edge zones** — built for effortless mouse-only or mobile remote desktop (RustDesk) control on a keyboard-first Hyprland desktop.

## Features

- **True screen corners:** Corners anchor directly to `(0, 0)`, `(right, 0)`, `(0, bottom)`, and `(right, bottom)` by default (with an optional *Offset Below Top Bar* setting if you prefer).
- **6 configurable zones:** Top-Left, Top-Right, Bottom-Left, Bottom-Right, Left Edge, Right Edge.
- **Normal + `Ctrl+` triggers per zone:**
  - Normal: **Scroll**, **Left Click**, **Right Click**, **Middle Click**, **Hover**
  - Ctrl+: **Ctrl + Scroll**, **Ctrl + Left**, **Ctrl + Right**, **Ctrl + Middle**
- **Per-zone Shift Lock (`⇧`):** Require **Shift** to be held for a corner to fire — when enabled on a corner (e.g. Top-Right), plain click/scroll and `Ctrl+` actions do nothing until `Shift` is held (`Shift+Click`, `Shift+Scroll`, `Shift+Ctrl+Click`, `Shift+Ctrl+Scroll`).
- **Interactive Mini-Screen UI:** Click the `󰆟` bar widget to see a visual screen map, toggle zones/Shift-Lock, switch between `Normal` and `Ctrl +` tabs, and jump straight to any action via the inline picker (or `‹`/`›` arrows). Right-click the bar icon to pause/resume.
- **Zero extra daemons:** Runs natively inside `omarchy-shell` with zero idle timers.
- **Persistent JSON config:** Stored in `~/.config/omarchy/hotcorners.json` (hot-reloaded on edit).

## Default Mapping

| Zone | Active | Scroll / Ctrl+Scroll | Left / Ctrl+Left | Right / Ctrl+Right | Middle |
|------|--------|----------------------|------------------|--------------------|--------|
| **Bottom-Left** | On | Cycle Windows / Focus L-R | Apps Grid / App Launcher | Omarchy Menu / Screenshot | Clipboard |
| **Bottom-Right** | On | Workspaces (Open) / Workspaces (All) | Close Window / Minimize | Quake Terminal / Toggle Float | Fullscreen |
| **Top-Left** | On | Brightness / Cycle Layout | App Launcher / Screenshot | Toggle Float / None | Prev Workspace |
| **Top-Right** | On | Volume / Media Track | Mute / Lock Screen | Scratchpad / None | Play / Pause |
| **Left Edge** | Off | Cycle Windows / None | None | None | None |
| **Right Edge** | Off | Workspaces (Open) / None | None | None | None |

## Installation

```bash
omarchy plugin add https://github.com/hardik88t/omarchy-hotcorners.git --enable
```

## CLI Control

```bash
omarchy-shell hardik88t.hotcorners toggle
omarchy-shell hardik88t.hotcorners on
omarchy-shell hardik88t.hotcorners off
omarchy-shell hardik88t.hotcorners status
```

## License

MIT
