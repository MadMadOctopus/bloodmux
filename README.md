# Bloodmux

Bloodmux is a native terminal multiplexer for **Windows and Linux**, written in [Blood](https://github.com/anomalyco/blood). Arrange shells in one window, give each workspace a name, and control any pane from another terminal with a tmux-style CLI.

![Bloodmux with Editor and Tests workspaces, a tabbed build log and a Markdown preview side by side](docs/workspace.png)

[Download v0.6.1](https://github.com/MadMadOctopus/bloodmux/releases/tag/v0.6.1) · [Install](docs/install.md) · [Agent skill](skills/bloodmux/SKILL.md) · [Build from source](docs/build.md) · [User guide](docs/commands.md) · [Keyboard shortcuts](docs/commands.md#window-controls) · [Linux guide](linux/README.md)

## Use Bloodmux with a coding agent

Paste this prompt into your coding agent to get started.

```text
Set up Bloodmux from https://github.com/MadMadOctopus/bloodmux and read its skill.
```

The [Bloodmux skill](skills/bloodmux/SKILL.md) shows agents how to target the right session on Windows, WSL or Linux, arrange panes, run jobs, read logs and recover layouts. For example, ask the agent to run your tests in a background workspace and report the exit code and first failure without disturbing the active pane.

[Download the standalone skill](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.1/Bloodmux-0.6.1-skill.zip) or use the copy [included in each package](docs/install.md#coding-agent-skill).

## Work in panes

- **Arrange your workspace.** Drag a divider to resize a split. Group terminals into tabs, float a pane above the grid or zoom it to fill the workspace. Each workspace holds up to nine panes.
- **Keep shells running.** Detach a session and reattach to the same processes later. Save a workspace as a template or recover a layout after a crash. Recovery opens fresh shells without replaying commands.
- **Inspect output.** Search scrollback, copy a selection, open a file at a line number or switch between plain text and rendered Markdown. Keep a scratchpad shell one shortcut away.
- **Automate work.** Send keystrokes to a named target, mirror live output, run background jobs, wait for exit codes and read logs after a pane closes. Scripts can query JSON, subscribe to events and report agent status.

## Install Bloodmux

| Platform | Download | Script |
| --- | --- | --- |
| Windows x64 | [Installer (MSI)](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.1/Bloodmux-0.6.1-windows-x64.msi) · [Portable ZIP with MuxBench](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.1/Bloodmux-0.6.1-windows-x64-portable.zip) | [PowerShell](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.1/install.ps1) |
| Ubuntu 24.04 amd64 | [Debian package](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.1/bloodmux_0.6.1_amd64.deb) · [Linux archive](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.1/Bloodmux-Linux-x86_64.tar.gz) | [Bash](https://github.com/MadMadOctopus/bloodmux/releases/download/v0.6.1/install.sh) |

The [installation guide](docs/install.md) covers checksums, script options, updates and removal. The Windows files are unsigned. You can run all the packages without installing the Blood compiler.

## Choose a shell

| Platform | Shells | Desktop |
| --- | --- | --- |
| Windows x64 · 0.6.1 | Windows PowerShell, PowerShell 7, Command Prompt and WSL | ConPTY, Direct2D and DirectWrite with a GDI fallback |
| Linux x86-64 · 0.6.1 | Bash, sh, Zsh and Fish | Linux PTYs, SDL2, Cairo and Pango on X11 or Wayland |

Run `bloodmux` in a new terminal after installation. For a portable copy, run `bloodmux.exe` on Windows or `./bloodmux` on Linux. Keep the `wsl` folder beside the Windows executable so WSL panes can call the Windows host.

| Action | Shortcut |
| --- | --- |
| Split and choose a shell | Alt+Enter |
| Add a tab or workspace | Ctrl+Shift+T or Ctrl+Shift+N |
| Focus or resize a neighboring pane | Alt+Arrow or Alt+Shift+Arrow |
| Search the focused pane | Ctrl+Shift+F |
| Open the command menu | Alt+P |
| Detach and keep shells running | Ctrl+B, then D |

## Mirror a shell into another pane

Run these commands from a Bloodmux pane in PowerShell or Bash. They create a separate session called `lab` with a shell on the left and a display-only pane on the right.

```sh
bloodmux new-session -d -s lab -n Build
bloodmux split-window -hd -t lab:Build.0 empty
bloodmux pipe-pane -t lab:Build.0 'bloodmux display-message -I -t lab:Build.1'
bloodmux attach-session -t lab
bloodmux send-keys -t lab:Build.0 'echo hello from the build shell' Enter
```

The target `lab:Build.0` means session `lab`, workspace `Build`, pane `0`. Both panes now show new output from the first shell. Run `bloodmux pipe-pane -t lab:Build.0` to stop mirroring. The receiving pane displays the stream without executing it.

Bloodmux supports a [subset of tmux commands](docs/commands.md#addressing-and-session-control). It uses its own sessions and leaves an installed `tmux` command alone.

## More

- [Control jobs and agents](docs/commands.md#jobs-and-agent-status) and [subscribe to events](docs/commands.md#live-settings-structured-output-and-events)
- [Customize shortcuts and hooks](bloodmux.conf.example)
- [Measure startup, CPU, memory and pane delivery on Windows](benchmark/README.md)
- [Roadmap](ROADMAP.md)

## License

Bloodmux is licensed under the [GNU General Public License, version 3](LICENSE) (`GPL-3.0-only`). See [third-party licenses](docs/licensing.md) for the Blood dependencies and platform libraries.
