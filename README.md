<a id="top"></a>

<a href="https://yolo-desktop.pages.dev/"><p align="center">
  <img
    src="assets/banner.png"
    alt="YOLO — Your Own Linux Overhaul"
    width="100%"
  />
</p></a>

<div align="center">

<a href="https://github.com/Bumblebee-3/YOLO/stargazers">
  <img alt="Stars" src="https://img.shields.io/github/stars/Bumblebee-3/YOLO?style=for-the-badge&logo=github&logoColor=081217&label=STARS&labelColor=4e87d9&color=d9bfa8">
</a>
<a href="https://github.com/Bumblebee-3/YOLO/commits/main">
  <img alt="Last commit" src="https://img.shields.io/github/last-commit/Bumblebee-3/YOLO?style=for-the-badge&logo=git&logoColor=081217&labelColor=4e87d9&color=d9bfa8">
</a>
<a href="LICENSE">
  <img alt="License" src="https://img.shields.io/github/license/Bumblebee-3/YOLO?style=for-the-badge&labelColor=4e87d9&color=d9bfa8">
</a>

</div>


<div align="center">

<br>

<a href="#installation"><img alt="Installation" src="https://img.shields.io/badge/01-INSTALLATION-081217?style=for-the-badge&labelColor=86b0eb"></a>
<a href="#features"><img alt="Features" src="https://img.shields.io/badge/02-FEATURES-081217?style=for-the-badge&labelColor=86b0eb"></a>
<a href="#wallpapers"><img alt="Wallpapers" src="https://img.shields.io/badge/03-WALLPAPERS-081217?style=for-the-badge&labelColor=86b0eb"></a>
<a href="#styles"><img alt="Styles" src="https://img.shields.io/badge/04-STYLES-081217?style=for-the-badge&labelColor=86b0eb"></a>
<br>
<a href="#keybindings"><img alt="Keybindings" src="https://img.shields.io/badge/05-KEYBINDINGS-081217?style=for-the-badge&labelColor=d9bfa8"></a>
<a href="#updating"><img alt="Updating" src="https://img.shields.io/badge/06-UPDATING-081217?style=for-the-badge&labelColor=d9bfa8"></a>
<a href="#contributing"><img alt="Contributing" src="https://img.shields.io/badge/07-CONTRIBUTING-081217?style=for-the-badge&labelColor=d9bfa8"></a>
<a href="#credits"><img alt="Credits" src="https://img.shields.io/badge/08-CREDITS-081217?style=for-the-badge&labelColor=d9bfa8"></a>

<br>

</div>


<div align="center">

<img alt="Arch" src="https://img.shields.io/badge/Arch_Linux-081217?style=for-the-badge&logo=archlinux&logoColor=0db2ff">
<img alt="Hyprland" src="https://img.shields.io/badge/Hyprland-081217?style=for-the-badge&logo=hyprland&logoColor=0db2ff">
<img alt="Quickshell" src="https://img.shields.io/badge/Quickshell-081217?style=for-the-badge&logo=qt&logoColor=ff7166">
<img alt="Waybar" src="https://img.shields.io/badge/Waybar-081217?style=for-the-badge&logo=wayland&logoColor=ff7166">
<img alt="Rofi" src="https://img.shields.io/badge/Rofi-081217?style=for-the-badge&logo=gnometerminal&logoColor=0db2ff">

</div>

<br>

**YOLO** (Your Own Linux Overhaul) is a wallpaper-driven Hyprland desktop for Arch. Pick a wallpaper, and the bar, launcher, terminal, notifications, lock screen, login screen, GTK/Qt apps and even Firefox all recolor to match.

[Explore the interactive YOLO showcase](https://yolo-desktop.pages.dev/)

<br>


https://github.com/user-attachments/assets/81f0d5b1-7e16-4084-aa30-e7387671ffcb

<br>

<a id="installation"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=INSTALLATION&repeat=false" alt="INSTALLATION" />
---

For now, YOLO targets an **x86-64 Arch Linux** install with a working internet connection, a normal user with `sudo`, and `python`. Other distros are not supported yet, and the installer refuses to run without `/etc/arch-release`.


> [!CAUTION]
> The installer upgrades your system with pacman, switches your display manager to **SDDM** (effective next boot), installs sudo rules for the greeter theme, and builds SwayOSD and Circle Search from source. Your previous display manager and boot target are recorded in `/var/backups/yolo/RUN/service-state.txt` so you can roll back.


> [!WARNING]
> The `hw-zenbook` tier is for the matching ASUS Zenbook (UX3405CA - ultra 9 285h) only (display scaling, stylus, NumberPad, power limits). Do not run it unless you have matching hardware. Or you could modify it to work with your configuration (only if you know what your doing).

```shell
sudo pacman -S --needed git base-devel
git clone https://github.com/Bumblebee-3/YOLO.git ~/YOLO
cd ~/YOLO
./install.sh --dry-run   # preview, changes nothing
./install.sh             # install core; append any optional tiers
```

For a stable installation, choose a published version from [GitHub Releases](https://github.com/Bumblebee-3/YOLO/releases) and check out its tag with `git switch --detach vMAJOR.MINOR.PATCH` before running the installer. Replace the placeholder with the version you chose.

By default, locally modified managed configs are preserved. Use `./install.sh --force` to overwrite them; replaced files are backed up first.

Reboot, then pick **YOLO (Hyprland)** in SDDM.

> [!TIP]
> Want extras? Tiers stack: `./install.sh touch extra dev magicPods`
>
> | Tier | Adds |
> |---|---|
> | `core` | Always on. Desktop, greeter, widgets, wallpapers, recording tools, Hyprspace overview (three-finger touchpad swipe up or Super + Tab), Memoria clipboard (Super + V) |
> | `touch` | Hyprgrass gestures and the desktop on-screen keyboard |
> | `hw-zenbook` | Zenbook-only profile (Do not use unless you have ux3405CA spec ultra 9 285H, Has specialised power modes for this system, that could potentially break your laptop.) |
> | `extra` | KDE Connect, scrcpy, Android tools |
> | `magicPods` | MagicPodsCore backend, AirPods battery and ANC controls in Control Center, and a separate headphone settings UI |
> | `lower-ram-usage` | Removes QuickShell widgets from home screen; reduces ram usage by about 400-500mb. |

<details>
<summary><b>Optional tier details</b></summary>

Install headphone support with `./install.sh magicPods` (or add `magicPods` to your existing tier list). Pair headphones in Bluetooth settings; the Control Center then shows battery and individual buttons for supported ANC modes, and its settings button opens the full MagicPods UI. On supported AirPods, stem defaults are play/pause on either bud, previous/next on left/right double-press, and ANC cycling on long-press. Configure each bud and press in the Stem Press Actions section; triple-press defaults to no action.

Use `./install.sh lower-ram-usage` on a desktop or add it to your existing tiers. Reinstall without `lower-ram-usage` (for example, `./install.sh -r core touch`) to restore the widgets. The change takes effect at the next login. With `touch` enabled, the on-screen keyboard remains available from Waybar. Screen recording and touchscreen gestures still work. The SDDM login keyboard is separate from the QuickShell desktop keyboard and remains available at login.

</details>

> [!NOTE]
> Want to see exactly what lands where first? `./install.sh --stage "$PWD/local/preview"` writes a full copy into `local/preview/` without touching your system.


<a id="features"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=FEATURES&repeat=false" alt="FEATURES" />
---

<div align="center">
<table>
<tr>
<td align="center" width="33%">
<b>Wallpaper colors</b><br><br>
One palette extracted from the wallpaper feeds ~12 apps. Change the image, everything follows.
</td>
<td align="center" width="33%">
<b>AirPods support</b><br><br>
Battery and supported ANC controls in Control Center, configurable stem actions, and a dedicated MagicPods settings UI.
</td>
<td align="center" width="33%">
<b>Touch ready</b><br><br>
On-screen keyboard, Hyprgrass gestures, bottom-swipe overview, hold-to-confirm power menu.
</td>
</tr>
<tr>
<td align="center">
<b>Tahoe-style login</b><br><br>
Custom SDDM greeter with animated wallpaper, battery, session picker and a virtual keyboard.
</td>
<td align="center">
<b>Screen recorder</b><br><br>
Region capture with mic or system audio, pause/resume, a REC overlay, and one-click GIF export.
</td>
<td align="center">
<b>Keybinding editor</b><br><br>
Remap anything from a GUI. Your changes live outside the repo, so updates never clobber them.
</td>
</tr>
<tr>
<td align="center">
<b>Safe installer</b><br><br>
Dry-run, staging, per-file backups, restore mode. Nothing is replaced without a copy.
</td>
<td align="center">
<b>Live widgets</b><br><br>
QuickShell clock, System Core stats, Now Playing and a cava visualizer, all palette-aware.
</td>
<td align="center">
<b>Update notifier</b><br><br>
Checks for published stable releases every six hours and lets you read the release notes in Kitty before installing.
</td>
</tr>
</table>
</div>

<a id="wallpapers"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=WALLPAPERS&repeat=false" alt="WALLPAPERS" />
---

Press `Super + W` to open the picker. Static images live in `~/.config/yolo/wallpapers/oledwall` and animated GIFs in `~/.config/yolo/wallpapers/animwall`. To bring over a personal collection from an older installation, copy its files into the matching folder. Keep any adjacent `.dynsky` directories with their wallpapers.

Picking one regenerates the palette and re-themes Waybar, Rofi, SwayNC, Kitty, btop, Fastfetch, GTK 3/4, Qt 5/6, KDE, Hyprland borders, Hyprlock, SDDM, and Firefox (when [pywalfox](https://github.com/Frewacom/pywalfox) is installed).

### Light and dark theme modes

YOLO defaults to dark mode. Persist a light or dark wallpaper-driven theme with:

```shell
~/.local/bin/yolo-theme light
~/.local/bin/yolo-theme dark
~/.local/bin/yolo-theme toggle
~/.local/bin/yolo-theme status
```

You can also toggle the theme from the Control Center.

### Palette from a single image

<div align="center">

[![accent](https://placehold.co/130x30/86b0eb/081217?text=accent&font=Oswald)](#wallpapers)
[![accent2](https://placehold.co/130x30/4e87d9/f2f4f6?text=accent2&font=Oswald)](#wallpapers)
[![highlight](https://placehold.co/130x30/d9bfa8/081217?text=highlight&font=Oswald)](#wallpapers)
[![warn](https://placehold.co/130x30/7fbdfb/081217?text=warn&font=Oswald)](#wallpapers)
[![fg](https://placehold.co/130x30/f2f4f6/081217?text=fg&font=Oswald)](#wallpapers)

</div>

<sub>Example from the default Outer Space wallpaper. Every wallpaper generates its own set.</sub>

<a id="styles"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=STYLES&repeat=false" alt="STYLES" />
---

<div align="center">

<img src="assets/images/desktop.png" alt="YOLO desktop" width="49%">
&nbsp;
<img src="assets/images/wallpaper.png" alt="Wallpaper picker" width="49%">

<sub><b>Desktop</b> &nbsp;&nbsp;·&nbsp;&nbsp; <b>Wallpaper picker</b></sub>

</div>


<div align="center">

<img src="assets/images/hyprlock.png" alt="Hyprlock screen" width="49%">
&nbsp;
<img src="assets/images/sddm.png" alt="SDDM login screen" width="49%">

<sub><b>Hyprlock</b> &nbsp;&nbsp;·&nbsp;&nbsp; <b>Login screen</b></sub>

</div>


<div align="center">

<img src="assets/images/app-picker.png" alt="Application picker" width="49%">
&nbsp;
<img src="assets/images/notif.png" alt="Notification center" width="49%">

<sub><b>Application picker</b> &nbsp;&nbsp;·&nbsp;&nbsp; <b>Notification center</b></sub>

</div>

<div align="center">

<img src="assets/images/overview.png" alt="Overview" width="49%">
&nbsp;
<img src="assets/images/control-center.png" alt="Control Center" width="49%">

<sub><b>Overview & BTOP</b> &nbsp;&nbsp;·&nbsp;&nbsp; <b>Control Center</b></sub>

</div>

<div align="center">

<img src="assets/images/powerOptions.png" alt="Power menu" width="49%">
&nbsp;
<img src="assets/images/memoria-fastfetch.png" alt="Memoria and Fastfetch" width="49%">

<sub><b>Power menu</b> &nbsp;&nbsp;·&nbsp;&nbsp; <b>Memoria &amp; system tools</b></sub>

</div>

### Default themes

<table>
<tr>
<td align="center" width="33%">
<a href="assets/images/1/README.md"><img src="assets/images/1/desktop.png" alt="Outer Space desktop" width="100%"></a>
<b>Outer Space</b><br>Dark
</td>
<td align="center" width="33%">
<a href="assets/images/2/README.md"><img src="assets/images/2/desktop.png" alt="Northern Lights desktop" width="100%"></a>
<b>Northern Lights</b><br>Dark
</td>
<td align="center" width="33%">
<a href="assets/images/3/README.md"><img src="assets/images/3/desktop.png" alt="Molten Lava desktop" width="100%"></a>
<b>Molten Lava</b><br>Light
</td>
</tr>
<tr>
<td align="center" width="33%">
<a href="assets/images/4/README.md"><img src="assets/images/4/desktop.png" alt="Smoke-Silhouette desktop" width="100%"></a>
<b>Smoke-Silhouette</b><br>Light
</td>
<td align="center" width="33%">
<a href="assets/images/5/README.md"><img src="assets/images/5/desktop.png" alt="Starry-Silhouette desktop" width="100%"></a>
<b>Starry-Silhouette</b><br>Dark
</td>
<td align="center" width="33%">
<a href="assets/images/6/README.md"><img src="assets/images/6/desktop.png" alt="Eclipse desktop" width="100%"></a>
<b>Eclipse</b><br>Dark
</td>
</tr>
</table>

#### You can use any wallpaper of your choice (including your own) with any mode (light/dark). Animated wallpapers work too.

<a id="keybindings"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=KEYBINDINGS&repeat=false" alt="KEYBINDINGS" />
---

Press `Super + Shift + K` any time to open the keybindings editor. It also opens automatically on your first login.

<div align="center">

| Keys | Action | Keys | Action |
|:---|:---|:---|:---|
| <kbd>Super</kbd> + <kbd>Q</kbd> | Terminal | <kbd>Super</kbd> + <kbd>W</kbd> | Wallpaper picker |
| <kbd>Super</kbd> + <kbd>A</kbd> | App launcher | <kbd>Super</kbd> + <kbd>L</kbd> | Lock screen |
| <kbd>Super</kbd> + <kbd>E</kbd> | File manager | <kbd>Super</kbd> + <kbd>C</kbd> | Close window |
| <kbd>Super</kbd> + <kbd>F</kbd> | Browser | <kbd>Super</kbd> + <kbd>U</kbd> | Toggle floating |
| <kbd>Super</kbd> + <kbd>V</kbd> | Clipboard history | <kbd>Super</kbd> + <kbd>J</kbd> | Switch tiling layout |
| <kbd>Super</kbd> + <kbd>.</kbd> | Emoji picker | <kbd>Super</kbd> + <kbd>1</kbd>..<kbd>0</kbd> | Workspaces |
| <kbd>Print</kbd> | Region screenshot | <kbd>Super</kbd> + <kbd>S</kbd> | Special workspace |
| <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>Esc</kbd> | Task manager | <kbd>Super</kbd> + <kbd>M</kbd> | Exit Hyprland |

</div>
Screen recording starts unassigned. Bind `record`, `record-mic`, `record-system` and `record-pause` in the editor.




### Touch gestures

Install the `touch` tier (`./install.sh touch`) to enable Hyprgrass touchscreen gestures and the on-screen keyboard.

| Touchscreen gesture | Action |
|:---|:---|
| 3-finger tap | Toggle floating for the active window |
| 3-finger horizontal swipe | Switch workspaces, following the swipe |
| 3-finger pinch in or out | Toggle fullscreen |
| 4-finger tap | Select a screenshot region and copy it to the clipboard |
| 4-finger swipe left/right | Move the active window to the next/previous workspace |
| 4-finger swipe down | Close the active window |
| 4-finger hold | Pause/resume screen recording |
| 5-finger tap | Start/stop screen recording |
| 5-finger hold | Start/stop screen recording with microphone audio |
| 1-finger hold and drag | Move a window |
| 2-finger hold and drag | Resize a window |
| Swipe up/down from the bottom edge | Open/close the workspace overview |
| Swipe down/up from the top edge | Open/close the Control Center |




<a id="updating"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=UPDATING&repeat=false" alt="UPDATING" />
---

YOLO checks the latest published stable [GitHub Release](https://github.com/Bumblebee-3/YOLO/releases) two minutes after the desktop starts its timer, then every six hours. Choose **Review release** to see the version, publication date, and notes in Kitty. Confirm there to run the full installer for that release with your registered tiers and any personal overrides in `local/home/`. Release installs use a temporary checkout, so you can keep your regular checkout on `main` or a development branch.

| Command | What it shows or does |
|---|---|
| `~/.local/bin/yolo-update status` | Show the installed version or development revision and registered tiers. |
| `~/.local/bin/yolo-update check` | Check for a newer release and show the desktop notification. |
| `~/.local/bin/yolo-update notes` | Read the latest published release notes in the terminal. |
| `~/.local/bin/yolo-update review` | Review and optionally install the latest release from the terminal. |

If your installation predates release-based updates, install this updater once from a checkout that includes it using `./install.sh -r` with your existing tiers. Until you install a tagged release, `status` shows the development revision. The first release you install must contain the installed revision.


> [!IMPORTANT]
> `--force` overwrites locally modified configs listed in `manifest.psv`. Every replaced file is backed up first to `~/.config/cfg_backups/RUN/` (user) or `/var/backups/yolo/RUN/` (system). Put permanent personal tweaks in `local/home/`, which wins on restore and is git-ignored.

<details>
<summary><b>Recovering a replaced file</b></summary>

```shell
cp -a --remove-destination \
  ~/.config/cfg_backups/RUN/.config/kitty/kitty.conf \
  ~/.config/kitty/kitty.conf
```

Replace `RUN` with the ID the installer printed. For a broken login screen, switch to a TTY, read `service-state.txt`, disable SDDM and re-enable your previous manager.

</details>


<a id="contributing"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=CONTRIBUTING&repeat=false" alt="CONTRIBUTING" />
---

PRs and issues are welcome, whether it is code, testing on different hardware, or docs.


## Contributors

<a href="https://github.com/Bumblebee-3/YOLO/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=Bumblebee-3/YOLO&idk" />
</a>

## Assets and license

<br>
<a id="credits"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=CREDITS&repeat=false" alt="CREDITS" />

YOLO is glued together from a lot of excellent projects.

- [Hyprland](https://github.com/hyprwm/Hyprland), Hyprlock, hyprpm
- [HyDE](https://github.com/hyde-project/hyde), aur update script + inspiration
- [Hyprgrass](https://github.com/horriblename/hyprgrass) (Bumblebee-3 fork) and [Hyprspace](https://github.com/KZDKM/Hyprspace) (KZDKM)
- [SwayOSD](https://github.com/ErikReider/SwayOSD) by Erik Reider (Bumblebee-3 fork, vendored)
- [sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme) by Keyitdev, built on [Sugar Dark](https://github.com/MarianArlt/sddm-sugar-dark) by MarianArlt
- [Quickshell](https://quickshell.org), [Waybar](https://github.com/Alexays/Waybar), [Rofi](https://github.com/davatorium/rofi), [rofimoji](https://github.com/fdw/rofimoji), [SwayNC](https://github.com/ErikReider/SwayNotificationCenter), [awww](https://codeberg.org/LGFae/awww), [Kitty](https://github.com/kovidgoyal/kitty), [cava](https://github.com/karlstav/cava)
- [Memoria](https://github.com/Bumblebee-3/memoria) clipboard manager (Bumblebee-3)

<br>
<a id="wallpaper-credits"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=WALLPAPER%20CREDITS&repeat=false" alt="WALLPAPER CREDITS" />

A huge thanks to the photographers and creators whose work helps bring YOLO's desktop to life.

The following wallpapers are sourced from [Unsplash](https://unsplash.com) and made available under the [Unsplash License](https://unsplash.com/license).

| Filename | Wallpaper | Creator | Source |
|:---|:---|:---|:---|
| `eclipse.jpg` | Solar Eclipse | Bryan Goff | [Unsplash](https://unsplash.com/photos/we1ky8_ZTHg) |
| `smoke-silhouette.jpg` | Silhouette with Smoke | Aziz Acharki | [Unsplash](https://unsplash.com/photos/7nsqPSnYCoY) |
| `northern-lights.jpg` | Northern Lights | Jonatan Pie | [Unsplash](https://unsplash.com/photos/3l3RwQdHRHg) |
| `outer-space.jpg` | Outer Space | NASA | [Unsplash](https://unsplash.com/photos/Q1p7bh3SHj8) |
| `starry-silhouette.jpg` | Silhouette Under the Stars | Greg Rakozy | [Unsplash](https://unsplash.com/photos/oMpAz-DN-9I) |
| `molten-lava.jpg` | Molten Lava - Kalapana | Buzz Andersen | [Unsplash](https://unsplash.com/photos/E4944K_4SvI) |

These wallpapers remain the work of their respective creators and are distributed under the Unsplash License, independently of YOLO's GPL-3.0-or-later software license.

<br>
<a id="license"></a>
<img src="https://readme-typing-svg.demolab.com?font=Fredoka&size=32&pause=1000&color=0DB2FF&vCenter=true&width=435&height=36&duration=1&lines=LICENSE&repeat=false" alt="LICENSE" />

YOLO (Your Own Linux Overhaul) is licensed under the GNU General Public License v3.0 (GPL-3.0).

Copyright (C) 2026 Bumblebee-3

This project is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License, version 3, or (at your option) any later version.

See the [LICENSE](LICENSE) file for the full license text.
