# Nexaris

**A new standard of computing.**

Nexaris is a next-generation hybrid Linux operating system focused on premium design, powerful functionality, and a seamless desktop experience. It pairs the maturity of the Linux ecosystem with a purpose-built Qt/QML desktop shell, thoughtful system integration, and a cohesive application experience.

> **Status:** Alpha 0.1 — desktop foundation in active development.

## Vision

Nexaris aims to feel familiar from the first boot while offering a distinctive, polished environment:

- A desktop with shortcuts, a bottom taskbar, and a familiar application launcher.
- A translucent Start Menu with favorites, recent apps, and application search.
- A floating Quick Center for connectivity, sound, brightness, and notifications.
- A cohesive suite of first-party applications.
- Linux compatibility and established system components underneath.

## Architecture

| Layer | Technology | Responsibility |
|---|---|---|
| Desktop shell | Qt 6 / QML | Desktop, taskbar, launcher, Quick Center |
| Shell services | C++ / D-Bus (planned) | System state, notifications, app integration |
| Window management | KWin | Wayland compositor and window management |
| Platform | Arch Linux (initial target) | Kernel, drivers, packages |

Nexaris is a hybrid project: it does not attempt to replace the Linux kernel or reinvent hardware support. It builds a distinct desktop and system experience on a proven foundation.

## Repository layout

- `shell/` — Qt/QML desktop shell
- `applications/` — first-party desktop applications
- `services/` — system integration services
- `assets/` — icons, wallpapers, and visual resources
- `docs/` — architecture and development notes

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

The first prototype is designed to run as a normal desktop application for development and testing. Integration as a Wayland desktop shell comes later, after the UI and interactions are stable.

## Roadmap

- [x] Establish project identity and hybrid architecture
- [x] Create the initial Qt/QML desktop foundation
- [ ] Add a functional application launcher and desktop shortcuts
- [ ] Add real application launching and taskbar tracking
- [ ] Integrate KWin/Wayland session behavior
- [ ] Build Files, Settings, and System Monitor
- [ ] Implement Quick Center system controls
- [ ] Produce a bootable Nexaris image

## Project principles

1. Make the interface coherent, not merely decorative.
2. Prefer working interactions over static mockups.
3. Keep the shell modular and maintainable.
4. Use established Linux infrastructure where it makes sense.
5. Test in a virtual machine before targeting physical hardware.

## License

Nexaris is currently published under the MIT License. See [LICENSE](LICENSE).
