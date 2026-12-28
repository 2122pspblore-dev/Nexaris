# Nexaris remote updates

The current update foundation uses Arch Linux's signed package repositories for
system updates. It deliberately performs **checks only** on the schedule; it
never installs updates in the background.

## Commands

- `nexaris-update check` checks repository updates with `checkupdates` from
  `pacman-contrib` and queries the GitHub Releases API for the latest Nexaris
  project release.
- `nexaris-update system` requests administrator approval through polkit and
  runs a complete `pacman -Syu` upgrade. Run it from a terminal so package
  prompts and errors remain visible.
- `nexaris-update release` opens the latest Nexaris release page.

The system update command uses the configured Arch repositories and their
package-signature verification. It does not download and execute arbitrary
scripts from GitHub. A published Nexaris release is currently informational:
automated installation of Nexaris application packages requires a signed
Nexaris package repository and trusted signing-key distribution, which are
not configured yet.

## Optional daily check

Install the service and timer under `/usr/lib/systemd/system/`, install the
script as `/usr/bin/nexaris-update`, then enable:

```sh
sudo systemctl enable --now nexaris-update-check.timer
```

The timer runs a read-only check daily. It does not install packages or require
administrator privileges.
