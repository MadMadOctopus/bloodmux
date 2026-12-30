# Install Bloodmux 0.6.0

Choose a package from the [GitHub release](https://github.com/MadMadOctopus/bloodmux/releases/tag/v0.6.0). The Windows installer and Linux package add the `bloodmux` command. They leave any existing `tmux` command alone. None of these options requires the Blood compiler.

## Windows x64

**Installer.** Download [Bloodmux-0.6.0-windows-x64.msi](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.0/Bloodmux-0.6.0-windows-x64.msi) and open it as your normal user. It installs in `%LOCALAPPDATA%\Programs\Bloodmux`, creates a Start menu shortcut and appends the folder to your user PATH. Open a new terminal and run `bloodmux --version`. If an existing terminal host still has the old PATH, restart the host.

**PowerShell.** Download [install.ps1](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.0/install.ps1) and review it. From the download folder, use the following command if your script policy allows local scripts.

```powershell
.\install.ps1
```

The script checks a pinned SHA-256 digest before starting Windows Installer. Add `-Quiet` for unattended installation or `-VerifyOnly` to check the download without running it. Use `-PackagePath .\Bloodmux-0.6.0-windows-x64.msi` to supply the package offline. If local policy blocks scripts, use the MSI directly.

**Portable.** Extract the entire [portable ZIP](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.0/Bloodmux-0.6.0-windows-x64-portable.zip) to a writable folder. Start `Bloodmux\bloodmux.exe` or use `Bloodmux\Run-Benchmark.exe` for the benchmark. Keep the `wsl` folder and its launcher next to the application. Portable mode leaves PATH and Start menu settings alone. Layouts and templates still use the current user's state directory.

The Windows packages are unsigned. Windows may warn about an unknown publisher. Check the source and hashes before running them. WSL requires a distribution with Windows interop enabled. PowerShell 7 is optional.

## Ubuntu 24.04 amd64

Download [bloodmux_0.6.0_amd64.deb](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.0/bloodmux_0.6.0_amd64.deb). From the download folder run

```bash
sudo apt install ./bloodmux_0.6.0_amd64.deb
bloodmux --version
bloodmux
```

APT installs the runtime libraries, `/usr/bin/bloodmux`, a desktop entry, an icon and the `bloodmux(1)` manual page. Use a graphical X11 or Wayland session to open the window.

**Bash.** To download and verify the same package automatically, save and review [install.sh](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.0/install.sh) and run it as your normal user.

```bash
bash install.sh
```

The script needs Bash, curl, coreutils, dpkg and APT. It requests sudo only for APT. Add `--verify-only` to skip installation, `--yes` to accept APT's prompt or `--package ./bloodmux_0.6.0_amd64.deb` to supply an existing package.

**Archive.** For a local copy without system integration, use the [Linux archive](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.0/Bloodmux-Linux-x86_64.tar.gz) and the [Linux guide](../linux/README.md). You need the system libraries listed there. In WSL you can call the Linux app with `/usr/bin/bloodmux` and the Windows app with the full mounted path to `bloodmux.exe`.

## Verify files

Download [SHA256SUMS.txt](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.0/SHA256SUMS.txt) and compare the relevant hash with the file you downloaded. The digest checks file integrity. It does not identify the publisher.

```powershell
Get-FileHash -Algorithm SHA256 .\Bloodmux-0.6.0-windows-x64.msi
```

```bash
sha256sum --check --ignore-missing SHA256SUMS.txt
```

## Update or remove

Save work and close sessions first. Run the newer MSI, install a newer local Debian package with APT, or extract the new portable archive into a fresh folder. Installer scripts are pinned to their release. Download the matching script when updating.

- On Windows, remove Bloodmux from **Settings → Apps → Installed apps**.
- On Linux, run `sudo apt remove bloodmux`.
- For a portable copy, remove the extracted folder after saving any benchmark reports.

Uninstalling leaves saved layouts, templates and user configuration in place. Windows stores state under `%LOCALAPPDATA%\Bloodmux`. Linux uses `$XDG_STATE_HOME/bloodmux` or `~/.local/state/bloodmux`. Recovery starts fresh shells. It cannot recover a running process after an upgrade.
