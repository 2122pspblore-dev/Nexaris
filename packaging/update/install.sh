#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="/usr/bin"
FILES=("nexaris-shell" "nexaris-start-shell")
BACKUP_ROOT="/var/backups/nexaris"
VERSION="$(tr -d '\r\n' < "$ROOT/VERSION")"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
BACKUP_DIR="$BACKUP_ROOT/manual-update-${VERSION}-${STAMP}"

fail() {
    printf 'Nexaris updater: %s\n' "$*" >&2
    exit 1
}

[[ "$EUID" -eq 0 ]] || fail "Run this installer with administrator privileges: sudo ./install.sh"
[[ "$(uname -m)" == "x86_64" ]] || fail "This update package is for x86_64 systems."
[[ -r /etc/nexaris-release ]] || fail "This is not a Nexaris system. /etc/nexaris-release is missing."
grep -qx 'ID=nexaris' /etc/nexaris-release || fail "This system is not marked as Nexaris."
[[ "$VERSION" =~ ^[A-Za-z0-9._+-]{1,80}$ ]] || fail "The package version is invalid."

for file in "${FILES[@]}"; do
    [[ -s "$ROOT/payload/$file" ]] || fail "Package payload is missing: $file"
done

command -v sha256sum >/dev/null 2>&1 || fail "sha256sum is required."
(
    cd "$ROOT"
    sha256sum --check --strict SHA256SUMS
) || fail "Package checksum verification failed. No files were changed."

install -d -m 0700 "$BACKUP_DIR"
install -d -m 0755 "$TARGET_DIR"

rollback() {
    local file target backup
    printf 'Update failed; restoring the previous Nexaris shell.\n' >&2
    for file in "${FILES[@]}"; do
        target="$TARGET_DIR/$file"
        backup="$BACKUP_DIR/$file"
        if [[ -e "$backup" ]]; then
            cp -a -- "$backup" "$target"
        else
            rm -f -- "$target" "$target.new.$$"
        fi
    done
}
trap rollback ERR

for file in "${FILES[@]}"; do
    target="$TARGET_DIR/$file"
    if [[ -e "$target" ]]; then
        cp -a -- "$target" "$BACKUP_DIR/$file"
    fi
    install -m 0755 "$ROOT/payload/$file" "$target.new.$$"
    mv -f -- "$target.new.$$" "$target"
done

printf '%s\n' "$VERSION" > "$BACKUP_DIR/installed-version"
trap - ERR

printf 'Nexaris shell update %s installed successfully.\n' "$VERSION"
printf 'Previous files (when present) were backed up to:\n  %s\n' "$BACKUP_DIR"
printf 'Log out and back in, or reboot, to start the updated shell.\n'
