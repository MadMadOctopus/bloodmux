# Host selection, paths and installation

## Locate before installing

Use the user's existing installation when possible. Check what the calling shell resolves, including any alias, then choose an explicit path if more than one client exists. Avoid starting a new session to discover an existing one.

**PowerShell**

```powershell
Get-Command bloodmux -All -ErrorAction SilentlyContinue
$env:BLOODMUX_EXE
$env:BLOODMUX_SESSION
$env:BLOODMUX_PANE
$bm = (Get-Command bloodmux.exe -CommandType Application -ErrorAction Stop).Source
& $bm --version
& $bm list-sessions
```

A portable copy may need `$bm = (Resolve-Path .\bloodmux.exe).Path`. The per-user MSI normally installs to `$env:LOCALAPPDATA\Programs\Bloodmux\bloodmux.exe`. After installation a terminal opened earlier may have stale PATH settings.

**Bash, including WSL**

```bash
type -a bloodmux
printf 'exe=%s session=%s pane=%s\n' "$BLOODMUX_EXE" "$BLOODMUX_SESSION" "$BLOODMUX_PANE"
```

In Bash with `set -u` use `"${BLOODMUX_EXE:-}"` and the analogous expansions for the other two variables. Environment values are hints. Check the path and the host's session list. A session name alone cannot distinguish two hosts.

## WSL can control two independent hosts

| Intended host | Client from WSL | Shell profiles | Jobs and pipe commands |
| --- | --- | --- | --- |
| Windows | Windows distribution's `wsl/bloodmux` launcher or an explicit mounted `bloodmux.exe` | `powershell`, `pwsh`, `cmd`, `wsl` | `cmd.exe /d /s /c` |
| Linux | Native executable such as `/usr/bin/bloodmux` | `bash`, `sh`, `zsh`, `fish` | `/bin/sh -c` |

The Windows launcher forwards arguments and stdin. It honors `BLOODMUX_EXE`, which can point to the Linux binary inside a Linux session. Inspect before using it. To force the Windows host from a native pane, invoke the verified mounted EXE directly. In a WSL pane launched by Windows Bloodmux, `BLOODMUX_EXE` is normally the translated path to that EXE. Windows interop must be enabled. To target a native session from PowerShell, use the correct distro and an explicit Linux path, for example `wsl.exe -d Ubuntu --exec /usr/bin/bloodmux list-sessions`. Confirm distro names with `wsl.exe --list --quiet` first.

```bash
# Pick one verified path. Substitute the actual mounted EXE location.
bm=/usr/bin/bloodmux
# bm='/mnt/c/Users/your-user/AppData/Local/Programs/Bloodmux/bloodmux.exe'
"$bm" --version
"$bm" list-sessions
"$bm" version -t dev
"$bm" list-panes -sJ -t dev
```

An empty session list can mean no hosts exist for that client, account or Linux network namespace. A sandbox can also hide existing sessions. If the expected session is missing, check the execution context and use an authorized client with access before creating a replacement. A failed executable lookup or missing shared library is a different problem. When a requested name exists on both hosts, use the specified shell, host or existing pane context. If still ambiguous, clarify before writing to either one.

## Quoting, paths and execution

There can be three interpreters. The invoking shell parses CLI arguments, the host launches jobs and pipes in its own command interpreter, and an interactive pane interprets keystrokes in whatever program is currently running there.

- Single-quote formats like `'#{pane_id}'` and the option `'@agent-state'` in both PowerShell and Bash. In PowerShell write `"${session}:$id"`, since a colon immediately after an unbraced variable has special meaning. Invoke a path stored in a PowerShell variable with `& $bm`, in Bash with `"$bm"`.
- An outer single-quoted string preserves `$HOME` or `$env:USERPROFILE` for the receiving shell. Send PowerShell syntax to a PowerShell pane and Bash syntax to a Bash pane. Keep untrusted values out of executable command strings. Use a reviewed project script file for complex quoting.
- Use absolute paths with `-c`. Windows PowerShell, cmd and Windows-hosted jobs use drive paths like `'C:\work\demo'`. For a WSL profile use `/home/me/project` or `/mnt/c/work/demo` in the default distribution. Native Linux uses POSIX paths. In WSL, `wslpath -w /mnt/c/work/demo` converts a mounted path for the Windows CLI. A Linux-only folder is not a Windows drive path.
- A Windows-hosted job started from WSL still runs in cmd. For a Linux command use an interactive WSL pane, a native host, or an explicit `wsl.exe` invocation with the intended distro. Windows environment and PATH lookup may differ from the caller's.
- Native Linux uses X11 or Wayland for the desktop. For a deliberately headless test host only, set `SDL_VIDEODRIVER=dummy` on creation. It cannot later show a graphical window.

## Install only when requested or needed for setup

Use the [official release](https://github.com/MadMadOctopus/bloodmux/releases/tag/v0.6.1) and its `SHA256SUMS.txt`. Check the matching file digest first. The Windows build is unsigned. Respect local policy. The binary packages require no Blood compiler. Use the following examples in the directory holding the downloaded files.

- Windows x64, per user: `msiexec.exe /i ".\Bloodmux-0.6.1-windows-x64.msi"`. Or extract the entire portable ZIP, keeping `wsl/bloodmux` beside the EXE in the `wsl` directory. To use the reviewed PowerShell installer, run `.\install.ps1 -VerifyOnly` and, for an authorized install, `.\install.ps1`.
- Ubuntu 24.04 amd64: `sudo apt install ./bloodmux_0.6.1_amd64.deb` installs the local package with its desktop dependencies. The reviewed Bash alternative is `bash install.sh --verify-only`, then `bash install.sh`. For the Linux archive, see the [runtime dependencies](https://github.com/MadMadOctopus/bloodmux/blob/v0.6.1/linux/README.md).
- For Windows-hosted WSL panes, the Windows package supplies the bridge. Installing the Debian package creates a distinct native application. Version 0.6.1 ships without a WinGet manifest, RPM or package feed.

After setup verify the intended client with `--version`. A running session can still report an earlier version. Preserve live processes until the user is ready to close them.
