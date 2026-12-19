#!/usr/bin/env bash
# Packages the in-game dev tools into a zip laid out from the UE4SS folder, so it is extracted
# straight into <PBZ>\platform\steam\ue4ss\, next to UE4SS.log:
#   mys-dev-tools-<tag>.zip
#     watch-log.ps1   live colour viewer for UE4SS.log
# (no README in the zip, so nothing but the tools lands in the ue4ss folder: the release notes say how to use it)
# and writes SHA256SUMS next to the zip with the zip's hash (published as a release asset).
# Nothing goes into Mods\: the tools are not a UE4SS mod.
#
# Usage: scripts/package-tools.sh <tag> [output-dir]
# Run from the repository root. Used by .github/workflows/ci.yml and release.yml.
set -euo pipefail

TAG="$1"
OUT="${2:-.}"
ZIP="mys-dev-tools-$TAG.zip"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
TOOLS=(tools/watch-log/watch-log.ps1)

mkdir -p "$OUT"
for file in "${TOOLS[@]}"; do
    test -f "$file" || { echo "error: $file not found" >&2; exit 1; }
    cp "$file" "$STAGE/"
done
OUT_ABS="$(cd "$OUT" && pwd)"
rm -f "$OUT_ABS/$ZIP"
# Fixed timestamps and order, so the same files always give the same zip and the same hash.
find "$STAGE" -exec touch -h -d '2000-01-01T00:00:00Z' {} +
(cd "$STAGE" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | zip -qX "$OUT_ABS/$ZIP" -@)

LISTING="$(unzip -Z1 "$OUT_ABS/$ZIP")"
EXPECTED="$(printf '%s\n' "${TOOLS[@]##*/}" | LC_ALL=C sort)"
[ "$LISTING" = "$EXPECTED" ] || { echo "error: $ZIP holds unexpected files:" >&2; echo "$LISTING" >&2; exit 1; }

(cd "$OUT_ABS" && sha256sum -- "$ZIP" > SHA256SUMS && sha256sum --quiet -c SHA256SUMS)
echo "$LISTING"
echo "packaged $OUT_ABS/$ZIP"
cat "$OUT_ABS/SHA256SUMS"
