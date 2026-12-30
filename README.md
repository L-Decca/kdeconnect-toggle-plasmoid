# KDE Connect Toggle Plasmoid (Plasma 6)

[![KDE Store](https://img.shields.io/badge/KDE%20Store-Plasma%206%20Applet-1D99F3?style=for-the-badge&logo=kde&logoColor=white)](https://www.opendesktop.org/p/2385859/)

Prevents `kdeconnectd` from auto-starting on login via XDG autostart and D-Bus activation, and adds a custom KDE Plasma 6 System Tray widget to start, monitor, and terminate KDE Connect on demand.

## Why This Exists
By default on KDE Plasma, KDE Connect runs continuously in the background—even if its XDG autostart entry is hidden—because Plasma's built-in System Tray widget wakes `kdeconnectd` via D-Bus activation at login. On untrusted or public Wi-Fi networks, keeping unnecessary local network listeners (`ports 1714–1764`) closed until explicitly needed reduces your attack surface.

## Features
* **Blocks Silent Auto-Start:** Uses user-level overrides (`~/.config/autostart` and `~/.local/share/dbus-1/services`) so system `pacman` updates never overwrite your configuration.
* **Live Visual Status:** Custom monochrome SVG tray icon glows **bright cyan (`#00FFFF`)** when `kdeconnectd` is active and dims when stopped (`pgrep` polling).
* **Sliding Toggle & Quick Controls:** Left-click opens a native Plasma popup with an On/Off switch and GUI launcher; right-click provides quick context menu actions.
* **One-Command Setup:** Includes an idempotent Bash script for fast deployment across Arch Linux / KDE Plasma 6 machines.

## Screenshots

| Active (ON) | Stopped (OFF) |
| :---: | :---: |
| <img width="380" alt="On_leftclick" src="https://github.com/user-attachments/assets/6908177f-f0b7-4b03-81a1-1ba5176691c5" /> | <img width="380" alt="Off_leftclick" src="https://github.com/user-attachments/assets/a0a1be0a-e76c-4b1f-9238-2386eb8d4f73" /> |


## Installation (Arch Linux / KDE Plasma 6)

1. Download `setup-kdeconnect-toggle.sh` from this repository.
2. Make it executable and run it:
   ```bash
   chmod +x setup-kdeconnect-toggle.sh
   ./setup-kdeconnect-toggle.sh
   ```
3. Right-click your **System Tray** arrow > **Configure System Tray** > **Entries**.
4. Set **KDE Connect Toggle** to **Always shown** (and optionally set the stock **KDE Connect** entry to **Disabled**).

## Reverting to Default Behavior
To undo the overrides and remove the widget:
```bash
rm -f ~/.config/autostart/org.kde.kdeconnect.daemon.desktop
rm -f ~/.local/share/dbus-1/services/org.kde.kdeconnect.service
rm -rf ~/.local/share/plasma/plasmoids/org.local.kdeconnect.toggle
systemctl --user restart plasma-plasmashell
```

## Disclaimer
Built for personal use on Arch Linux / KDE Plasma 6 and shared "as-is" under the GNU General Public License v3.0. Feel free to fork or adapt for your own setup.

## Other Distributions & Issues
This was built and tested on Arch Linux (KDE Plasma 6), though the XDG autostart and D-Bus overrides follow standard Linux desktop specifications and should work across most Plasma 6 distributions. If you run into quirks on another distro or want help adapting the setup script, feel free to open an issue—I'm happy to take a look on a best-effort basis when time permits.
