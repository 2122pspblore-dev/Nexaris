# Nexaris live ISO profile

The GitHub Actions ISO workflow starts from Archiso's official `releng`
profile, adds the packages in `packages.x86_64`, builds the Nexaris Qt shell,
and overlays the live-session customization in `airootfs/root`.

The live image boots into KDE Plasma on Wayland and autologs into the temporary
`nexaris` live account. The Nexaris shell starts automatically over the live
desktop. This is an experimental preview image, not an installer and not a
finished standalone desktop replacement.

The image includes the remote-update command and a daily read-only update-check
timer. System upgrades still require a deliberate terminal command and
administrator authorization. Nexaris application release installation is not
yet automated; see `docs/REMOTE_UPDATES.md`.

Builds are published as GitHub Actions artifacts. Tag a release as `vX.Y.Z`
to also attach the ISO to a GitHub Release.
