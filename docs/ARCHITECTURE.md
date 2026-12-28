# Nexaris Alpha 0.1 Architecture

## Desktop prototype

The initial shell is a Qt 6 Quick application. QML owns visual composition and interaction; C++ provides the application entry point and will host platform integration as it is introduced.

## Hybrid boundary

- **KWin** remains responsible for Wayland compositing and application window management.
- **Nexaris Shell** provides desktop UI: launcher, taskbar, desktop surface, Quick Center, and widgets.
- **Nexaris services** will expose system state and actions through well-defined D-Bus interfaces.
- **Linux / Arch** provides kernel, drivers, session infrastructure, and package management.

## Development stages

1. Build and validate the shell as a regular Qt application.
2. Replace prototype data with live desktop and application information.
3. Add D-Bus integrations for notifications, audio, network, power, and session actions.
4. Run the shell as part of a dedicated Wayland session.
5. Produce a reproducible installation image.

## Current limitations

The Alpha 0.1 UI is a visual and interaction foundation. Quick toggles and sliders are placeholders until connected to real system services. Application windows are prototype surfaces, not yet a complete application/window manager.
