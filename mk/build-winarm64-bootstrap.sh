#!/usr/bin/env bash
# Build a native Windows AArch64 GHC to bootstrap GHC with. Used by CI
# (`.gitlab/ci.sh bootstrap_winarm64`) and by the steps in INSTALL.md.
#
# Usage: mk/build-winarm64-bootstrap.sh <mirror-dir> <install-dir>
#
# Run it from the top of the source tree in an MSYS2 CLANGARM64 shell, with
# the x86_64 Windows GHC, cabal, alex and happy on PATH (or in $GHC, $CABAL,
# $ALEX and $HAPPY), after `cabal update`. Afterwards, configure the tree with
# GHC=<install-dir>/bin/ghc.exe and GHC_WIN32_TARBALLS_MIRROR=<mirror-dir>.
#
# Note [Windows AArch64 bootstrap]
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# No aarch64 Windows GHC is released, so we build one: the emulated x86_64 GHC
# builds an x86_64 -> aarch64 cross-compiler, which builds a native aarch64
# GHC in <install-dir>. That GHC has no GHCi; it only bootstraps the real
# build. Hadrian itself is still built with the x86_64 GHC.
#
# Both builds use GHC's bundled aarch64 toolchain, which downloads.haskell.org
# doesn't publish. mk/make-win32-tarballs.sh makes it in <mirror-dir> from
# MSYS2 packages pinned to the x86_64 bundle's versions (clang >= 21 breaks
# hsc2hs --via-asm).
#
# Steps whose output already exists are skipped, so CI can cache both
# directories. To force a rebuild in CI, bump vN in the job's cache key
# (aarch64-windows-bootstrap-vN).

set -euo pipefail

usage="usage: $0 <mirror-dir> <install-dir>"
mirror="$(cygpath -m "${1:?$usage}")"
boot="$(cygpath -u "${2:?$usage}")"
prefix="$(cygpath -m "$boot")"

if [ "${MSYSTEM:-}" != CLANGARM64 ]; then
  echo "$0: run this in an MSYS2 CLANGARM64 shell" >&2; exit 1
fi
if [ ! -f hadrian/cabal.project ]; then
  echo "$0: run this from the top of the GHC source tree" >&2; exit 1
fi

export GHC="${GHC:-$(command -v ghc)}"
ALEX="${ALEX:-$(command -v alex)}"
HAPPY="${HAPPY:-$(command -v happy)}"
if [ -z "$GHC" ] || [ -z "$ALEX" ] || [ -z "$HAPPY" ]; then
  echo "$0: the x86_64 ghc, alex and happy must be on PATH" >&2; exit 1
fi
jobs="$(mk/detect-cpu-count.sh)"
build_root=_build-winarm64-boot

# Tools like hsc2hs use the console code page; the sources are UTF-8.
chcp.com 65001 > /dev/null 2>&1 || true

# Run in a subshell so the cross-compilation settings don't leak.
build_bootstrap() {
  # Unpack the aarch64 toolchain next to the bootstrap compiler (GHC on
  # Windows needs a mingw directory there anyway).
  local pkg
  rm -rf "$boot"
  mkdir -p "$boot"
  for pkg in "$(cygpath -u "$mirror")"/aarch64/*.pkg.tar.zst; do
    tar --zstd -xf "$pkg" -C "$boot"
  done
  rm -f "$boot"/.{MTREE,PKGINFO,BUILDINFO,INSTALL}
  mv "$boot/clangarm64" "$boot/mingw"
  echo "$prefix" > "$boot/.prefix"

  # The x86_64 toolchain must come from downloads.haskell.org, not the mirror.
  unset GHC_WIN32_TARBALLS_MIRROR

  # C:/ paths, since GHC can't use MSYS ones.
  local t="$prefix/mingw/bin"
  export CC=$t/clang.exe CXX=$t/clang++.exe LD=$t/ld.lld.exe \
         AR=$t/llvm-ar.exe NM=$t/llvm-nm.exe RANLIB=$t/llvm-ranlib.exe \
         OBJDUMP=$t/llvm-objdump.exe STRIP=$t/llvm-strip.exe \
         WindresCmd=$t/llvm-windres.exe DlltoolCmd=$t/llvm-dlltool.exe \
         LLC=$t/llc.exe OPT=$t/opt.exe LLVMAS=$t/clang.exe MergeObjsCmd=""
  local f="--rtlib=compiler-rt -D_UCRT"
  export CFLAGS="$f" CONF_CC_OPTS_STAGE1="$f" CONF_CC_OPTS_STAGE2="$f"
  export CONF_GCC_LINKER_OPTS_STAGE1="-fuse-ld=lld $f" CONF_GCC_LINKER_OPTS_STAGE2="-fuse-ld=lld $f"

  python3 boot
  # Fetch the x86_64 toolchain stage1 needs; --enable-distro-toolchain doesn't.
  ./configure --build=x86_64-unknown-mingw32 --host=x86_64-unknown-mingw32 \
    --enable-tarballs-autodownload GHC="$GHC" \
    || { cat config.log; exit 1; }
  ./configure --build=x86_64-unknown-mingw32 --host=x86_64-unknown-mingw32 \
    --target=aarch64-unknown-mingw32 --enable-distro-toolchain --disable-numa \
    GHC="$GHC" ALEX="$ALEX" HAPPY="$HAPPY" \
    || { cat config.log; exit 1; }

  local args=(--build-root="$build_root" --flavour=default+native_bignum --docs=none -j"$jobs")
  hadrian/build-cabal "${args[@]}" binary-dist-dir
  hadrian/build-cabal "${args[@]}" \
    stage3:exe:ghc-bin stage3:exe:ghc-pkg stage3:exe:unlit stage3:exe:hsc2hs

  cp -r "$build_root/stage2/bin" "$build_root/stage2/lib" "$boot/"
  # The settings file names unlit with the cross prefix.
  cp "$boot/bin/unlit.exe" "$boot/bin/aarch64-unknown-mingw32-unlit.exe"
  rm -rf "$build_root"
  # Copied last: marks the bootstrap compiler as complete.
  cp -r "$boot/lib/package.conf.d" "$boot/lib/package.conf.d.orig"
}

if [ ! -f "$mirror/aarch64/MANIFEST" ]; then
  echo "==> Making the aarch64 toolchain in $mirror"
  mk/make-win32-tarballs.sh aarch64 "$mirror"
fi

if [ ! -d "$boot/lib/package.conf.d.orig" ]; then
  echo "==> Building the bootstrap compiler in $prefix (about 2 hours)"
  # N.B. not `|| exit`, which would disable set -e inside the subshell.
  ( build_bootstrap )
fi

# The bootstrap compiler uses absolute paths; fix them if it was moved.
old_prefix="$(cat "$boot/.prefix")"
if [ "$old_prefix" != "$prefix" ]; then
  echo "==> Moving bootstrap compiler from $old_prefix to $prefix"
  grep -rlIF "$old_prefix" "$boot/lib" | while read -r f; do
    sed -i "s|$old_prefix|$prefix|g" "$f"
  done
  echo "$prefix" > "$boot/.prefix"
fi

# Make library-dirs-static paths absolute, starting from the pristine copy.
pkgdb="$boot/lib/package.conf.d"
rm -rf "$pkgdb"
cp -r "$pkgdb.orig" "$pkgdb"
sed -i "/^library-dirs-static:/{n;s|[\$]{pkgroot}|$prefix/lib|}" "$pkgdb"/*.conf
"$boot/bin/ghc-pkg.exe" recache

echo "==> Bootstrap compiler ready: $prefix/bin/ghc.exe"
