# nixos-dotfiles

A NixOS desktop built around **Hyprland** (configured in Lua) and a hand-written **Quickshell** shell. The system and user environment are declared with flakes and Home Manager. Most app configs under `config/` are live-symlinked into `~/.config`, so editing them in the repo applies immediately — no rebuild.

<div align="center">

![NixOS](https://img.shields.io/badge/NixOS-26.11-5277C3?style=flat&logo=nixos&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-v0.57.2%20·%20Lua-58E1FF?style=flat)
![Quickshell](https://img.shields.io/badge/Quickshell-git-F5C2E7?style=flat)
![Theme](https://img.shields.io/badge/Catppuccin-Mocha%20Pink-F5C2E7?style=flat)
![License](https://img.shields.io/badge/License-MIT-A6E3A1?style=flat)

</div>

https://github.com/user-attachments/assets/370773de-65d8-40f3-ad4d-80987ba59b45



---

## Contents

- [Stack](#stack)
- [Layout](#layout)
- [The bar](#the-bar)
- [Panels](#panels)
- [Pomodoro & focus mode](#pomodoro--focus-mode)
- [Theming](#theming)
- [Hyprland](#hyprland)
- [Neovim](#neovim)
- [Services](#services)
- [Keybinds](#keybinds)
- [IPC](#ipc)
- [Install](#install)
- [Day-to-day](#day-to-day)
- [Notes](#notes)

---

## Stack

| Area          | Choice                                                                  |
| ------------- | ----------------------------------------------------------------------- |
| OS            | NixOS `nixos-26.11`, with `nixos-unstable` available as `pkgs-unstable` |
| Compositor    | Hyprland `v0.57.2` (pinned flake tag), Lua config                       |
| Shell / bar   | Quickshell (upstream git flake), custom QML                             |
| Login / boot  | SDDM + Plymouth (Catppuccin), systemd-boot, Linux 6.18.66 (pinned)      |
| GPU           | AMD iGPU + NVIDIA (open driver, PRIME offload)                          |
| Terminal      | Kitty + Starship                                                        |
| Editors       | Neovim (minimal, built-in `vim.pack`), Zed, PlatformIO                 |
| Files         | Thunar + Yazi                                                           |
| Browsers      | Zen (default, flake) + Brave                                            |
| Music / video | MPD + rmpc, Spotify (Spicetify), mpv (MPRIS)                     |
| Media server  | Jellyfin (Transmission GTK client)                              |
| Notifications | own Python D-Bus daemon → Quickshell                                    |
| Audio         | PipeWire + WirePlumber                                                  |
| DNS           | systemd-resolved, per-link DHCP DNS, AdGuard via the Pi                 |
| Remote        | Tailscale, NFS (via private modules)                                    |
| AI            | opencode (unstable)                                                     |
| Font          | JetBrainsMono Nerd Font                                                 |

### Flake inputs

| Input              | Source                                              |
| ------------------ | --------------------------------------------------- |
| `nixpkgs`          | `github:NixOS/nixpkgs/nixos-26.11`                  |
| `nixpkgs-unstable` | `github:NixOS/nixpkgs/nixos-unstable`               |
| `home-manager`     | `github:nix-community/home-manager/release-26.11`   |
| `hyprland`         | `github:hyprwm/Hyprland/v0.57.2`                    |
| `hyprland-plugins` | `github:hyprwm/hyprland-plugins` (follows `hyprland`) |
| `hyprscreenshot`   | `github:hyprwm/hyprscreenshot`                      |
| `hyprgraphics`     | `github:hyprwm/hyprgraphics/v0.9.0`                 |
| `hyprtoolkit`      | `github:hyprwm/hyprtoolkit`                         |
| `hyprpaper`        | `github:hyprwm/hyprpaper`                           |
| `zen-browser`      | `github:0xc000022070/zen-browser-flake`             |
| `quickshell`       | `git+https://git.outfoxxed.me/outfoxxed/quickshell` |
| `spicetify-nix`    | `github:Gerg-L/spicetify-nix`                       |
| `nix-index-database` | `github:nix-community/nix-index-database`         |
| `reel`             | `git+file:///home/alpha/projects/reel` (local)      |

---

## Layout

```
nixos-dotfiles/
├── flake.nix / flake.lock
├── configuration.nix            system entry → modules/system/*
├── home.nix                     Home Manager entry → modules/home/*
├── hardware-configuration.nix
├── pkgs/pomodoro-bomb/          the original PySide6 dynamite timer (own derivation)
├── modules/
│   ├── system/
│   │   ├── boot/                kernel, plymouth
│   │   ├── hardware/            nvidia PRIME, bluetooth, /mnt/ssd, i2c
│   │   ├── display/             hyprland, portals, xserver, appimage, nix-ld, VirtualBox, Podman
│   │   ├── networking/          NetworkManager, firewall, resolved + DoT
│   │   ├── services/            audio, display-manager, jellyfin, media, misc, tailscale, udev, vnstat
│   │   └── fonts.nix  nix.nix  packages.nix  security.nix  users.nix
│   └── home/
│       ├── browsers/            zen, brave, mime defaults
│       ├── desktop/             hyprland pkgs, GTK, Qt, cursor
│       ├── dev/                 git, ssh, editors, languages, tools, ai
│       ├── media/               spicetify, mpv, mpd client tools, apps, mime, headphone battery
│       ├── office/              libreoffice, obsidian, xournal++
│       ├── shell/               bash aliases, starship
│       ├── packages.nix
│       └── symlinks.nix         mkOutOfStoreSymlink: config/* → ~/.config/*
└── config/
    ├── hypr/                    hyprland.lua + hyprland/*.lua, hypridle, hyprlock
    ├── quickshell/              the shell
    │   ├── shell.qml            global state, palettes, processes, IPC
    │   ├── UIState.qml / Colors.qml / Animations.qml
    │   ├── assets/              get-player.sh, notif-daemon.py, lyrics.py, subs.py, gifs …
    │   ├── state/               saved UI settings (bar, theme, eq, pomodoro …)
    │   └── components/          Bar, panels, overlays (one file each)
    ├── scripts/                 record, theme, nightlight, eq, power, screentime-poll …
    ├── cava/  nvim/  nvim-fancy/  kitty/  mpv/  rmpc/  yazi/  starship/  fastfetch/  vesktop/  wal/  zed/  opencode/
    └── zen/chrome/              userChrome / userContent
```

---

## The bar

Top, bottom, left or right, picked from the bar menu (`󰏘` button or `Super+Ctrl+B`). Settings are saved and restored at login.

| Setting      | Options                                                                         |
| ------------ | ------------------------------------------------------------------------------- |
| Position     | Top · Bottom · Left · Right (`Super+Shift+B` cycles)                           |
| Visibility   | Always · Auto-hide (touch the edge) · Hidden (`Super+B` toggles)                |
| Style        | **Default** · **i3bar** · **Enjoy** (Default without the work components) |
| Layout       | Attached · Floating (equal gap on every side, rounded corners)                  |
| Transparency | Opaque · Transparent                                                           |
| Theme        | Catppuccin · Rosé Pine · Nord · Dracula · Gruvbox · Tokyo Night · Monochrome, light/dark |

### Default style, left to right

| Component        | Left click                 | Right click         | Other                              |
| ---------------- | -------------------------- | ------------------- | ---------------------------------- |
| Workspaces       | Switch                     | Workspace overview  | I–V always shown · scroll to cycle |
| Music            | Play / pause               | Music panel         | Middle: next · scroll: next / prev |
| NixOS logo       | App launcher               | Wallpaper picker    | centered with the clock            |
| Clock / date     | Calendar                   | Clock panel         |                                    |
| Battery          | Screen time                | Headphone battery panel | animated while charging       |
| Volume           | Sound / EQ panel           | Mute                | Scroll ±5 %                        |
| Network          | Wi-Fi panel                | Bluetooth panel     | Middle: network usage panel        |
| Tray             | Activate                   | Menu                |                                    |
| Pomodoro bomb    | Pomodoro panel             | Start / pause       | Middle: reset · scroll: minutes    |
| Recorder `󰑋`     | Recorder menu / stop       | Recorder menu       | red timer while recording          |
| Sticky notes `󰎚` | Show / hide notes          |                     |                                    |
| Clipboard        | Clipboard panel            | Sticky notes        |                                    |
| Bar menu `󰏘`     | Bar & theme menu           | Next theme          |                                    |
| Dashboard        | Dashboard                  | Notification center |                                    |

While something plays, a mirrored cava visualizer runs behind the whole bar (attached layout).

On **Left** or **Right**, the bar becomes a vertical sidebar with the same groups as top/bottom: the workspaces and music stack from the top, the launcher + clock sit in the middle, and the status group stacks from the bottom. It is identical on both edges. Panels open beside the sidebar, anchored to the component that was clicked. The full-width cava stays horizontal-only; the compact media notch is used instead.

### i3bar style

A look-alike of i3bar + i3status: black bar, monospace text, i3 workspace buttons (blue focused, grey others, red urgent), and a status line with grey separators and i3status colours (green good, yellow degraded, red bad). Workspaces **1–10 are always shown** (plus any higher ones in use); empty ones are dimmed and occupied ones show app icons.

```
 1 2 3 | ♪ track | POMO 18:20 | REC | W: (73% at ssid) | BT: on | E: down | NET ↓1.2M ↑90K | /: 120 GiB | load: 0.4 | MEM: 4.1 GiB | VOL: 45% | BAT 85% | 2026-10-26 13:10:06 | tray | CLIP | DASH | ≡
```

Every block keeps its click / scroll actions (the `NET` block opens the network usage panel; the volume block left-clicks to the sound / EQ panel, right-clicks to mute and scrolls in 5 % steps). `≡` or right-click on empty bar space opens the bar menu. Clock and calendar panels open on the right in this style.

---

## Panels

Most panels slide in from their edge, take keyboard focus, and close with `Esc`. The launcher / wallpaper picker opens as a centered popup.

- **Dashboard** — avatar, power row (poweroff / reboot / lock / suspend / logout), night light (scroll for 1500–6500 K) and light/dark toggles, battery, CPU / RAM / disk rings, volume and brightness sliders, clock.
- **Launcher / command palette / wallpaper picker** — a centered 800×560 popup used for both. `Super+D` opens the app launcher (usage-sorted); type `/` for the command palette: `/nix <pkg>` (search executables via nix-index and run with `comma`), `/calc <expr>` (copy the result), `/files <name>` (fd → open), `/windows <title>` (focus a Hyprland window), `/web <query>` (DuckDuckGo, or open a URL). `Tab` completes a command, `Enter` acts, `Esc` or clicking outside closes. `Super+W` opens the wallpaper picker (thumbnail grid of `~/wallpapers` and its subfolders, re-read every time it opens); **All** shows everything, the dropdown filters to one folder (`good`, `nixos`, `sketchy`, `human`, or **Uncategorized** for root-level images), and the search box narrows within the selection. `←` / `→` / `↑` / `↓` navigate, `Enter` applies.
- **Music** — opens right under the music component in the bar. Title, artist, seek bar, controls on a live cava backdrop; dancing GIF or draggable vinyl; player picker (Auto or a pinned MPRIS player).
- **Sticky notes** — a floating note you **drag anywhere** by its header (position remembered). Tabs, six paper colours, autosave to `~/.local/share/quickshell/notes.json` (outside the repo). Stays open while you use other panels. `Ctrl+N` new · `Ctrl+W` delete · `Ctrl+Tab` switch.
- **Screen recorder** — full screen, a specific monitor, or a `slurp` region, with a **Sound** switch: laptop audio · laptop + mic · off. Uses [gpu-screen-recorder](https://git.dec05eba.com/gpu-screen-recorder/about/) (hardware encoding, 60 fps), records to `.mkv` so nothing is lost if it crashes, then remuxes to `.mp4` in `~/Videos/screen-recordings/`. Audio is encoded as **AAC** (`-k h264 -ac aac`), so finished clips upload straight to X / Twitter. A watchdog saves and notifies if the recorder stalls; stop always works. Also `config/scripts/record.sh full|output NAME|region|stop|toggle|status`, log in `~/.cache/qs-record.log`. The `Super+R` / `Super+Alt+R` / `Super+Ctrl+R` shortcuts call `record.sh` for external / laptop / region recording.
- **Clipboard** — cliphist history with image thumbnails, emoji and kaomoji search.
- **Notification center** — 50-item history and Do Not Disturb.
- **Wi-Fi / Bluetooth** — connect with password; pair / connect / re-pair / forget. The Bluetooth panel refreshes live while open, shows the device type, battery and the actual connect failure ("Refused — switch device to BT", …) instead of a silent "Paired".
- **Headphone battery** — endurance and battery condition for paired Bluetooth devices, from a 2-min systemd sampler. Shows %/h drain, projected runtime, charge cycles and health trend per device; opens by right-clicking the bar battery notch (or `qs ipc call headphone toggle`).
- **Network usage** — live ↓ / ↑ totals, a 2-minute graph and the top apps / sites for **now** or **today** (`Tab` / `T` switches). Middle-click the network block in the bar, or the `NET` block in the i3 style, opens it (`Super+I`, or `qs ipc call net toggle`). It reads `/run/netmon/live.json` from a separate `netmon` root service (bandwhich + `resolvectl monitor`) that is **not** part of this repo; without that service the panel shows "netmon isn't running".
- **Calendar** — AD and Bikram Sambat (BS 2000–2090, full BS ↔ AD conversion).
- **Clock** — analog clock, timer, stopwatch with laps, alarms.
- **Sound** — output/microphone picker with per-device volume and mute (right-click the volume notch). A 3.5 mm jack is a *port* on the analog card, not a separate PipeWire device, so the panel names the active port (`Ryzen HD Audio Contro… · Headphones`) and switches the icon. An **Applications** section lists apps currently playing audio — one row per app (all its streams/tabs move together) with volume slider, wheel ±5 %, and mute; the list scrolls when there are many apps.
- **Equalizer** — 10 bands (32 Hz – 16 kHz, ±12 dB), presets, response curve; runs a PipeWire filter-chain (`scripts/eq.sh`).
- **Workspace overview** — every occupied workspace with a live mini-map of its windows. Click a window to jump to it, **drag it onto another workspace (or `＋ new workspace`) to move it there**, `1`–`9` to switch.
- **Screen time** — today's total, hourly chart, 7-day view with **previous-week navigation** (arrows, or the `this week` / `today` button to jump back), most-used apps. Counts time at the computer: pauses after 2 min without input or when locked, but **keeps counting while a video plays** (browser, mpv, VLC, Jellyfin…). Music alone doesn't count when you're idle. Days split at midnight. Data in `~/.local/share/quickshell/screentime.json`, 35 days kept.
- **Wellbeing** — eye-break reminders in the battery/screen-time panel: remind every N minutes, look away for N seconds (5s steps, default 30s), chime with playback volume, and a top-of-screen break card with a Done button. Pauses and resets while idle or locked. Settings and current phase are saved in `state/wellbeing`.
- **Bar menu** — every bar setting from the table above, plus theme previews.

### Recording for X / Twitter

Recordings use H.264 + AAC, so the resulting `.mp4` uploads directly. X rejects clips wider than a 3:1 aspect ratio, so pad very wide region captures to 16:9 before uploading:

```sh
ffmpeg -i in.mp4 -vf "pad=iw:ceil(iw*9/16/2)*2:0:(oh-ih)/2:black" -c:v libx264 -preset veryfast -crf 20 -pix_fmt yuv420p -c:a aac -b:a 160k out.mp4
```

---

## Lyrics & subtitles

The bar no longer draws a lyrics ticker. The fetch scripts are still shipped for
manual use: `assets/lyrics.py` (synced lyrics from [LRCLIB](https://lrclib.net))
and `assets/subs.py` (YouTube captions via yt-dlp), with results cached in
`~/.cache/quickshell/{lyrics,subs}/`.

### Optional browser cookies

Subtitle fetching does not discover or read browser profiles by default. To let
`yt-dlp` use a specific Zen/Firefox session, put that profile's absolute directory
in `~/.config/quickshell/subs-cookie-profile` (one line). For example:

```sh
printf '%s\n' "$HOME/.config/zen/your-profile" > ~/.config/quickshell/subs-cookie-profile
```

Choose the directory containing `cookies.sqlite`, not the database file itself.
This lets yt-dlp access that browser session and make authenticated requests.
Delete or empty the setting file to return to anonymous requests. Cookies are
optional; anonymous requests can still be rate limited or require login.

---

## Pomodoro & focus mode

The pomodoro lives in Quickshell: bomb notch with countdown and burning fuse, a panel with the dynamite, start / pause / reset / skip, focus / break / long-break steppers and session dots. When a phase ends: notification, explosion sound and a click-through fullscreen BOOM. Settings are saved in `state/pomodoro`.

**Focus mode** kicks in automatically while a *focus* session is running:

- the bar is fully hidden — no edge peek, no panels bringing it back
- Do Not Disturb on (your previous setting returns afterwards; the pomodoro's own alerts still come through)
- a small click-through timer pill at the top with a progress line
- optional jump to a dedicated workspace — `pomoZenWs` in `shell.qml` (`0` = stay where you are)

Pausing, stopping or reaching the break ends focus mode. `qs ipc call pomozen on|off|toggle` enables / disables it (resets to on at restart).

---

## Theming

Colours come from official palettes defined once in `shell.qml` (`palettes`, exposed as `root.wal*`), mirrored by `Colors.qml`. `root.card(a)` / `root.hover(a)` give insets and hovers that work in both light and dark. With Catppuccin, both accents are pink (`#f5c2e7`), so the shell doesn't drift into mauve. Other themes use their own accent pair: Rosé Pine iris/rose, Nord frost/frost-teal, Dracula purple/pink, Gruvbox orange/yellow, Tokyo Night blue/cyan.

The rest of the desktop is Catppuccin Mocha Pink: GTK, SDDM, Plymouth, Spicetify, Zen, Starship, Yazi, rmpc, mpv, fzf. Hyprland runs `wal --theme catppuccin-mocha-pink` at startup for the pywal templates. The light/dark toggle also flips the desktop colour-scheme hint and the GTK3 theme via `config/scripts/theme.sh`.

Wallpapers live in `~/wallpapers/`. Group them into subfolders to get categories in the picker (`good/`, `nixos/`, `sketchy/`, `human/`, …); images at the top level show up under **Uncategorized**. Picking one hands it to `hyprpaper` (animated GIFs and WebPs play in place), links it as `~/wallpapers/current` and writes a plain lock-screen copy for hyprlock. `Super+W` opens the wallpaper picker; `Super+Shift+W` plays a shuffled queue across every folder. For a single category, run `~/.config/scripts/random-wallpaper.sh <category>` (e.g. `random-wallpaper.sh nixos`).

---

## Hyprland

Hyprland is pinned to the `v0.57.2` tag in `flake.nix`, and the whole config is Lua. `hyprland.lua` requires `monitors`, `env`, `execs`, `general`, `mocha`, `animations`, `gestures`, `keybinds`, `rules` and `extras` from `config/hypr/hyprland/`, with `peak` loaded last so it can override the base look.

- **Peak look** — `peak.lua` sets zero gaps, no rounding and a solid **monochrome border** on the active window (white) with quiet grey on inactive windows, a neutral shadow, and gentle dim (`inactive_opacity` 0.92) on inactive windows. Comment out `require("hyprland/peak")` in `hyprland.lua` to turn it off; the main knobs are `dim_strength`, `inactive_opacity` and the shadow `range` / colours.
- **Base look** — Blur is disabled globally (including Quickshell layers and the bar), and Kitty is fully opaque. Wobbly windows (`decoration.wobble`) are off, and animations are disabled in `animations.lua` (curves / leaves are kept inert for easy re-enable).
- **Portals** — `programs.hyprland.portalPackage` comes from the Hyprland flake, so the compositor and its `xdg-desktop-portal-hyprland` always match. `xdg-desktop-portal-gtk` stays in `xdg.portal.extraPortals` for file pickers. Home Manager's Hyprland is disabled (`package = null`, `portalPackage = null`), leaving exactly one compositor and one matching portal.
- **Monitors** — external only right now: `HDMI-A-1` 1920×1080@60, `eDP-1` disabled. Dual-screen (laptop at 144 Hz + HDMI side by side) and laptop-only layouts are kept commented in `monitors.lua`.
- **Startup** — ssh-add, `hyprpaper` (built against hyprgraphics/hyprtoolkit ≥ 0.9.0, so GIF and WebP wallpapers animate), pywal, night light restore, hypridle, cliphist watchers, polkit agent, Quickshell.
- **Idle** — dim at 4 min, lock at 8 min, screen off at 8.5 min.
- **Gestures** — 3-finger vertical: switch workspace · 3-finger horizontal: scroll-move · 4-finger pinch out / in: fullscreen on / off.
- **Extras** — `extras.lua` adds a drop-down terminal scratchpad (`Super+backtick`), a general scratchpad (`Super+Z`), tabbed window groups (`Super+G`, `Super+period` / `Super+comma`), terminal swallow, a colour picker (`Super+Shift+C`) and a video-wallpaper toggle via `mpvpaper` (`Super+Alt+W`).
- **Rules**
  - Zen → workspace 1, Obsidian → 2, Spotify → 3 (silent, no focus steal)
  - Picture-in-Picture: floating, pinned, aspect-locked, bottom-right at ¼ size
  - screen-sharing indicator: floating, pinned, bottom-centre · Telegram media viewer floats
  - idle inhibit for mpv / celluloid, YouTube in Zen, and fullscreen Zen
  - no shadow on tiled windows, square corners on all windows, square XWayland windows, JetBrains dialog fixes
  - dim behind polkit / keyring / file-picker dialogs
  - pomodoro-bomb pinned top-right without chrome; its blast overlay covers the whole monitor
  - Quickshell layers: no-anim rules for popups, sidebar and notifications

---

## Neovim

The active config is deliberately minimal: a single `config/nvim/init.lua` using Neovim's built-in `vim.pack` (no plugin-manager framework), aimed at "just code and run".

- **Colours / LSP** — gruber-darker and `nvim-lspconfig`; servers enable themselves only when installed (clangd, pyright, rust-analyzer, lua_ls, nil, nixd, ts_ls, gopls, qmlls).
- **Compile mode** — `<leader>c` prompts for a command (Makefile / Cargo / `build.sh` / per-language defaults), streams output into the quickfix list; `<leader>r` reruns, `<leader>k` kills, `<leader>q` closes it.
- **Navigation** — all built-in: `<leader>f` find, `<leader>g` grep, `<leader>b` buffers, `-` netrw, `<leader>t` terminal, `<leader>y` floating Yazi.
- **Quiet LSP** — completion plus `gd`, `K`, rename, code actions, references and a diagnostics-to-quickfix shortcut; diagnostics are underlines only. Transparent background, wrapped long lines, no icons or popups.

The older plugin-heavy lazy.nvim setup is still kept in `config/nvim-fancy/`, but `~/.config/nvim` points at the minimal one.

---

## Services

| What          | Where                     | Notes                                                       |
| ------------- | ------------------------- | ----------------------------------------------------------- |
| Jellyfin      | `services/jellyfin.nix`   | runs as `alpha`, waits for `/mnt/ssd`, library scan every 15 min (`/etc/jellyfin-api-key`) |
| Headphone battery | `media/headphone-battery.nix` | user timer every 2 min → `~/.local/state/headphone-battery/` |
| vnstat        | `services/vnstat.nix`     | per-interface network traffic history                       |
| MPD           | `services/media.nix`      | PipeWire output + `/tmp/mpd.fifo` for visualizers            |
| Tailscale     | `services/tailscale.nix`  | MagicDNS (`100.100.100.100`)                                 |
| VirtualBox / Podman / nix-ld | `display/hyprland.nix` | extension pack, `dockerCompat`, CUDA libs for foreign binaries |
| gpu-screen-recorder | `display/hyprland.nix` | `programs.gpu-screen-recorder` (capture permission) for the recorder |
| Nix           | `nix.nix`                 | weekly GC (> 7 days), auto-optimise, Hyprland / nix-community caches |

---

## Keybinds

| Keys                                   | Action                              |
| -------------------------------------- | ----------------------------------- |
| `Super+Return`                         | Kitty                               |
| `Super+D` / `Super+W`                  | Launcher / wallpaper picker         |
| `Super+Shift+W`                        | Next shuffled wallpaper             |
| `Super+A`                              | Dashboard                           |
| `Super+M`                              | Music panel                         |
| `Super+N`                              | Notification center                 |
| `Super+C`                              | Clipboard                           |
| `Super+Shift+N`                        | Sticky notes                        |
| `Super+I`                              | Network usage panel                 |
| `Super+P`                              | Pomodoro panel                      |
| `Super+B` / `Super+Shift+B` / `Super+Ctrl+B` | Bar show-hide / cycle position / bar menu |
| `Super+Shift+R`                        | Screen recorder menu                |
| `Super+R` / `Super+Alt+R` / `Super+Ctrl+R` | Record external / laptop / region |
| `Super+Tab`                            | Workspace overview                  |
| `Super+S`                              | Region screenshot (annotate/copy/save) |
| `Super+X`                              | Lock                                |
| `Super+Q` / `F` / `T`                  | Close / fullscreen / float          |
| `Super+H J K L` (arrows, `[` `]`)      | Focus                               |
| `Super+Shift+H J K L`                  | Move window                         |
| `Super+Ctrl+H J K L`                   | Resize                              |
| `Super+1…0` / `Super+Shift+1…0`        | Workspace / move window there       |
| `Super+Shift/Alt+scroll`               | Move window to next / prev workspace |
| `Super+LMB` / `Super+RMB`              | Drag / resize                       |
| `Super+backtick` / `Super+Z`           | Scratchpad terminal / scratchpad    |
| `Super+Shift+Z`                        | Send window to scratchpad           |
| `Super+G` / `Super+period` / `Super+comma` | Group make-break / next tab / previous tab |
| `Super+Shift+G` / `Super+Ctrl+G`       | Pull window out of group / lock group |
| `Super+Shift+C`                        | Pick a colour from the screen       |
| `Super+Alt+W`                          | Video wallpaper on / off            |
| `Super+Shift+E`                        | Exit Hyprland                       |

---

## IPC

```bash
qs ipc call launcher     toggle | apps | wallpapers
qs ipc call launcher     query "<text>"   # open with a prefilled command, e.g. "/calc "
qs ipc call wallpaper | dashboard | music | notifcenter | clipboard toggle
qs ipc call calendar | wifi | bluetooth | headphone | notes | overview | eq | screentime | net | disk | mem toggle
qs ipc call wallpaper    grid            # alias for opening the wallpaper picker
qs ipc call record       menu | full | region | stop
qs ipc call pomodoro     toggle | startPause | reset | skip
qs ipc call pomozen      on | off | toggle | dnd | bar
qs ipc call bar          toggle | autohide | cycle | menu | nextstyle | floating
qs ipc call bar          style <default|i3|enjoy> | position <top|bottom> | mode <shown|auto|hidden> | transparency <opaque|transparent>
qs ipc call theme        toggle | next | set <mocha|rosepine|nord|dracula|gruvbox|tokyonight|mono>
qs ipc call nightlight   toggle
qs ipc call randomwallpaper apply "<path>"
```

---

## Install

Needs NixOS with flakes. The config assumes the user `alpha`; change it in `flake.nix`, `home.nix`, `modules/system/users.nix`, the MPD / Jellyfin services, `execs.lua` and the SSH config if yours differs.

```bash
git clone https://github.com/robbsbro69/nixos ~/nixos-dotfiles
cd ~/nixos-dotfiles
sudo nixos-generate-config --show-hardware-config > hardware-configuration.nix

# check before the first build:
#   modules/system/hardware/gpu.nix          PRIME bus IDs (lspci) or drop the nvidia block
#   modules/system/display/xserver.nix       videoDrivers
#   modules/system/hardware/filesystem.nix   /mnt/ssd UUID (lsblk -f) or remove it
#   modules/system/users.nix + hyprland/env.lua   AQ_DRM_DEVICES (ls /dev/dri)
#   config/hypr/hyprland/monitors.lua        output names (hyprctl monitors)
#   modules/system/networking/base.nix       time zone

sudo nixos-rebuild switch --impure --flake ~/nixos-dotfiles#nixos
```

Add some images to `~/wallpapers/` and log in through SDDM.

---

## Day-to-day

```bash
nrs     # rebuild
nuprs   # flake update + rebuild
gnrs    # git add . && commit "update" && rebuild
```

Configs under `config/` are symlinked, so no rebuild is needed for them:

```bash
pkill -f 'quickshell -p'; sleep 0.5; setsid -f quickshell -p ~/.config/quickshell   # restart the shell
hyprctl reload                                                                      # re-read Hyprland
```

New files must be `git add`-ed before `nrs` — flakes ignore untracked files.

Other aliases: `ff` / `gf` (fastfetch with a random logo), `ls` / `ll` (eza), `webp2png`, `zip2cbz`, `btw`.

---

## Notes

- NVIDIA runs in PRIME offload; Hyprland is pinned to DRM cards via `AQ_DRM_DEVICES`.
- The bar and music panel each run their own cava, only while something plays.
- The network usage panel is only a front-end. It reads `/run/netmon/live.json`, written by a separate `netmon` root service (bandwhich + `resolvectl monitor`) that is not part of this repo. Provide your own service that writes JSON with live `down` / `up` (bytes/s), `apps` and `hosts` rows, a 120-sample `history` (2 minutes) and `today` totals; until then the panel shows "netmon isn't running".
- Shell updates are backed up to `~/.cache/qs-update-backups/<time>-<name>/` before files are changed.
- Sticky notes, screen time and caches live outside the repo on purpose.
- `nrs` builds with `--impure` so it can pick up an optional private module directory outside the repo.

## Credits

[NixOS](https://nixos.org) · [Hyprland](https://hyprland.org) · [Quickshell](https://quickshell.org) by outfoxxed · [Catppuccin](https://catppuccin.com) · [LRCLIB](https://lrclib.net) · [yt-dlp](https://github.com/yt-dlp/yt-dlp) · [gpu-screen-recorder](https://git.dec05eba.com/gpu-screen-recorder/about/) · Quickshell inspiration from [Harman1307/dotfiles-Hyprland](https://github.com/Harman1307/dotfiles-Hyprland)

## License

MIT
