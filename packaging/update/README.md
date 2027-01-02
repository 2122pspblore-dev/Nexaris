# Nexaris manual update package

This package updates the Nexaris desktop shell on an existing Nexaris x86_64
system. It contains the compiled nexaris-shell executable and the
nexaris-start-shell session launcher.

## Install

1. Download the .tar.gz update package and its matching .sha256 file.
2. Verify the archive before extracting it:

   sha256sum -c Nexaris-Update-VERSION-x86_64.tar.gz.sha256

3. Extract the package:

   tar -xzf Nexaris-Update-VERSION-x86_64.tar.gz

4. Enter the extracted folder and run:

   sudo ./install.sh

5. Log out and back in, or reboot.

The installer verifies the payload checksums, requires the Nexaris marker file
(/etc/nexaris-release with ID=nexaris), backs up existing shell files, and
restores those backups if installation fails.

## Scope and limitations

- This updates the Nexaris shell and session launcher only.
- It does not upgrade the Arch Linux base system or third-party packages.
  Use nexaris-update system for the normal Arch full-system upgrade, after
  reviewing the package-manager prompts.
- A live USB/RAM session is ephemeral. Updates applied to a live session are
  lost after reboot; this package is intended for a persistent Nexaris system.
- GitHub Actions artifacts are temporary downloads. Tagged builds also publish
  the package and its SHA-256 file as GitHub Release assets.
- The GitHub asset itself is publicly downloadable. The installer prevents
  applying it to a non-Nexaris OS; it does not make the download private.
- SHA-256 verifies file integrity against the published checksum, but this
  preview does not yet provide detached cryptographic package signatures.
