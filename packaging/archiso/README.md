# Nexaris live ISO profile

The GitHub Actions ISO workflow starts from Archiso's official `releng`
profile, adds the packages in `packages.x86_64`, builds the Nexaris Qt shell,
and overlays the live-session customization in `airootfs/root`.

The live image boots into a temporary Nexaris-branded Wayland session. KWin
remains the compositor/window manager, while the Nexaris shell replaces
Plasma's visible desktop panel.

## Installing to a disk

The ISO includes an **Install Nexaris** application. It launches Arch Linux's
guided `archinstall` workflow with the Nexaris desktop package set prefilled.
The user must choose the target disk, review the partition plan, configure an
account, and confirm the installation. The installer does not select or erase
a disk automatically.

After Archinstall deploys the base system, a post-install command copies the
Nexaris shell into the installed system, configures the Nexaris SDDM session,
and enables NetworkManager, Bluetooth, power-profiles-daemon, and SDDM.

The installer is an early guided/TUI installer, not a custom graphical
partition manager. Back up the target disk first and verify the selected disk
model and capacity before confirming. If the intended disk is not listed,
cancel rather than selecting another disk.

The live account has temporary passwordless sudo access so the installer can
run from the desktop. This rule exists only in the live ISO; Archinstall
creates the installed user's normal credentials.

The image also includes Firefox, the expanded Files device browser, and the
remote-update command with a daily read-only update-check timer. System
upgrades still require a deliberate administrator-authorized command.
Nexaris application release installation is not yet automated; see
`docs/REMOTE_UPDATES.md`.

Builds are published as GitHub Actions artifacts. Tag a release as `vX.Y.Z`
to also attach the ISO to a GitHub Release.
