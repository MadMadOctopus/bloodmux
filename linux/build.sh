#!/usr/bin/env bash
# Blood 0.0.26 selects extern operations by target, but ordinary types and
# methods cannot have two definitions. Stage the common files unchanged.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
build=${BLOODMUX_BUILD_DIR:-"${XDG_CACHE_HOME:-$HOME/.cache}/bloodmux/$(printf '%s' "$root" | cksum | cut -d' ' -f1)"}
if [[ $(uname -sm) != 'Linux x86_64' ]]; then echo 'This target requires Linux x86-64.' >&2; exit 2; fi
mkdir -p "$build"
build=$(cd "$build" && pwd)
common=(autosave bridge chrome client commands completion desktop dialog events fields history inspect job_log jobs keyboard layout links markdown model mouse pages paint preferences recovery scratch screen session snapshots templates tiles workspaces layout_tests)
for src in "${common[@]}"; do cp "$root/$src.blood" "$build/"; done
cp "$root"/linux/*.blood "$root/package.lock" "$build/"
cd "$build"
case ${1:-build} in
  build|package)
    blood check
    blood lint
    blood build --release -o bloodmux
    install -Dm755 bloodmux "$root/dist/linux-x86_64/bloodmux"
    if [[ ${1:-build} == package ]]; then
      cd "$root"
      skill=(skills/bloodmux/{SKILL.md,agents/openai.yaml,references/*.md})
      cd "$root/dist"
      install -Dm644 "$root/linux/README.md" linux-x86_64/README.md
      install -Dm644 "$root/docs/commands.md" linux-x86_64/docs/commands.md
      install -Dm644 "$root/docs/licensing.md" linux-x86_64/docs/licensing.md
      install -Dm644 "$root/linux/README.md" linux-x86_64/linux/README.md
      install -m644 "$root/LICENSE" "$root/package.lock" "$root/bloodmux.conf.example" linux-x86_64/
      install -d linux-x86_64/notices
      install -m644 "$root"/notices/* linux-x86_64/notices/
      for file in "${skill[@]}"; do install -Dm644 "$root/$file" "linux-x86_64/$file"; done
      archive=Bloodmux-Linux-x86_64.tar.gz
      tar --owner=0 --group=0 -czf "$archive" linux-x86_64/{bloodmux,README.md,LICENSE,package.lock,bloodmux.conf.example,docs/commands.md,docs/licensing.md,linux/README.md,notices} "${skill[@]/#/linux-x86_64/}"
      sha256sum "$archive" > "$archive.sha256"
    fi
    ;;
  test) shift; SDL_VIDEODRIVER=dummy blood test --timeout 75 --show-output "$@" ;;
  check) blood --all-errors check ;;
  lint) blood lint ;;
  dev) blood build --dev -o bloodmux ;;
  *) echo "Use build, package, check, lint, test or dev" >&2; exit 2 ;;
esac
