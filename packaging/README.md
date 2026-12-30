# Packaging Bloodmux

Use a clean checkout, the [build prerequisites](../docs/build.md), Blood 0.0.26, and matching versions in the Blood manifests and version constants. Build for x64 on both platforms.

## Windows

Run the [Windows tests](../docs/build.md#desktop-regression-tests) and check the independent benchmark and launcher packages. Extract [WiX 3.14.1](https://github.com/wixtoolset/wix3/releases/tag/wix3141rtm) and pass the directory containing `candle.exe` and `light.exe` from an x64 Developer PowerShell.

```powershell
.\packaging\build-windows.ps1 -WixBin C:\Tools\WiX
```

The script builds all three programs. For Blood 0.0.26 it maps the compiler's three CRT input names to the x64 static runtime libraries in a temporary build directory. This leaves the SDK untouched. Verify the imports with LLVM's `llvm-readobj --coff-imports`. The app and both benchmark executables should run without a separate VC runtime download.

The MSI targets the current user. WiX ICE91 diagnostics about per-user folders are expected. Preserve the upgrade code and component GUIDs for upgrades. Verify the embedded files with an administrative extraction, then check installation, repair, PATH, Start menu and removal in a disposable Windows environment before claiming those flows were tested. The ZIP includes MuxBench and its launcher. Verify `SHA256SUMS.txt` inside the extracted folder and run the [CLI scenario](../linux/verify.sh) against each copy from WSL.

## Linux

On Ubuntu 24.04 amd64, install the [Linux prerequisites](../linux/README.md) plus `dpkg-dev`, `binutils` and `gzip`. From the checkout root run

```bash
bash linux/build.sh test
bash linux/build.sh package
bash linux/verify.sh
bash packaging/build-deb.sh
```

Check the control metadata with `dpkg-deb -I`, verify dependencies with `apt-get -s install ./path/to/package.deb` and test the installed executable. There are no maintainer scripts. The package owns the executable, desktop file, icon, manual page and documentation.

## Coding agent skill

The Windows build creates the standalone `Bloodmux-VERSION-skill.zip` with a top-level `bloodmux` folder. Check every packaged copy against [the skill](../skills/bloodmux/SKILL.md), including its metadata and references. Keep the WiX file list in sync when adding files. Run the CLI scenario above against both hosts and check that the skill distinguishes native Linux from Windows sessions reached through WSL.

## Prepare the release

1. Review the final MSI and Debian package and set the matching version and SHA-256 digests in the two installer scripts. A rebuilt MSI can have a new digest even with identical input. Check the installers' `-VerifyOnly` and `--verify-only` paths with both valid and invalid local packages.
2. Commit the reviewed source and packaging changes. In Linux, run `bash packaging/assemble.sh /path/to/blood` with a Git clone of Blood containing the commit from [package.lock](../package.lock). Use a shared checkout or collect both platform builds in the same `dist` directory first.
3. Publish the files under `dist/release-VERSION` together on the matching GitHub tag. Include the checksum manifest and the combined source archive. It contains the Bloodmux checkout and the locked Blood compiler, standard library and package sources. See [licensing](../docs/licensing.md).
4. Verify the SHA-256 digests of the GitHub downloads. Run each downloaded installer in verification mode to check its release URL and package digest.
