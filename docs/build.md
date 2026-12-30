# Build and test Bloodmux

Clone the repository and build from the checkout root. Both platforms use [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26) and the dependency revisions in [package.lock](../package.lock). Allow network access for the first dependency fetch.

```sh
git clone https://github.com/MadMadOctopus/bloodmux.git
cd bloodmux
```

## Windows x64

Use Windows 10 version 1809 or later with ConPTY, or Windows 11. Install the Windows x64 Blood compiler, LLVM, the Visual Studio C++ build tools and Windows SDK. Follow the [Blood Windows toolchain guide](https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md). Use a Developer PowerShell with the x64 tools and SDK libraries available.

```powershell
blood --version
blood check
blood lint
blood test --timeout 75
blood build --release -o bloodmux.exe
.\bloodmux.exe --version
.\bloodmux.exe
```

Keep [wsl/bloodmux](../wsl/bloodmux) in the `wsl` folder next to the executable. WSL panes need a distribution with Windows interop enabled. Windows PowerShell and Command Prompt work without WSL. [PowerShell 7](commands.md#powershell-7) is optional.

### Desktop regression tests

Run these in a separate interactive PowerShell window from the project root. They open test shells using your normal profiles. The clipboard tests use a test clipboard. The graphics tests require an interactive desktop and hardware Direct2D support. Frame captures go into the ignored `.tools` folder.

```powershell
New-Item -ItemType Directory -Force .tools | Out-Null
$env:BLOODMUX_LIVE = '1'
$env:BLOODMUX_JOB_TEST = '1'
$env:BLOODMUX_PREVIEW = '1'
$env:BLOODMUX_GPU_TEST = '1'
blood test --timeout 75 --show-output
```

### Application icon

Blood embeds `bloodmux.ico` in the EXE through the Windows entry in `package.blood`. The window loads its title-bar and task-switcher images from that resource at the display's icon sizes. The source file is unnecessary at runtime.

To regenerate the ten sizes after changing the toolbar mark, update the geometry in `icon_assets.blood` to match `chrome.blood`. The generator shares the toolbar colors. Run the following in the project directory before rebuilding.

```powershell
$env:BLOODMUX_REGEN_ICON = '1'
try { blood test --timeout 60 --show-output } finally { Remove-Item Env:BLOODMUX_REGEN_ICON }
```

### Windows benchmark

[MuxBench](../benchmark/README.md) and the [portable launcher](../portable/) are separate Blood packages. Run these commands from the repository root after building Bloodmux.

```powershell
Push-Location benchmark
blood check
blood test
blood build --release -o muxbench.exe
Pop-Location
Push-Location portable
blood check
blood test
blood build --release -o Run-Benchmark.exe
Pop-Location
Copy-Item portable\Run-Benchmark.exe .
.\Run-Benchmark.exe --once
```

The launcher expects `bloodmux.exe` beside it and `benchmark\muxbench.exe` and `benchmark\bloodmux.json` underneath. It writes measurements to `results`. See the [adapter contract](../benchmark/README.md#adapter-contract) to benchmark another application.

## Linux x86-64

The initial target is Ubuntu 24.04 on X11 or Wayland. See the [Linux guide](../linux/README.md) for runtime packages and display options.

```bash
sudo apt install build-essential clang libsdl2-dev libcairo2-dev libpango1.0-dev libglib2.0-dev fonts-dejavu-core
bash linux/build.sh check
bash linux/build.sh test
bash linux/build.sh build
bash linux/verify.sh
./dist/linux-x86_64/bloodmux
```

The Linux build stages the shared sources with the Linux backend under the user cache. It leaves the Windows package intact. The desktop tests use SDL's dummy video driver so they can exercise selection and clipboard handling in isolation.

`linux/verify.sh` starts a temporary host and issues commands from other processes. It checks a live output pipe, reattachment to the same shell, splits, tabs, jobs, directory inheritance and layout recovery. To run the shared scenarios against Windows from WSL, use `bash linux/verify.sh ./bloodmux.exe`.

For a local Linux archive with notices and a checksum, run `bash linux/build.sh package`. Before publishing binaries, see the [distribution notes](licensing.md#binary-distribution).

## Release packages

See [packaging](../packaging/README.md) for the per-user MSI, portable Windows ZIP, Debian package, shell installers and combined source archive.
