# Nexaris

**A new standard of computing.**

Nexaris is a premium hybrid Linux operating system focused on thoughtful design, dependable system integration, and a cohesive desktop experience. It combines the Linux ecosystem with a purpose-built Qt/QML desktop shell and first-party applications.

 > **Status:** Alpha 0.3 development — the shell prototype now includes an initial local Files browser. The broader feature set below is the product scope, not a claim that every subsystem is already implemented.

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
- `docs/ARCHITECTURE.md` — system boundaries and architecture

## Build the desktop prototype

Requirements:
- Qt 6.5+ with Quick and Quick Controls
- CMake 3.21+
- C++17 compiler

```bash
cmake -S . -B build
cmake --build build
./build/nexaris-shell
```

The current shell remains a prototype. Nexaris Files has an initial FolderListModel-based local directory browser; Settings has initial appearance/accessibility/about sections; Calculator supports basic arithmetic; and Gallery browses image files in the Pictures folder. Settings choices are currently session-local previews, not persistent system settings. Quick Center toggles/sliders remain demo state, most app entries are placeholders, and hardware controls are not connected to real system services. App Store, gaming integrations, security services, and recovery workflows are not implemented yet. See the implementation plan for the work required to turn each product area into a tested system feature.

## License

Nexaris is currently published under the MIT License. See [LICENSE](LICENSE).
