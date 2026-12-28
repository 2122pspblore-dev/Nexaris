# Nexaris implementation status

Last updated: 2026-12-28

This file distinguishes working implementation slices from product goals and mockups. A screen being present does not mean the full subsystem is complete.

| Product area | Current implementation | Still required |
|---|---|---|
| Desktop | Existing Qt/QML desktop prototype with launcher, taskbar, Quick Center, and one app surface | KWin-managed independent windows, real desktop entries, notifications, workspaces, snapping, multi-monitor, accessibility validation |
| Files | FolderListModel-based local folder browser and default-app opening | Tabs, split view, bookmarks, search, safe file operations, trash, archives, previews, removable storage |
| Control Center | Wi-Fi radio, Bluetooth power, and power-profile controls through fixed user-level NetworkManager, bluetoothctl, and powerprofilesctl commands; other service detection remains read-only | Audio device selection, brightness/display controls, persistent settings, service-state notifications, permissions and hardware/session testing |
| Performance | Live CPU usage, memory use, and home-volume storage metrics | Per-process/GPU/thermal/network metrics, startup manager, power profiles, safe cleanup, reversible Game Mode |
| App Store | Read-only installed Flatpak inventory | Catalog/search, publisher and permission details, install/update/remove flows, native package-manager integration, rollback |
| Gaming | Detection of Steam, Gamescope, and GameMode executables | Steam/library integration, Proton metadata, controller configuration, per-game profiles and overlay |
| Security | Read-only UFW/firewalld status and Flatpak tool detection | Firewall configuration, Flatpak permission management, secure update provenance, encryption and Secure Boot installer work |
| Recovery | Read-only Snapper snapshot listing when installed/configured | Backup jobs, integrity checks, restore preview and execution, recovery media, boot repair |
| AI | Explicitly excluded | Must remain excluded |

## Current implementation notes

- services/system/SystemBridge.* reads Linux /proc metrics and filesystem capacity, and runs a small fixed allowlist of read-only status commands.
- The system bridge does not run as root and does not execute arbitrary user-provided commands.
- Control Center actions use a fixed allowlist of commands and validated power-profile values. They run as the logged-in user; unavailable tools disable the corresponding controls. A command failure is surfaced in the UI.
- System feature views are accessed from the launcher: Control Center, Performance, App Store, Gaming, Security, and Recovery.
- Settings choices remain local preview state; they are not persisted to desktop services.
- Hardware-control toggles in Quick Center remain demonstration state.
- The code has been committed, but a clean Qt build and runtime test are still required. Do not treat this status as a release certification.
