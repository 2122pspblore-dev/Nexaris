# Nexaris remote updates

## Implemented foundation

- Checks Arch repository updates using `checkupdates` from `pacman-contrib`
  without refreshing the live package database or causing a partial upgrade.
- Checks the GitHub Releases API for the latest Nexaris release.
- Applies a full Arch upgrade only after an explicit user command and
  administrator authorization via polkit.
- Provides an optional daily systemd timer that performs checks only.
- Never silently installs updates and never executes downloaded GitHub scripts.

## Current limitations

The Nexaris shell itself is not yet distributed as a signed Arch package from a
Nexaris package repository. GitHub release detection is informational until
signed package publication and trusted key enrollment are implemented. The
update command is currently terminal-based; a graphical Update Center is still
needed. The ISO build should install this foundation and enable the daily
read-only timer only after packaging and integration tests are in place.

See `packaging/arch/README.md` for installation details.
