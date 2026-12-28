# Nexaris

**A new standard of computing.**

Nexaris is a premium hybrid Linux operating system focused on thoughtful design, dependable system integration, and a cohesive desktop experience. It combines the Linux ecosystem with a purpose-built Qt/QML desktop shell and first-party applications.

 > **Status:** Alpha 0.4 foundations — the shell includes initial Files, Settings, Calculator, and Gallery apps, plus a C++ Linux system bridge for live CPU/memory/storage metrics and read-only discovery of system integrations. These are early slices, not completed subsystems.

## Product goals

1. A polished desktop with launcher, taskbar, Quick Center, widgets, workspaces, and proper window management.
2. **Nexaris Files:** tabs, split view, search, previews, bookmarks, and safe file operations.
3. **Nexaris Control Center:** display, audio, network, Bluetooth, power, accounts, accessibility, and privacy settings.
4. **Performance Engine:** resource monitoring, startup management, reversible power profiles, and safe cleanup.
5. **App Store:** Flatpak and native package discovery, installation, updates, and removal with clear source information.
6. **Gaming:** Steam/Proton discovery, optional Gamescope, controller configuration, and per-game settings.
7. **Security:** least privilege, application permissions, firewall integration, trusted updates, and encryption options.
8. **Recovery:** snapshots, backups, restore workflows, recovery media, and boot repair.

## No AI — by design

Nexaris will not ship an AI assistant, chatbot, agent, AI search, AI troubleshooting, local model, cloud model, AI API integration, or background AI service. Doge AI remains a separate project and is not part of Nexaris.

## Architecture

| Layer | Technology | Responsibility |
|---|---|---|
| Platform | Arch Linux (initial target) | Kernel, drivers, packages, base services |
| Session/compositor | Wayland + KWin | Windows, compositing, workspaces, displays |
| Desktop shell | Qt 6 / QML | Desktop, taskbar, launcher, Quick Center |
| Applications | Qt 6 / C++ | Files, settings, performance, app store |
| Integration | C++ / D-Bus | Adapters to established Linux services |
| Build | CMake | Reproducible project builds |

Nexaris does not replace the Linux kernel or reinvent hardware support. It uses established platform components and adds a distinct desktop and application experience.

## Repository layout

- `shell/` — Qt/QML desktop shell
- `applications/` — first-party desktop applications
- `services/` — system integration adapters
- `assets/` — icons, wallpapers, and visual resources
- `docs/FEATURES.md` — full product feature contract
- `docs/IMPLEMENTATION_PLAN.md` — phased delivery plan
- `docs/IMPLEMENTATION_STATUS.md` — what is implemented versus still outstanding
- `docs/ARCHITECTURE.md` — system boundaries and architecture

## Build the desktop prototype

Requirements:
- Qt 6.4+ with Quick and Quick Controls
- CMake 3.21+
- C++17 compiler

```bash
cmake -S . -B build
cmake --build build
./build/nexaris-shell
```

The current shell remains a prototype. Nexaris Files has a FolderListModel browser with filename filtering, shortcuts to common folders, folder creation, and sibling rename; Settings has initial appearance/accessibility/about sections; Calculator supports basic arithmetic; and Gallery browses image files in Pictures. The C++ SystemBridge reports live CPU, memory, and home-volume storage metrics, a read-only top-process list, and common Linux integration states. Control Center and Quick Center can change supported Wi-Fi radio, Bluetooth power, and power profiles through installed Linux service clients. Control Center also exposes PipeWire default-output volume/mute and brightnessctl backlight controls when available. App Store lists installed Flatpaks and includes asynchronous search plus confirmed user-level install/update/remove operations against already-configured remotes. Performance identifies DRM graphics devices by PCI vendor/device IDs, while Gaming detects Steam/Gamescope/GameMode, lists installed Steam games, and checks Linux joystick device nodes. Security reports firewall status; Recovery reports Snapper snapshots when configured. Still outstanding are KWin-managed independent app windows, advanced Files workflows, display layout management, persistent settings, GPU utilization/thermal/network monitoring, startup management, native package support, full Steam/controller integration, firewall and Flatpak permission management, and backup/restore tooling. Recent CI runs exposed and helped fix a QML component-import issue; the latest backend/UI changes are undergoing another build, unit-test, and offscreen startup pass. No full runtime or hardware validation has passed yet. See docs/IMPLEMENTATION_STATUS.md for the current, honest feature breakdown.

## License

Nexaris is currently published under the MIT License. See [LICENSE](LICENSE).
