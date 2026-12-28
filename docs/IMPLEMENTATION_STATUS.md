# Nexaris implementation status

Last updated: 2026-12-28

This file distinguishes working implementation slices from product goals and mockups. A screen being present does not mean the full subsystem is complete.

| Product area | Current implementation | Still required |
|---|---|---|
| Desktop | Existing Qt/QML desktop prototype with launcher, taskbar, Quick Center, and one app surface | KWin-managed independent windows, real desktop entries, notifications, workspaces, snapping, multi-monitor, accessibility validation |
| Files | FolderListModel browser, filename filtering, Home/Downloads/Documents/Pictures shortcuts, default-app opening, safe single-level folder creation, and sibling rename with validation | Tabs, split view, persistent bookmarks, trash, archives, previews, removable storage, and device testing |
| Control Center | Wi-Fi radio, Bluetooth power, power profiles, default PipeWire output volume/mute, and brightnessctl backlight controls through fixed user-level commands; unavailable tools disable controls | Audio device selection, display layout, persistent settings, service-state notifications, polkit permission integration and hardware/session testing |
| Performance | Live CPU, memory, home-volume storage metrics, read-only top-process list, and PCI vendor/device identification for DRM graphics devices | GPU utilization/temperature where supported, network metrics, startup manager, safe cleanup, reversible Game Mode and hardware testing |
| App Store | Installed Flatpak inventory plus asynchronous search and user-level install/update/remove actions for validated application IDs; destructive or download actions require confirmation | Publisher and permission details, native package-manager integration, rollback, richer catalog presentation and device testing |
| Gaming | Detection of Steam, Gamescope, and GameMode; read-only discovery of installed Steam games and Linux joystick device nodes | Proton metadata, controller configuration, per-game profiles, overlay and device testing |
| Security | Read-only UFW/firewalld status and Flatpak tool detection | Firewall configuration, Flatpak permission management, secure update provenance, encryption and Secure Boot installer work |
| Recovery | Read-only Snapper snapshot listing when installed/configured | Backup jobs, integrity checks, restore preview and execution, recovery media, boot repair |
| AI | Explicitly excluded | Must remain excluded |

## Current implementation notes

- services/system/SystemBridge.* reads Linux /proc metrics and filesystem capacity, and runs a small fixed allowlist of read-only status commands.
- The system bridge does not run as root and does not execute arbitrary user-provided commands.
- Control Center actions use a fixed allowlist of commands and validated power-profile values. They run as the logged-in user; unavailable tools disable the corresponding controls. A command failure is surfaced in the UI.
- App Store Flatpak operations run asynchronously through QProcess, use the logged-in user's Flatpak installation, validate application IDs, and never add a remote automatically. Install, update, and uninstall require an explicit confirmation in the UI. Only one Flatpak operation can run at a time.
- Files folder creation and rename operate on the selected user-accessible directory, reject path separators and traversal names, and rely on normal filesystem permissions. No privileged file operations or permanent delete action are exposed.
- System feature views are accessed from the launcher: Control Center, Performance, App Store, Gaming, Security, and Recovery. Gaming reads Steam library paths and installed app manifests without modifying the library.
- Settings choices remain local preview state; they are not persisted to desktop services.
- Quick Center now reads and controls Wi-Fi, Bluetooth power, and supported power profiles through the same system bridge. Control Center additionally exposes PipeWire default-output volume/mute and brightnessctl backlight controls; they are disabled if their utilities or readable device state are unavailable.\n- Performance can identify DRM graphics devices by PCI vendor/device IDs; Gaming can list joystick nodes under `/dev/input`. These are hardware-presence diagnostics, not GPU telemetry or complete controller configuration.\n- The shell app window explicitly imports the application component directories so nested QML components resolve in the runtime module.
- Qt 6.4.2 Linux CI has successfully compiled the shell and QML sources in prior commits. The offscreen startup test exposed a QML resource URL problem; a resource-path diagnostic and correction are in progress. No clean end-to-end runtime/device test has passed yet; do not treat this status as release certification.
