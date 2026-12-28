# Nexaris Feature Specification

**Scope:** all nine product areas except the AI area. Nexaris is intentionally an AI-free operating system. Doge AI remains a separate project and is not bundled, integrated, advertised, or started by Nexaris.

This document defines the product contract. A feature is not considered implemented until it is connected to real system APIs, tested, and documented. A QML control or demonstration screen alone does not count as a working system feature.

## 1. Desktop experience

- Desktop icons, wallpaper, taskbar, application launcher, system tray, notifications, and widgets.
- KWin remains the Wayland compositor and window manager.
- Window snapping, tiling, keyboard navigation, focus handling, multi-monitor support, and virtual desktops.
- Consistent keyboard shortcuts, accessible focus states, scalable UI, and reduced-motion support.
- Customization for wallpaper, accent, theme, taskbar layout, and panel placement.

## 2. Nexaris Files

A first-party file manager with:
- Tabbed browsing and split-pane view.
- Places, bookmarks, recent files, and trash.
- Search by filename and supported metadata.
- File previews where safe and practical.
- Copy, move, rename, delete, batch operations, and progress/cancel UI.
- Archive browsing and extraction through trusted system utilities.
- Storage usage visualization and removable-drive handling.
- Clear permission errors; never silently elevate privileges.

## 3. Nexaris Control Center

One settings hub for:
- Display, resolution, refresh rate, scaling, night light, and multiple displays.
- Audio devices, volume, input, and output selection.
- Network and Wi-Fi, Bluetooth, power, keyboard, mouse, and accessibility.
- User accounts, session, startup apps, notifications, and privacy.
- Hardware overview and system update status.
- Settings search and links to advanced system tools.

Hardware actions must use supported Linux services/APIs and report errors. Do not fake success with local-only toggle state.

## 4. Nexaris Performance Engine

- Read-only resource dashboard for CPU, memory, storage, GPU (when supported), thermals (when supported), and network.
- Startup application manager and per-process resource view.
- Optional power profiles using platform-supported power management.
- Game Mode that changes only documented, reversible settings.
- Per-application launch profiles and user-controlled background app preferences.
- Storage cleanup limited to known safe caches and temporary data, with preview and confirmation.
- No arbitrary process killing, registry-style cleaners, or claims of guaranteed FPS gains.

## 5. Nexaris App Store

- Discover and install Flatpak applications and supported native packages.
- Search, categories, details, screenshots, publisher identity, permissions, and update status.
- Separate trusted repositories from third-party sources and clearly disclose source.
- Update, uninstall, and supported rollback workflows.
- Never run unreviewed install scripts from app listings.
- Native package operations must go through the system package manager rather than bypassing it.

## 6. Nexaris Gaming

- Steam discovery/integration and documented Proton compatibility information.
- Optional Gamescope support where available.
- Game library shortcuts, controller settings, and per-game launch options.
- Optional performance overlay with user-visible metrics.
- Game Mode with reversible power/desktop settings.
- Explain that compatibility varies by title, anti-cheat, driver, and hardware; do not promise universal Windows-game support.

## 7. Security and privacy

- Linux account and permission model; least privilege by default.
- Firewall status and configuration through supported system services.
- Flatpak permission visibility and management.
- Secure update workflow, signed packages/repositories, and clear update provenance.
- Optional full-disk/home encryption during installation where supported.
- Secure Boot compatibility where the boot chain supports it.
- Privacy controls for devices, notifications, and application access.
- No bundled telemetry by default; any optional diagnostics must be disclosed and consent-based.

## 8. Recovery, backup, and reliability

- Installer-supported recovery environment.
- Snapshot integration using a supported filesystem/snapshot tool where configured.
- Pre-update snapshots when the filesystem and storage layout support them.
- User-selected backup destinations and scheduled backups.
- Restore preview, integrity checks, and clear warnings about what will be overwritten.
- Boot repair guidance and recovery media creation.
- Failed-update recovery procedures and documented rollback limits.

## 9. AI exclusion

Nexaris will not include:
- An AI assistant, chatbot, agent, or AI search.
- AI-powered troubleshooting or file analysis.
- Bundled local or cloud AI models.
- Background AI processes, telemetry, or AI API calls.
- AI integrations in the shell, settings, Files, App Store, or system services.

Doge AI is a separate project and is not a Nexaris dependency.

## Definition of done

Each subsystem must have:
1. A documented interface and dependency boundary.
2. Real system integration rather than mock state.
3. Error handling and permission checks.
4. Unit/integration tests appropriate to its scope.
5. Accessibility and keyboard support for user-facing UI.
6. Documentation of supported hardware/platforms and known limitations.
7. A build and runtime test on a clean supported environment.
