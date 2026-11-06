Building & Installing
=====================

For full information on building GHC, see the GHC Building Guide [1].
Here follows a summary - if you get into trouble, the Building Guide
has all the answers.

Before building GHC you may need to install some other tools and
libraries.  See "Setting up your system for building GHC" [2].

N.B. in particular you need GHC installed in order to build GHC,
because the compiler is itself written in Haskell.  For instructions
on how to port GHC to a new platform, see the Building Guide [1].

For building library documentation, you'll need Haddock [3].  To build
the compiler documentation, you need [Sphinx](http://www.sphinx-doc.org/) and
XeLaTex (only for PDF output).

Quick start:  the following gives you a default build:

    $ ./boot
    $ ./configure
    $ ./hadrian/build

  On Windows, you need an extra repository containing some build tools.
  These can be downloaded for you by configure. This only needs to be done once by running:

    $ ./configure --enable-tarballs-autodownload

You can use `-jN` option to parallelize the build. It's generally best
to set `N` somewhere around the core count of the build machine.

The `./boot` step is only necessary if this is a tree checked out from
git. For source distributions downloaded from GHC's web site, this step has
already been performed.

These steps give you the default build, which includes everything
optimised and built in various ways (eg. profiling libs are built).
It can take a long time.  To customise the build, see the file
`HACKING.md`.

Windows AArch64
===============

No Windows AArch64 GHC has been released, so building one natively takes
two steps: first build a bootstrap compiler by cross-compiling with the
x86_64 GHC (which runs under emulation), then use it for the native build.
Expect about 4 hours and 40 GB of disk space.

Run every command in the MSYS2 **CLANGARM64** shell, from the top of the
source tree.

Prerequisites
-------------

Install the MSYS2 packages:

    $ pacman -S --needed git tar unzip patch make autotools \
        mingw-w64-clang-aarch64-python mingw-w64-clang-aarch64-toolchain \
        mingw-w64-clang-aarch64-lld mingw-w64-clang-aarch64-llvm

You also need the x86_64 Windows builds of GHC (9.10 or later) and
cabal-install. The steps below assume GHC is in `/opt/ghc-9.12.3` and cabal in
`/opt/cabal`. Every shell needs this setup (`chcp` because GHC-built tools use
the console code page and the sources are UTF-8):

    $ export PATH=/opt/ghc-9.12.3/bin:/opt/cabal:$HOME/.local/bin:$PATH
    $ chcp.com 65001 > /dev/null

Then install alex and happy:

    $ cabal update
    $ cabal install alex happy --constraint='happy<2.3' \
        --install-method=copy --overwrite-policy=always \
        --installdir="$(cygpath -m ~/.local/bin)"

1. Build the bootstrap compiler (once, about 2 hours)
-----------------------------------------------------

    $ mk/build-winarm64-bootstrap.sh ~/ghc-mingw-mirror /c/ghc-arm64-boot

The script makes GHC's bundled aarch64 toolchain (which
downloads.haskell.org doesn't publish) in `~/ghc-mingw-mirror`, then
cross-compiles a native aarch64 GHC into `C:\ghc-arm64-boot`. That compiler
has no GHCi; it only bootstraps step 2. Re-running the script skips the parts
that are already done.

2. Build GHC natively (about 2 hours)
-------------------------------------

The script leaves the tree configured for its cross build, so configure again:

    $ export GHC_WIN32_TARBALLS_MIRROR=~/ghc-mingw-mirror
    $ ./configure --enable-tarballs-autodownload --enable-bootstrap-with-devel-snapshot \
        GHC=/c/ghc-arm64-boot/bin/ghc.exe
    $ hadrian/build -j --flavour=default+native_bignum+late_ccs --docs=none binary-dist

- `--enable-bootstrap-with-devel-snapshot` is needed because the bootstrap
  compiler is a development snapshot. Hadrian itself is still built with the
  x86_64 `ghc` on `PATH`.
- If `_build` holds a build made with a different bootstrap compiler, delete
  it first, or the build fails with "Invalid platform constants".
- To run the testsuite, use the same flags with `test` instead of
  `binary-dist`, from a terminal window.
- `late_ccs` gives profiles cost centres from `base`.

The self-contained bindist is written to `_build/bindist/`. It can also
bootstrap later builds in place of `C:\ghc-arm64-boot`.

References
==========

 - [1] http://www.haskell.org/ghc/
 - [2] https://gitlab.haskell.org/ghc/ghc/wikis/building/preparation
 - [3] http://www.haskell.org/haddock/
