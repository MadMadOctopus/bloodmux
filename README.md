# Bloodmux

Bloodmux is a native terminal multiplexer for **Windows and Linux**, written in [Blood](https://github.com/anomalyco/blood). Arrange shells in one window, give each workspace a name, and control any pane from another terminal with a tmux-style CLI.

![Bloodmux with Editor and Tests workspaces, a tabbed build log and a Markdown preview side by side](docs/workspace.png)

[Build from source](docs/build.md) · [User guide](docs/commands.md) · [Keyboard shortcuts](docs/commands.md#window-controls) · [Linux guide](linux/README.md)

## Work in panes

- **Arrange your workspace.** Drag a divider to resize a split. Group terminals into tabs, float a pane above the grid or zoom it to fill the workspace. Each workspace holds up to nine panes.
- **Keep shells running.** Detach a session and reattach to the same processes later. Save a workspace as a template or recover a layout after a crash. Recovery opens fresh shells without replaying commands.
- **Inspect output.** Search scrollback, copy a selection, open a file at a line number or switch between plain text and rendered Markdown. Keep a scratchpad shell one shortcut away.
- **Automate work.** Send keystrokes to a named target, mirror live output, run background jobs, wait for exit codes and read logs after a pane closes. Scripts can query JSON, subscribe to events and report agent status.

## Choose a shell

| Platform | Shells | Desktop |
| --- | --- | --- |
| Windows x64 · 0.5.3 | Windows PowerShell, PowerShell 7, Command Prompt and WSL | ConPTY, Direct2D and DirectWrite with a GDI fallback |
| Linux x86-64 · 0.6.0 | Bash, sh, Zsh and Fish | Linux PTYs, SDL2, Cairo and Pango on X11 or Wayland |

[Build for Windows](docs/build.md#windows-x64) or [build for Linux](docs/build.md#linux-x86-64). Run `bloodmux.exe` on Windows or `./bloodmux` on Linux to open the default session. Blood is only needed for building. On Windows, keep the `wsl` folder beside the executable so WSL panes can call the Windows host.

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
