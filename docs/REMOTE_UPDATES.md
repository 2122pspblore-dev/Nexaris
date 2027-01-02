# Nexaris remote updates

## Arch Linux system updates

- Checks Arch repository updates using checkupdates from pacman-contrib
  without refreshing the live package database or causing a partial upgrade.
- Checks the GitHub Releases API for the latest Nexaris release.
- Applies a full Arch upgrade only after an explicit user command and
  administrator authorization via polkit.
- Provides an optional daily systemd timer that performs checks only.
- Never silently installs Arch updates or executes downloaded GitHub scripts.

Use nexaris-update check to check for updates and
nexaris-update system to start a full Arch package upgrade after
administrator approval.

## Nexaris manual shell update

The Nexaris manual update package workflow builds an x86_64 shell update
archive from the current source. The archive contains the compiled
nexaris-shell, the Nexaris session launcher, a checksum manifest, and an
installer with backup/rollback behavior.

On a persistent Nexaris system:

1. Download the .tar.gz file and its matching .sha256 checksum.
2. Verify it with sha256sum -c <archive>.sha256.
3. Extract it with tar -xzf <archive>.
4. Run sudo ./install.sh from the extracted directory.
5. Log out and back in, or reboot.

The installer requires /etc/nexaris-release to contain ID=nexaris. It
refuses to install on ordinary Arch Linux or other distributions. It backs up
existing shell binaries before replacement and rolls them back if an install
step fails.

This package updates the Nexaris shell and session launcher only. It does not
replace the Arch Linux system update process. A live USB/RAM session is
ephemeral, so manually applied changes disappear on reboot.

Push builds are stored as GitHub Actions artifacts for 90 days. Builds from
version tags are also attached to GitHub Releases with a detached SHA-256 file.

## Security and current limitations

SHA-256 checks detect accidental corruption and mismatched downloads, but this
preview package is not yet signed with a Nexaris release key. GitHub Release
assets are publicly downloadable; the installer enforces the Nexaris OS check
but does not make the download itself private. Cryptographic package signing
and trusted key enrollment are still future work.
