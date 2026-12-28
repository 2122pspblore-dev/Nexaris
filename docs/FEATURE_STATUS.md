# Nexaris feature status

This status page separates features that have a working foundation from features that still rely on KDE/Wayland services or require further implementation.

## Desktop experience

- [x] Dark default palette in the Nexaris shell.
- [x] Existing Start menu, taskbar, Quick Center, and shell application host.
- [x] Native KDE hand-off panel for workspace and window-management settings.
- [ ] Dedicated KWin virtual-desktop API and overview integration.
- [ ] Nexaris-owned window snapping/tiling controls.
- [ ] Notification history and Do Not Disturb service.
- [ ] Clipboard history with opt-in storage, sensitive-content exclusions, and clear controls.
- [x] Screenshot Studio hand-off to Spectacle when installed.
- [x] Theme Manager hand-off to KDE appearance and wallpaper settings.
- [x] Display configuration hand-off to KDE display settings.
- [ ] Persistent Nexaris accent/theme preferences across sessions.

## System management

- [x] Existing read-only CPU, memory, storage, process, GPU, and controller reporting.
- [x] Existing Flatpak inventory/search and confirmed user-level install/update/remove.
- [x] Update Center entry point to the existing explicit update CLI.
- [x] NetworkManager, Bluetooth, power, display, and accessibility settings hand-offs.
- [x] Read-only disk inventory entry point.
- [x] Read-only firewall and Snapper status reports.
- [ ] Dedicated Device Manager with driver install/rollback.
- [ ] Dedicated NetworkManager and battery/power dashboards.
- [ ] Native task manager with controlled process termination.
- [ ] Backup scheduling, verification, restore, and recovery media.
- [ ] Authorized firewall policy editor with preview and rollback.

## Built-in tools

- [x] Terminal hand-off to Konsole.
- [x] Archive Manager hand-off to Ark.
- [x] System Information and System Monitor entry points.
- [x] Disk inventory and partition-manager hand-off.
- [x] Bluetooth device manager hand-off when installed.
- [x] Controller device-node inventory.
- [ ] Nexaris-native terminal, archive manager, disk manager, Bluetooth pairing, and controller mapping UIs.

## Compatibility

- [x] Runtime detection CLI.
- [x] Explicit Arch package installation for Wine, QEMU, DOSBox, ScummVM, and Waydroid.
- [x] Per-app Wine prefixes and local executable launch.
- [x] Compatibility Center entry point and runtime inventory.
- [ ] Proton/Steam per-game management.
- [ ] Box64/Box86/FEX integration tested on ARM64 devices.
- [ ] QEMU VM creation wizard, snapshots, and network configuration.
- [ ] Waydroid initialization and session integration.

## Safety and completion

Nexaris does not automatically change firewall rules, partition disks, restore backups, install drivers, or remove system packages from the new panels. Native hand-offs open the platform's existing tools when available.

A feature is marked complete only after its implementation, automated tests, ISO inclusion where appropriate, and documented VM or hardware testing. UI entry points and external-tool hand-offs are not equivalent to a fully native implementation.

No AI components are part of Nexaris.
