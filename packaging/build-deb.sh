#!/usr/bin/env bash
# Build after bash linux/build.sh build on Ubuntu 24.04 amd64.
set -euo pipefail
cd "$(dirname "$0")/.."
binary=dist/linux-x86_64/bloodmux
version=$(sed -n 's/.*version: "\([0-9.]*\)".*/\1/p' linux/package.blood)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $("$binary" --version) == "Bloodmux $version" ]]
[[ $(dpkg --print-architecture) == amd64 ]]
readelf -h "$binary" | grep -q 'Advanced Micro Devices X86-64'
if readelf -d "$binary" | grep -E 'RPATH|RUNPATH'; then echo 'Unexpected library search path' >&2; exit 1; fi
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
dest="$stage/bloodmux"
doc="$dest/usr/share/doc/bloodmux"
out="dist/release-$version"
umask 022
install -d "$dest/DEBIAN" "$doc"/{docs,notices,linux} "$out"
install -Dm755 "$binary" "$dest/usr/bin/bloodmux"
install -Dm644 packaging/linux/bloodmux.desktop "$dest/usr/share/applications/bloodmux.desktop"
install -Dm644 packaging/linux/bloodmux.svg "$dest/usr/share/icons/hicolor/scalable/apps/bloodmux.svg"
install -d "$dest/usr/share/man/man1"
gzip -n9c packaging/linux/bloodmux.1 > "$dest/usr/share/man/man1/bloodmux.1.gz"
install -m644 LICENSE package.lock bloodmux.conf.example "$doc/"
install -m644 docs/{commands,licensing}.md "$doc/docs/"
install -m644 linux/README.md "$doc/linux/"
install -m644 notices/{LICENSE,THIRD-PARTY-NOTICES.md,UNICODE-LICENSE.txt} "$doc/notices/"
for file in skills/bloodmux/{SKILL.md,agents/openai.yaml,references/*.md}; do
    install -Dm644 "$file" "$dest/usr/share/bloodmux/$file"
done
cat > "$doc/copyright" <<'COPYRIGHT'
Upstream-Name: Bloodmux
Source: https://github.com/MadMadOctopus/bloodmux
Copyright: Bloodmux contributors
License: GPL-3.0-only
 See LICENSE in this directory for the full text of the GNU General
 Public License, version 3. See notices/ for the Blood MIT license,
 Unicode License v3 and third-party notices.
COPYRIGHT
cat > "$dest/DEBIAN/control" <<CONTROL
Package: bloodmux
Version: $version
Architecture: amd64
Section: x11
Priority: optional
Maintainer: MadMadOctopus <36671308+MadMadOctopus@users.noreply.github.com>
Homepage: https://github.com/MadMadOctopus/bloodmux
Installed-Size: $(du -sk "$dest/usr" | cut -f1)
Depends: libc6 (>= 2.38), libsdl2-2.0-0 (>= 2.0.14), libcairo2, libpango-1.0-0, libpangocairo-1.0-0, libglib2.0-0t64 | libglib2.0-0, fonts-dejavu-core, bash
Recommends: libdecor-0-plugin-1-cairo
Suggests: zsh, fish
Description: desktop terminal multiplexer with a tmux-style command line
 Arrange Linux shells in named workspaces, tabs, splits and floating panes.
 Control jobs, mirror terminal output and restore saved layouts.
CONTROL
(cd "$dest" && find usr -type f -print0 | sort -z | xargs -0 md5sum > DEBIAN/md5sums)
dpkg-deb --root-owner-group -Zxz --build "$dest" "$out/bloodmux_${version}_amd64.deb"
