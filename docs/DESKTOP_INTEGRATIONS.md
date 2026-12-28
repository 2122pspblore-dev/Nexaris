# Desktop integrations

Nexaris uses the existing KDE Plasma / KWin Wayland session as its system desktop foundation. This avoids reimplementing display, window, notification, and device services prematurely.

The Nexaris Productivity and System panels provide guarded hand-offs to platform tools:

| Area | Platform integration |
|---|---|
| Updates | `nexaris-update check` / explicit system update workflow |
| Displays | KDE display configuration |
| Windows and workspaces | KWin workspace and window behavior settings |
| Network | NetworkManager connection editor |
| Bluetooth | Blueman when installed; otherwise KDE settings |
| Power | KDE power management and power-profiles-daemon |
| Screenshots | Spectacle |
| Archives | Ark |
| Terminal | Konsole |
| System monitor | Plasma System Monitor |
| Disks | read-only lsblk inventory; KDE Partition Manager hand-off |
| Accessibility | KDE accessibility settings |
| Themes and wallpaper | KDE appearance and desktop settings |

Commands are launched from an explicit allowlist in SystemBridge. The shell does not interpolate arbitrary user-provided command strings into a shell. Missing tools produce an unavailable result.

## Not yet native

Virtual desktop state, window tiling, notification history, clipboard history, display layout editing, battery statistics, and device driver operations still belong to KWin/Plasma services or require dedicated D-Bus integrations. The current panels do not pretend to implement those services themselves.
