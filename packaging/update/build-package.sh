#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
OUT="$ROOT/out/update-package"
PACKAGE_ROOT="$OUT/root"
VERSION="${NEXARIS_VERSION:-0.0.0-dev}"
ARCHIVE_NAME="Nexaris-Update-${VERSION}-x86_64.tar.gz"

mkdir -p "$OUT"
rm -rf "$PACKAGE_ROOT"
mkdir -p "$PACKAGE_ROOT/payload"

cmake -S "$ROOT" -B "$ROOT/build-update" -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build "$ROOT/build-update" --parallel 2

install -m 0755 "$ROOT/build-update/nexaris-shell" "$PACKAGE_ROOT/payload/nexaris-shell"
install -m 0755 "$ROOT/packaging/arch/nexaris-start-shell" "$PACKAGE_ROOT/payload/nexaris-start-shell"
install -m 0755 "$ROOT/packaging/update/install.sh" "$PACKAGE_ROOT/install.sh"
install -m 0644 "$ROOT/packaging/update/README.md" "$PACKAGE_ROOT/README.md"
printf '%s\n' "$VERSION" > "$PACKAGE_ROOT/VERSION"

(
    cd "$PACKAGE_ROOT"
    sha256sum VERSION payload/nexaris-shell payload/nexaris-start-shell > SHA256SUMS
)

tar -czf "$OUT/$ARCHIVE_NAME" -C "$PACKAGE_ROOT" .
(
    cd "$OUT"
    sha256sum "$ARCHIVE_NAME" > "$ARCHIVE_NAME.sha256"
)

printf 'Built update package: %s\n' "$OUT/$ARCHIVE_NAME"
printf 'Built checksum: %s\n' "$OUT/$ARCHIVE_NAME.sha256"
