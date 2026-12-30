#!/usr/bin/env bash
# Assemble release assets from the checked-out commit and the locked Blood source.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's/.*version: "\([0-9.]*\)".*/\1/p' package.blood)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
blood=${1:?Supply a Git clone of anomalyco/blood containing the locked commit}
revision=$(sed -n 's/^ *commit: "\([a-f0-9]*\)"/\1/p' package.lock | sort -u)
[[ $revision =~ ^[a-f0-9]{40}$ ]]
git diff --quiet HEAD --
git -C "$blood" cat-file -e "$revision^{commit}"
out="$PWD/dist/release-$version"
prefix="Bloodmux-$version"
source="$prefix-source"
msi="$prefix-windows-x64.msi"
skill="$prefix-skill.zip"
zip="$prefix-windows-x64-portable.zip"
deb="bloodmux_${version}_amd64.deb"
linux="Bloodmux-Linux-x86_64.tar.gz"
for f in "$msi" "$zip" "$skill" "$deb"; do test -s "$out/$f"; done
for pair in "install.ps1:$msi" "install.sh:$deb"; do
    digest=$(sha256sum "$out/${pair#*:}" | cut -d' ' -f1)
    grep -Fqi "$digest" "packaging/${pair%:*}" || {
        echo "Review the new artifact and pin its SHA-256 in ${pair%:*} before publishing." >&2
        exit 1
    }
done
cp "dist/$linux" packaging/install.sh packaging/install.ps1 "$out/"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
git archive --format=tar --prefix="$source/bloodmux/" HEAD > "$tmp/main.tar"
git -C "$blood" archive --format=tar --prefix="$source/blood/" "$revision" -- \
    LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt README.md package.blood workspace.blood \
    compiler std pkg/ansi pkg/html pkg/md pkg/pty pkg/ui/tokens pkg/vt > "$tmp/blood.tar"
tar --concatenate --file="$tmp/main.tar" "$tmp/blood.tar"
gzip -n6c "$tmp/main.tar" > "$out/$source.tar.gz"
cd "$out"
tar -tzf "$source.tar.gz" > "$tmp/paths"
for f in bloodmux/main.blood bloodmux/skills/bloodmux/SKILL.md bloodmux/linux/host_linux.blood bloodmux/packaging/windows.wxs bloodmux/LICENSE blood/pkg/pty/pty.c blood/LICENSE; do
    grep -Fxq "$source/$f" "$tmp/paths"
done
sha256sum "$msi" "$zip" "$skill" "$deb" "$linux" install.ps1 install.sh "$source.tar.gz" > SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt
