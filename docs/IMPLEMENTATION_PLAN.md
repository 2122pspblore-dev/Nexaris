# Nexaris Implementation Plan

This plan includes the eight requested product areas. The AI area is deliberately excluded; Nexaris must remain AI-free.

## Platform decisions

- Arch Linux is the initial development target, not a promise of universal hardware support.
- KWin owns Wayland compositing, window lifecycle, workspaces, and window rules.
- Nexaris Shell owns the desktop surface, taskbar, launcher, Quick Center, and widgets.
- Qt 6/QML owns the user interface; C++ owns models and platform adapters.
- D-Bus is the preferred boundary for system services. Use existing desktop/system services instead of reimplementing them.
- Flatpak and native Arch packages are separate installation sources with explicit provenance.
- Keep privileged operations out of the shell process. Use established, narrowly scoped system services/polkit authorization where required.

## Delivery sequence

### Foundation — Alpha 0.3
- Split shell UI into independently testable components.
- Add a real application catalog using installed desktop-entry metadata.
- Replace the single demo window with KWin-managed application windows.
- Build Nexaris Files with safe user-level filesystem operations.
- Establish C++ model/service interfaces and automated tests.
- Add live clock and notification plumbing.

### System integration — Alpha 0.4
- Connect audio, network, Bluetooth, brightness, power, and notifications through existing Linux services.
- Add Control Center pages and clear permission/error states.
- Add multi-monitor, keyboard, accessibility, and session behavior.
- Document supported service dependencies.

### Platform tools — Alpha 0.5
- Resource dashboard and startup manager.
- User-controlled power profiles and reversible Game Mode.
- Storage usage and safe cache cleanup preview.
- App Store prototype backed by Flatpak and native package manager APIs.

### Gaming, security, and recovery — Alpha 0.6
- Steam/Proton discovery and optional Gamescope integration.
- Firewall and application-permission management interfaces.
- Installer encryption choices and Secure Boot compatibility testing.
- Snapshot/backup integration and recovery environment.

### Beta 1.0
- Reproducible installer image and upgrade path.
- Hardware compatibility matrix.
- Security review, accessibility pass, performance testing, and recovery drills.
- Release documentation and support policy.

## Release gates

No milestone is complete merely because a screen exists. Each feature must be wired to the real service, fail safely when unavailable, pass tests, and be verified on a clean VM. Hardware-dependent features must disclose unsupported devices instead of displaying fake status.

## Explicit non-goals

- No AI assistant, AI model, AI API, AI agent, AI search, or AI-powered system feature.
- No replacement kernel or custom compositor in the early releases.
- No unsafe "optimizer" that kills processes or modifies arbitrary system files.
- No claim that every Windows application or game is compatible.
