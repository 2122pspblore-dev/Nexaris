# Nexaris live ISO profile

The GitHub Actions ISO workflow starts from Archiso's official `releng`
profile, adds the packages in `packages.x86_64`, builds the Nexaris Qt shell,
and overlays the live-session customization in `airootfs/root`.

The live image autologs into a Nexaris-branded Wayland session. KWin remains the
compositor/window manager, while the Nexaris shell runs fullscreen and replaces
Plasma's visible desktop panel. The live image is an experimental preview, not
a finished standalone desktop replacement or a disk installer.

The image includes Firefox, an expanded Files device browser, and the remote-update command and a daily read-only update-check
timer. System upgrades still require a deliberate terminal command and
administrator authorization. Nexaris application release installation is not
yet automated; see `docs/REMOTE_UPDATES.md`.

Builds are published as GitHub Actions artifacts. Tag a release as `vX.Y.Z`
to also attach the ISO to a GitHub Release.
