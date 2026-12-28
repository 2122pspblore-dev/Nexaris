# Nexaris Architecture

## Product direction

Nexaris is a premium hybrid Linux operating system with a custom Qt 6/QML desktop shell and first-party desktop applications. The initial platform target is Arch Linux.

Nexaris is explicitly AI-free. Doge AI is a separate project and is not a dependency or bundled component.

## System boundaries

- **Linux / Arch:** kernel, drivers, users, filesystems, package management, and base services.
- **Wayland session / KWin:** compositing, application windows, focus, workspaces, display outputs, and window rules.
- **Nexaris Shell:** desktop surface, taskbar, launcher, Quick Center, widgets, and shell notifications UI.
- **Nexaris applications:** Files, Control Center, Performance, and App Store.
- **Platform adapters:** narrow C++ interfaces over existing D-Bus/system services.
- **System services:** NetworkManager, BlueZ, PipeWire/WirePlumber, UPower, power-profiles-daemon or tuned equivalents, notification service, polkit, and package-management tools as available.

## Privilege and safety model

The desktop shell and ordinary applications run as the logged-in user. They must not run as root. Privileged tasks are delegated to established system services and authorized through polkit or the platform's supported mechanism. Avoid custom privileged daemons unless an existing service cannot meet the requirement and the security boundary is reviewed.

## Application model

Use standard freedesktop desktop entries and application metadata for discovery and launching. Let KWin manage real top-level windows. The shell tracks app identity and window state through supported Wayland/KWin integration rather than pretending an in-shell rectangle is an operating-system window.

## Subsystems

See [FEATURES.md](FEATURES.md) for the complete feature contract and [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) for delivery milestones.

- Desktop: taskbar, launcher, workspaces, panels, notifications, accessibility.
- Files: user-level filesystem browsing and operations.
- Control Center: settings UI backed by real system services.
- Performance: resource observation and reversible user-selected profiles.
- App Store: Flatpak and native package-manager integration.
- Gaming: Steam/Proton/Gamescope discovery and optional tooling.
- Security: permissions, firewall, update provenance, encryption options.
- Recovery: snapshots, backup, restore, and boot repair.

## Build and validation

The current Qt shell is a prototype. Build and runtime behavior must be verified on a clean development environment before being described as working. Each subsystem should add tests and document optional dependencies and unsupported hardware.

## Non-goals

- No AI features or AI dependencies.
- No custom kernel or compositor in the initial releases.
