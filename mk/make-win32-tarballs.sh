#!/usr/bin/env bash
# Build the bundled aarch64 Windows toolchain (not on downloads.haskell.org)
# in the layout mk/get-win32-tarballs.py expects:
#
#   <out-dir>/aarch64/MANIFEST
#   <out-dir>/aarch64/SHA256SUMS
#   <out-dir>/aarch64/*.pkg.tar.zst
#
# It holds the aarch64 builds of the MSYS2 packages in GHC's x86_64 bundle, at
# the same versions, verified against MSYS2's keys. The pinning matters: clang
# >= 21 emits CodeView into .debug$S, which hsc2hs --via-asm can't parse.
#
# Run from an MSYS2 shell, then set GHC_WIN32_TARBALLS_MIRROR=<out-dir>.
#
# Usage: mk/make-win32-tarballs.sh aarch64 <out-dir>

set -euo pipefail

arch="${1:?usage: $0 aarch64 <out-dir>}"
out="${2:?usage: $0 aarch64 <out-dir>}"
[ "$arch" = aarch64 ] || { echo "only aarch64 is supported" >&2; exit 1; }

top="$(cd "$(dirname "$0")/.." && pwd)"
version="$(sed -n "s/^TARBALL_VERSION = '\(.*\)'/\1/p" "$top/mk/get-win32-tarballs.py")"
x86_manifest="https://downloads.haskell.org/ghc/mingw/$version/x86_64/MANIFEST"
repo="https://repo.msys2.org/mingw/clangarm64"

dest="$out/$arch"
mkdir -p "$dest"
cd "$dest"

files=$(curl -fsSL --retry 5 --retry-all-errors "$x86_manifest" | sed 's/^mingw-w64-clang-x86_64-/mingw-w64-clang-aarch64-/')

# Remove stale packages; configure extracts everything here.
for f in *.pkg.tar.*; do
  [ -e "$f" ] || continue
  grep -qxF "$f" <<< "$files" || rm -f "$f"
done

for f in $files; do
  if [ ! -f "$f" ]; then
    echo "Fetching $f"
    curl -fsSL --retry 5 --retry-all-errors -o "$f.part" "$repo/$f"
    mv "$f.part" "$f"
  fi
  curl -fsSL --retry 5 --retry-all-errors -o "$f.sig" "$repo/$f.sig"
  # Unlike `pacman-key --verify`, gpgv needs no write access to the keyring.
  if ! gpgv --keyring /etc/pacman.d/gnupg/pubring.gpg "$f.sig" "$f" > /dev/null 2>&1; then
    echo "Bad signature: $f" >&2
    exit 1
  fi
  rm -f "$f.sig"
done

# N.B. get-win32-tarballs.py splits MANIFEST on '\n', so no trailing newline.
printf '%s\n' $files | head -c -1 > MANIFEST
sha256sum $files > SHA256SUMS
echo "Wrote $(wc -w <<< "$files") packages to $dest"
