# Bloodmux 0.6.1 for Linux x86-64

Bloodmux provides tiled and floating terminals, tabs and named workspaces in one desktop window. Each session runs as a Linux process with its own pseudoterminals and local control socket. The executable runs without Windows, WSL, a Blood compiler or a running tmux server.

For a coding agent, open `skills/bloodmux/SKILL.md` in the archive or `/usr/share/bloodmux/skills/bloodmux/SKILL.md` after installing the Debian package. Keep the entire skill folder together.

## Run the Linux build

The initial target is Ubuntu 24.04 x86-64 with X11 or Wayland. The desktop needs SDL2, Cairo, Pango and DejaVu fonts. On Ubuntu, install any missing runtime packages with

```bash
sudo apt install libsdl2-2.0-0 libcairo2 libpango-1.0-0 libpangocairo-1.0-0 fonts-dejavu-core libdecor-0-plugin-1-cairo
```

Extract the archive and start the executable from the extracted directory.

```bash
tar -xzf Bloodmux-Linux-x86_64.tar.gz
cd linux-x86_64
./bloodmux --version
./bloodmux
```

The default session is `main`. A second launch shows its existing window. Bash is the default shell. The shell picker also offers `/bin/sh`, `/usr/bin/zsh` and `/usr/bin/fish`. Install Zsh or Fish separately to use those profiles. Jobs and pipe commands run under `/bin/sh -c`. Terminal panes inherit `BLOODMUX_SESSION`, `BLOODMUX_PANE` and `BLOODMUX_EXE`. Bloodmux puts its directory on the child process PATH. Your shell startup files and system PATH stay unchanged.

| Action | Control |
| --- | --- |
| Open the menu or split a pane | Alt+P or Alt+Enter |
| Make a workspace or tab | Ctrl+Shift+N or Ctrl+Shift+T |
| Change workspace or tab | Ctrl+Tab or Alt+PageUp / PageDown |
| Resize a split | Drag its divider or use Alt+Shift+arrow |
| Float a pane | Alt+Space, then drag the title or edges |
| Find in the focused pane | Ctrl+Shift+F |
| Copy a selection or paste | Ctrl+C or Ctrl+V. With no selection Ctrl+C interrupts the shell |
| Insert the viewer command or toggle Markdown | Ctrl+Shift+M |
| Show jobs or the scratchpad | Alt+J or Alt+S |
| Close the focused pane | Ctrl+F4, then confirm |
| Hide the session and keep the processes | Ctrl+B, then D |

## Control a session from another terminal

Open a second shell in the extracted directory. These commands start a hidden session, mirror the output of a named shell into a display-only pane and show the window. The quoted pipe command is evaluated by the host. The mirror receives subsequent output automatically.

```bash
./bloodmux new-session -d -s lab -n Build bash
./bloodmux split-window -hd -t lab:Build.0 empty
./bloodmux pipe-pane -t lab:Build.0 'bloodmux display-message -I -t lab:Build.1'
./bloodmux send-keys -t lab:Build.0 'printf "shell PID %s\\n" "$$"' Enter
./bloodmux attach-session -t lab
./bloodmux list-panes -sJ -t lab
./bloodmux detach-client -s lab
./bloodmux attach-session -t lab
```

Run `./bloodmux pipe-pane -t lab:Build.0` to stop mirroring. Detach and reattach preserve the live shell. `./bloodmux kill-session -t lab` ends the session and its processes. See `./bloodmux --help` for the supported tmux-style commands. Session names use up to 48 ASCII letters, digits, underscores or hyphens. Use `./bloodmux list-sessions` for discovery. Both endpoints verify the peer's effective user ID. Discovery uses `/proc/net/unix` and clients must share the host's network namespace.

Layouts and workspace templates live under `$XDG_STATE_HOME/bloodmux`, defaulting to `~/.local/state/bloodmux`. Following an unexpected exit, launching the default session offers layout recovery. To open a saved layout separately, run `./bloodmux recover-session -s recovered -t lab`. Recovery starts fresh shells and never replays commands. Bloodmux uses OSC 7 reports and the local shell's `/proc/<pid>/cwd` for directory inheritance. Use `-c /absolute/path` to override it.

## Display and WSL

SDL2 handles the window, keyboard, mouse and system clipboard. Cairo and Pango render text and controls on the CPU. To select a backend explicitly, start the host with `SDL_VIDEODRIVER=x11 ./bloodmux` or `SDL_VIDEODRIVER=wayland ./bloodmux`. If Wayland window decorations are missing, install the libdecor plugin or use X11. A host started with `SDL_VIDEODRIVER=dummy` is useful for automated CLI tests and cannot show a desktop window.

Validation used Ubuntu 24.04 under WSLg. Real windows opened and reattached with both drivers. The private Wayland test environment lacked a decoration plugin. Clipboard and mouse event tests ran on SDL's isolated dummy driver so the desktop clipboard was left alone. Standalone Linux desktop environments have not yet been tested.

In WSL, invoke the Linux binary by its explicit path to target native sessions. To control the Windows host, use the Windows executable by its absolute mounted path, for example `/mnt/c/Tools/Bloodmux/bloodmux.exe list-sessions`. The Windows distribution's `wsl/bloodmux` launcher still works inside its WSL panes. Both session namespaces can contain the same name. Neither binary installs a tmux alias.

## Build and verify from source

Use Blood 0.0.26 for Linux x86-64 with Clang and the system development packages. From the repository root run

```bash
sudo apt install build-essential clang libsdl2-dev libcairo2-dev libpango1.0-dev libglib2.0-dev
bash linux/build.sh test
bash linux/build.sh build
bash linux/verify.sh
bash linux/build.sh package
```

The build stages the common Blood sources, locked dependencies and Linux backend under the user cache. Set `BLOODMUX_BUILD_DIR` to override the staging directory. The Linux release is written to `dist/linux-x86_64/bloodmux`. The package command also writes `dist/Bloodmux-Linux-x86_64.tar.gz` and its SHA-256 checksum.

`verify.sh` exercises real PTYs and starts unique temporary sessions. It runs headlessly by default. Set `SDL_VIDEODRIVER=x11` or `wayland` to show its attach steps. From WSL, `bash linux/verify.sh ./bloodmux.exe` runs the shared scenarios against a Windows build. The Windows app briefly appears during this check. In both cases the harness closes only the sessions it creates.
