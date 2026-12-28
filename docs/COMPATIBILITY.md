# Nexaris feature implementation roadmap

This document distinguishes shipped foundations from integrations that still
need engineering and hardware testing.

## Compatibility subsystem

- [x] Runtime detection and host architecture reporting CLI.
- [x] Explicit, user-confirmed package installation for Wine, QEMU, DOSBox,
  ScummVM and Waydroid using configured Arch repositories.
- [x] Isolated per-application Wine prefix creation.
- [x] Launch a local Windows executable through Wine.
- [ ] Graphical Compatibility Center and per-app configuration.
- [ ] Proton/Steam integration and per-game settings.
- [ ] Box64/Box86/FEX packaging and tested ARM64 translation.
- [ ] QEMU VM creation wizard, virtual networking and snapshots.
- [ ] Waydroid initialization, session integration and app launcher.
- [ ] Flatpak/native package support, runtime versioning and safe removal.

Wine is a compatibility layer, not a Windows virtual machine. QEMU full-system
emulation is distinct from CPU translation. ARM translation depends on host
architecture, kernel features, graphics stack and compatible runtime builds.
No promise is made that every executable or operating system can run.

## Desktop and system roadmap

- [ ] Virtual desktops integrated with the active Wayland compositor.
- [ ] Window snapping and tiling integrated with KWin.
- [ ] Notification history, grouping and Do Not Disturb.
- [ ] Graphical Update Center backed by the existing update CLI.
- [ ] Device inventory and safe driver-status reporting.
- [ ] Persistent theme engine with dark/light and accent preferences.
- [ ] Multi-monitor layout, scale and refresh controls.
- [ ] Clipboard history with sensitive-content exclusions and clear controls.
- [ ] Screenshot and screen-recording studio.
- [ ] Network settings UI backed by NetworkManager.
- [ ] Battery and power policy UI backed by power-profiles-daemon.
- [ ] Task Manager with safe process inspection and explicit termination.
- [ ] Backup/restore workflow with verification and recovery documentation.
- [ ] Recovery environment and rollback testing.
- [ ] Firewall UI with preview, authorization and rollback.
- [ ] Accessibility controls, keyboard navigation and contrast options.

## Built-in applications roadmap

- [ ] Nexaris Terminal with safe profile management.
- [ ] Archive manager with path traversal protections.
- [ ] Enhanced file manager with search, mounts and permissions UX.
- [ ] Disk manager with explicit destructive-action confirmation.
- [ ] Bluetooth device manager with pairing UX.
- [ ] Game controller configuration and per-game profiles.
- [ ] System information and diagnostics dashboard.

## Completion criteria

A checkbox is marked complete only after code is merged, automated tests pass,
the feature is included in the ISO where appropriate, and a documented manual
test succeeds in a VM or supported hardware. A visible placeholder or a package
name in the image is not a completed feature.

All Nexaris features are local/system software. No AI components are included.
