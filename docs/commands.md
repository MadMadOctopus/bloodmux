# Bloodmux user guide

[Workspaces](#named-workspaces) · [Layouts](#save-and-restore-a-layout) · [Job control](#jobs-and-agent-status) · [Preview](#preview-a-file) · [Pipes](#stream-one-pane-into-another) · [Shortcuts](#window-controls)

The same command names and pane targets work on Windows and Linux. Most examples use PowerShell. See the [Linux guide](../linux/README.md) for Bash examples, POSIX paths and desktop requirements. Run `bloodmux --help` for the commands available in your build.

## Windows

PowerShell, WSL, PowerShell 7 and Command Prompt run through ConPTY. The following examples use Windows shell syntax unless marked otherwise.

Open **bloodmux.exe** for the default session, `main`. Use `bloodmux` in PowerShell and WSL panes. Both use the same Windows CLI and support tmux-style options. Native `tmux` stays available under its own name by default.

Keep the `wsl` folder beside `bloodmux.exe`. Its small POSIX launcher forwards arguments and standard input to the executable through WSL interop. Bloodmux sets the search path and session variables for its child processes. It leaves shell profiles and system PATH untouched.

### PowerShell 7

Select **PowerShell 7** in the shell picker or run `bloodmux new-tab pwsh`. Bloodmux uses `pwsh.exe` on the inherited PATH and also looks for it under `PowerShell\7` in Program Files, the current user's LocalAppData\Programs folder, the Bloodmux executable folder, and LocalAppData\Bloodmux. These extra paths apply to the Bloodmux process and its child shells.

PowerShell 7 is a separate runtime. For a portable setup, extract the complete [Microsoft PowerShell x64 ZIP](https://github.com/PowerShell/PowerShell/releases/latest) so that `PowerShell\7\pwsh.exe` sits under the folder containing `bloodmux.exe`. Start a new session after adding the runtime. The Windows PowerShell profile continues to use `powershell.exe`.

## Check the version

Press **Alt+P** to see the version at the top of the command menu. In a PowerShell or WSL pane, run `bloodmux version` to ask the current session. From another terminal, use `bloodmux version -t dev` for a named session. Scripts can read the version number alone with `bloodmux display-message -p '#{version}'`.

`bloodmux --version` or `bloodmux -V` prints the local executable's version even when no session is open. The executable and a running session can have different versions if you use multiple portable copies.

## Try it from PowerShell

Run these commands from the project directory. The example opens one PowerShell pane and one WSL pane in session `dev`. WSL uses the default installed distribution.

```powershell
.\bloodmux.exe new-session -d -s dev
.\bloodmux.exe split-window -h -t dev:0.0 wsl
.\bloodmux.exe attach-session -t dev
.\bloodmux.exe list-panes -t dev
```

From the PowerShell pane, send a command to the WSL pane. This also works in scripts. No focus change or dialog is required.

```powershell
bloodmux send-keys -t dev:0.1 'echo hello from PowerShell' Enter
bloodmux capture-pane -p -t dev:0.1
```

From WSL, send a command back.

```bash
bloodmux send-keys -t dev:0.0 'Write-Output "hello from WSL"' Enter
```

Use `-l` for literal text, including the word `Enter`. Without `-l`, the recognized keys include `Enter`, `Return`, `Space`, `Tab`, `Escape`, `BSpace`, `DC`, arrow keys, `Home`, `End` and `C-a` through `C-z`. Key arguments concatenate without extra spaces. Put `--` before text starting with a dash. A successful send means the pseudoterminal accepted the input. A shell may still be processing it when you capture the screen.

## Named workspaces

The **left sidebar** lists the workspaces in the current session. Each tile has its own tab row. **+ Tab** adds a terminal to that tile and **Split pane** creates a side-by-side or stacked tile. Both open the shell picker. Click the session name or logo to collapse the sidebar. On narrow windows it automatically uses a compact numbered list. Hover over a number to see the full workspace name in the status bar.

A session owns one desktop window. Within it, a **workspace** corresponds to a [tmux window](https://man.openbsd.org/tmux.1#WINDOWS_AND_PANES). Each workspace owns its own split tree, focused pane, zoom and floating positions. Background shells and pipes keep running. A green dot marks new output in an inactive workspace.

| Action | Mouse or keyboard |
| --- | --- |
| New workspace | **+ Workspace**, Ctrl+Shift+N or Ctrl+B then C. Enter a name, or leave it blank for an automatic name, then pick a shell. |
| Find a workspace | Click **Workspaces** or press Ctrl+B then W. Type part of the name or index, then use Up, Down and Enter. |
| Switch | Click a workspace in the sidebar, use Ctrl+Tab / Ctrl+Shift+Tab, or press Ctrl+B then N / P. |
| Select by number | Ctrl+B then 0 through 9. Alt+0 through Alt+8 still select panes. |
| Return to the last workspace | Ctrl+B then L |
| Rename | Double-click the workspace name, choose **Rename workspace** in the menu, or press Ctrl+B then comma. Typing replaces the selected name. |
| Move a running pane | Alt+drag to another workspace in the sidebar, choose **Move pane to…** in the menu or use Alt+Shift+M to pick a destination. |
| Close a workspace | Choose **Close workspace** in the menu or press Ctrl+B then & and confirm. |

Run these examples in a pane of the `dev` session. The first workspace starts as `Shell` unless you supply `new-session -n name`. Create a background workspace with `-d` and keep the current view while sending commands to it.

```powershell
bloodmux rename-window -t dev:0 Editor
bloodmux new-window -d -n Build -t dev: powershell
bloodmux split-window -hd -t dev:Build.0 wsl
bloodmux send-keys -t dev:Build.1 'echo hello from WSL' Enter
bloodmux list-windows -t dev
bloodmux list-panes -s -t dev -F '#{window_name} #{window_index}.#{pane_index} #{pane_id}'
bloodmux capture-pane -p -t dev:Build.1
bloodmux select-window -t dev:Build
bloodmux last-window -t dev
```

To follow output from a running pane, create a display-only workspace with `-E`. Moving the source keeps its terminal process, history, stable ID and pipe. In this example the moved pane keeps its connection to Logs.

```powershell
bloodmux new-window -dE -n Logs -t dev:
bloodmux pipe-pane -O -t dev:Build.1 'bloodmux display-message -I -t dev:Logs.0'
bloodmux move-pane -h -s dev:Build.1 -t dev:Editor.0
```

- `session:window.pane` accepts a window name, numeric index or stable `@ID`. Within a session use `:Build.1` or `:1.1`. An omitted window selects the current one. For a bare name matching a session, use a leading colon to explicitly target a workspace. A bare number targets a pane for `send-keys` and a workspace for `select-window`.
- Workspace names are unique and case-sensitive within the session. They may contain spaces. Quote them in the shell. Keep names to 96 UTF-8 bytes and avoid `:`, `.`, control characters and leading `%`, `@` or `=`. Use `:=123` to select a workspace literally named `123`.
- New windows use the first free index unless you specify a location such as `-t dev:5`. Closing a workspace leaves other indices unchanged. Use `new-window -S -n Build` to reuse a named workspace, and `-P -F '#{window_id}'` to return its stable ID.
- `next-window`, `previous-window`, `last-window`, `select-window -t :name`, `rename-window -t :name new-name` and `kill-window -t :name` work within the current session. The aliases `neww`, `lsw`, `selectw`, `renamew`, `killw`, `next`, `prev`, `last`, `movep` and `joinp` are available.
- `move-pane` and `join-pane` move a pane between workspaces of one session. Use `-h` to split right, `-v` to split below and `-d` to keep focus where possible. Each workspace holds up to nine panes. Moving or closing the last pane removes its workspace.
- Closing the last workspace ends the session. Closing the native window or running `kill-session` ends **every** workspace in that session. Use `detach-client` to keep them running. Command-line close operations are immediate.

## Automatic recovery

Opening **bloodmux.exe** returns to a running session. After a normal close, the next launch starts fresh without a dialog. After an unexpected exit with a valid automatic layout, choose **Recover** (Enter) or **Fresh** (Esc). Recovery starts new shells and never replays commands or restarts jobs. Use `bloodmux new-session -R -s main` to request the prompt explicitly, even after a clean exit.

Bloodmux keeps each session's automatic copy in `%LOCALAPPDATA%\Bloodmux\sessions\auto-<session>.json`. Bloodmux checks the layout 750 ms after changes settle, every 30 seconds and on shutdown. It writes changes atomically and retains the last different valid layout in `.previous`. A damaged primary falls back to that copy. Quick saves and manual exports use separate files. Set `BLOODMUX_AUTOSAVE=0` before starting a host to disable automatic writes and prompts.

```powershell
# Ask about recovery when starting a named session
bloodmux new-session -R -s dev

# Recover dev into a separate session and leave dev alone
bloodmux recover-session -t dev -s review

# Open the previous layout in a detached session
bloodmux recover-session -p -d -t dev -s older
```

With no `-t`, `recover-session` reads the automatic layout for the destination name. An existing destination is protected. Use `new-session` without `-R` for an intentional fresh start.

## Save and restore a layout

Press **Ctrl+Shift+S** to save the current session. **Ctrl+Shift+O** opens its latest quick save in a separate window. Give the copy a new session name. The original stays open. These actions are also in the Alt+P menu. Quick saves go to `%LOCALAPPDATA%\Bloodmux\sessions\layout-<session>.json`. Saving again replaces that file.

For a portable project layout, use an explicit path. Run these commands in PowerShell in a Bloodmux pane.

```powershell
bloodmux save-session -t dev .\dev.json
bloodmux restore-session -d -s restored .\dev.json
bloodmux attach-session -t restored
```

Omit the path to use the quick save for the specified session name. `save-session -p` prints JSON. Without `-d`, restore opens a visible window. A live session with the same name is protected. Use `attach-session` to return to a detached session with its processes still running.

A layout contains workspace names, pane IDs, titles, shell profiles, working directories, split proportions, tab groups, floating rectangles, zoom and focus. Restore starts **fresh shells**. The directory comes from the shell's OSC 7 or OSC 1337 report when available, otherwise from the startup directory. Use `-c` on `new-session`, `new-window`, `split-window` or `new-tab` to set it explicitly. Use a Windows directory for Windows shells and an absolute Linux path or `~` for WSL. Only restore trusted files. Directory names and titles may contain private information.

The file omits command lines, history, paste buffers, pipes, hooks and live agent states. Job slots reopen as ordinary Command Prompt panes. File preview and stream slots reopen empty. Limits are 64 workspaces, 128 panes overall, nine per workspace and 262,143 bytes per snapshot.

## Workspace templates and scratchpad

Open **Alt+P** and type **template**. Save one workspace, then open the template by name to add a new workspace with fresh pane IDs. Loading leaves the other workspaces running. If the original name is in use, Bloodmux adds a number. Templates use the same fresh-shell rules as saved layouts and live under `%LOCALAPPDATA%\Bloodmux\templates`.

```powershell
bloodmux save-template -t :Build 'Build and logs'
bloodmux list-templates
bloodmux load-template -d -n Review 'Build and logs'
```

Use `-f` on save to replace a template and `-d` on load to keep focus in the current workspace. Omit `-t` on save to capture the current workspace.

Press **Alt+S** to pick a shell for a temporary scratchpad. Use **Alt+S**, **Hide** or a click outside to return to the workspace. The shell keeps running. Reopen it with **Alt+S** and use `exit` to end it. From the CLI, `bloodmux scratchpad cmd` starts Command Prompt and `bloodmux scratchpad` toggles it. Each session has one scratchpad outside the tile layout and saved files.

## Directories and selected text

New tabs, splits, workspaces and the scratchpad inherit the source pane’s reported folder or its starting directory. Windows shells share Windows paths and WSL panes inherit from WSL panes. If the folder is incompatible or fails to open, Bloodmux tries the shell default. Explicit `-c` takes priority. A shell that does not report directory changes may still show its initial folder after `cd`.

```powershell
bloodmux display-message -p -t %1 '#{pane_current_path}'
bloodmux read-selection -t %1
```

`read-selection` writes the selected text, or nothing if there is no selection. It leaves the selection, active pane, paste buffer and Windows clipboard alone.

## Pane layout, tabs and history

Use **Alt+Arrows** to focus a neighbor, **Alt+Shift+Arrows** to move a divider and **Ctrl+Alt+Arrows** to swap with a neighbor. With the Ctrl+B prefix, use an arrow for focus, Ctrl+arrow for resize or `{` and `}` to swap with the previous or next pane. Right Alt remains available for AltGr.

Drop a pane with Alt+drag **in the center** of another tile to group them, or at an **edge** to split. Click **+ Tab** in a tile, press **Ctrl+Shift+T** or use **Alt+T** to open the profile picker. In narrow tiles the button shows **+**. Choose PowerShell, WSL, PowerShell 7 or Command Prompt. Tabs share their tile's rectangle, including in floating and zoomed views. Each terminal counts toward the nine-pane limit per workspace.

Click a tab, scroll over its header or press Alt+PageUp / Alt+PageDown to switch. Double-click a tab to rename it. Use **Ctrl+F4**, **Alt+W** or the selected tab's **×** to close it with confirmation. Alt+Shift+T splits a tab out. Alt+Space floats the current pane. Repeat on another pane for multiple floats. Click an overlapping float to bring it forward.

```powershell
bloodmux select-pane -L
bloodmux resize-pane -R 5
bloodmux select-pane -T 'Build output'
bloodmux swap-pane -s %0 -t %1
bloodmux group-pane -s %1 -t %0
bloodmux new-tab -t %0 wsl
bloodmux select-tab -p
bloodmux ungroup-pane -t %1
bloodmux float-pane -t %1
```

Swap and group work within one workspace. Use `move-pane` to move a running process between workspaces. Use `-L`, `-R`, `-U` or `-D` for directions. Resize amounts are in columns or rows. `selectp`, `resizep`, `swapp`, `splitw` and `capturep` are aliases.

**Ctrl+Shift+F** or Ctrl+B then `[` searches the current terminal and its history. The search bar opens inside that tile’s header and leaves the terminal rows visible. Drag its dotted grip to reposition it anywhere in the window. Double-click the grip to dock it again. Each new search starts docked to the pane being searched. Select text first to seed the search. Use Enter / Shift+Enter, the arrow buttons or F3 / Shift+F3 to cycle. Ctrl+C copies the selected query text, or the current terminal match if the query has no selection. Esc closes search. Search is literal and folds ASCII case.

```powershell
bloodmux find -t %1 'error'
bloodmux capture-pane -p -S -100 -E -1 -t %1
bloodmux capture-pane -pJ -S - -t %1 > .\full-log.txt
```

The first capture reads the last 100 rows before the screen. Row zero is the top live row. `-S -` starts at the oldest available line and `-E -` ends at the bottom. `-J` joins soft wraps. Large captures use multiple messages with a consistent snapshot.

## Jobs and agent status

Open **Alt+P**, type **job** or **Markdown**, and choose the action. **Alt+J** lists background jobs and panes with explicit agent status. Filter by name, ID or state, preview the last five lines and press Enter to visit the pane. A blue workspace dot means waiting for input, amber means running, red means failed and green means completion or new output.

```powershell
bloodmux run-shell -b -n Tests 'echo running tests && ver'
bloodmux list-jobs -J | ConvertFrom-Json
bloodmux capture-pane -pJ -S - -t :Tests.0
bloodmux markdown -h .\README.md
```

`run-shell -b` creates a background workspace, runs the command once through Windows `cmd.exe /d /s /c` or Linux `/bin/sh -c` and keeps the terminal and exit code available. Use `-c` for the working directory and `-P` to print the target. A job belongs to the session. Detaching preserves it. Closing its pane stops it.

For scripts, ask for a stable pane ID. The following example deliberately exits with code 17.

```powershell
$job = bloodmux run-shell -bP -F '#{pane_id}' -n Check 'echo finished && exit /b 17'
$code = bloodmux wait-job -t $job -T 30
$status = $LASTEXITCODE
bloodmux job-log -t $job -r dashboard
bloodmux kill-pane -t $job
bloodmux job-history -J | ConvertFrom-Json
bloodmux job-log -t $job -r reviewer
```

`wait-job` blocks the calling client. Omit `-T` to wait indefinitely, or use `-T 0` to check immediately. On completion it prints the job exit code and returns that code for values 0–255, or 1 for larger values. A timeout returns 124 with a diagnostic on stderr and empty stdout. A command that exits with 124 prints `124`. Timing out leaves the job running. Closing a running job stops it and a waiter returns 129.

`job-log` returns retained text without terminal formatting. Give each consumer its own `-r` name to read only new output. Omit it to reread everything retained. Each job keeps up to 128 KiB and 32 reader positions. A marker signals discarded output. The session retains the last 32 closed jobs in memory. Use their `%ID` for logs and exit codes after closing a pane. Ending the session clears this history.

An agent or wrapper can report its own activity through pane options. Supply the stable pane ID so status updates continue to target the correct pane after a focus change. In PowerShell, run the following from the pane you want to track.

```powershell
bloodmux select-pane -t $env:BLOODMUX_PANE -T Review
bloodmux set-option -p -t $env:BLOODMUX_PANE @agent-state waiting
bloodmux show-options -pv -t $env:BLOODMUX_PANE @agent-state
bloodmux set-option -p -t $env:BLOODMUX_PANE @agent-state off
```

Use `"$BLOODMUX_PANE"` in WSL or a Linux shell. States are `running`, `waiting`, `done`, `failed` and `off`. Bloodmux does not infer agent state by reading terminal text.

## Preview a file

At an empty shell prompt press **Ctrl+Shift+M**. Bloodmux inserts `bloodmux markdown -h ` with a trailing space and leaves it on the command line. Type part of a filename, use your shell’s normal Tab completion and press Enter when ready. The shortcut inserts text at the current cursor, so use it when the shell is accepting commands.

In the preview pane, **Ctrl+Shift+M** switches between Markdown and plain text. The status bar shows the current mode. Files ending in `.md` or `.markdown` start in Markdown mode regardless of capitalization. Other text files open literally. A manual choice belongs to that preview and survives resizing and file updates. The file on disk stays unchanged.

**Ctrl+Alt+M** remains an alternate shortcut when available. Other applications may reserve it system-wide. Both actions are also available under **Alt+P** as **Insert preview command** in a shell and **Toggle Markdown rendering** in a viewer.

To browse without typing a command, open **Alt+P** and choose **Preview file · Markdown or text**. Start typing the name, or leave the field empty to cycle through everything in the folder shown.

- Press **Tab** for the next match or **Shift+Tab** for the previous match. The list wraps and also includes directories. The **Next** and **Previous** buttons do the same thing.
- Press **Enter** on a folder to browse inside it, or continue typing after its path separator. Type or delete characters to start a new search. Spaces in this field need no quoting.
- Press **Enter** on a file to open it in a new split. An optional `:42` suffix jumps to that source line. If the file cannot be opened, correct the path in place.

The dialog uses the pane’s reported directory, a recognized default prompt, or its launch directory. In another preview it uses that file’s folder. For custom prompts that do not report directory changes, check the displayed folder or use the shell shortcut. In WSL, use a mounted Windows drive such as `/mnt/c/Projects` or a Windows drive path.

```powershell
bloodmux markdown -h .\README.md
bloodmux view -h '.\My Notes.txt:42'
bloodmux view .\package.blood
```

`view` is an alias for `markdown`. Both open regular local UTF-8 text files up to 256 KiB. The preview reloads after edits and keeps its last readable version while the file is unavailable. Binary files and network shares are unsupported.

**Ctrl+click** an HTTP or HTTPS address in a terminal pane to open it in the default browser. Ctrl+click `README.md:42` to open a Markdown split positioned at source line 42. For spaces use a quoted path such as `"C:\My Project\notes.md":42`. Ordinary clicks and printed output alone do not open links. File references resolve relative to the pane's Windows directory, the current document's folder in a preview, or the launch folder in a stream. Use a local drive path from WSL. The CLI also accepts `bloodmux markdown -h '.\My Notes.md:42'`. Line numbers start at one.


## Live settings, structured output and events

Copy [bloodmux.conf.example](../bloodmux.conf.example) to a writable file, then load it. Changes are reread about once per second. Invalid edits keep the previous configuration. A successful load replaces the session's custom options, bindings and hooks. To load settings at startup, set `BLOODMUX_CONFIG` to the absolute filename before starting a new session.

```powershell
Copy-Item .\bloodmux.conf.example .\my-bloodmux.conf
bloodmux source-file .\my-bloodmux.conf
bloodmux set-option -g @resize-step 5
bloodmux bind-key -n M-h select-pane -L
bloodmux bind-key f find
bloodmux list-keys
bloodmux unbind-key -n M-h
bloodmux show-options
```

`bind-key` uses the Ctrl+B prefix by default. `-n` makes a direct shortcut. Modifiers are `C-`, `M-` and `S-` for Ctrl, Alt and Shift. Removing a custom binding reveals the built-in behavior. The file accepts one setting per line, whole-line comments and quoted arguments. Options include `@accent` (hex RGB), `@resize-step` (1–100 cells), `@show-hints` and `focus-follows-mouse` (on or off). Config files are limited to 64 KiB.

```powershell
bloodmux list-windows -J | ConvertFrom-Json
bloodmux list-panes -sJ | ConvertFrom-Json
bloodmux list-panes -s -F '#{pane_id} #{pane_title} #{pane_status} #{history_size}'
bloodmux set-hook -g job-exited 'display-message Job #{hook_pane} exited with status #{hook_status}'
bloodmux show-hooks
bloodmux events
bloodmux subscribe 5
```

`events [after-sequence]` returns up to 512 recent events as newline-delimited JSON. `subscribe [count]` follows future events, polling every 150 ms until the count is reached or the client exits. Both accept `-t session`. Each record has `seq`, `name`, `window_id`, `pane_id`, `status` and monotonic `time_ms`. The event log excludes terminal text and job commands.

Hooks can display messages and change focus. They support `#{hook}`, `#{hook_window}`, `#{hook_pane}` and `#{hook_status}`. Use `set-hook -gu job-exited` to remove one. Available event names include `window-created`, `window-closed`, `window-renamed`, `window-selected`, `layout-changed`, `pane-created`, `pane-closed`, `pane-moved`, `pane-renamed`, `pane-selected`, `pane-exited`, `job-started`, `job-exited`, `agent-waiting` and the other agent states, `client-attached` and `client-detached`. Hooks do not run shell commands or trigger recursive hooks.

## Windows rendering

The default renderer draws the first terminal frame with GDI. A short-lived Blood thread creates the hardware Direct2D target while the window continues accepting mouse, keyboard, shell and CLI activity. The UI thread switches to Direct2D and DirectWrite as soon as the device is ready, even if the terminal is quiet. The command-line client and sessions started detached skip graphics setup.

Only the selected workspace keeps a drawn copy of its terminal text. A bounded cache holds up to 256 DirectWrite layouts. After five continuous seconds detached or minimized, the host releases the graphics device, DirectWrite fonts, cached layouts and pane snapshots. A quick switch back reuses the existing device. Restoring the window rebuilds them from live terminal state. Shells, scrollback and selection survive the transition.

From a PowerShell pane, check which renderer last painted the host window.

```powershell
bloodmux display-message -p '#{renderer}'
```

The normal result is `direct2d-hardware`. During startup you may see `gdi-starting`. A host waiting for its first paint or suspended after releasing graphics reports `pending`. If hardware initialization or recovery fails, the host switches to `gdi-fallback` for the rest of the session.

Set `BLOODMUX_RENDERER` **before starting a new session**. Attaching to an existing host keeps its setting. In a fresh PowerShell terminal, use these commands to try each path.

```powershell
$env:BLOODMUX_RENDERER = 'gpu'
.\bloodmux.exe new-session -s hardware
$env:BLOODMUX_RENDERER = 'gdi'
.\bloodmux.exe new-session -s compatibility
Remove-Item Env:BLOODMUX_RENDERER
```

Use the default setting to measure normal startup. Set `gpu` to require hardware from the first paint and skip the early GDI frame. If hardware rendering fails even after recovery, this mode exits with an error. Use `gdi` to force the compatibility renderer. Leave the variable unset for everyday use.

## Command names and optional aliases

The name `bloodmux` works without the `.exe` suffix in either shell. An explicit target such as `dev:0.1` works across sessions. Inside a pane, `bloodmux send-keys -t 1 'echo hello' Enter` targets pane 1 of the current workspace. Bloodmux exports `BLOODMUX_SESSION` and `BLOODMUX_PANE` and leaves native tmux variables alone.

For a temporary `tmux` alias, run the command for your shell. Close the shell or run the undo command to go back. The alias takes precedence over an installed tmux for that shell only.

| Shell | Enable | Undo |
|---|---|---|
| PowerShell | `Set-Alias tmux bloodmux` | `Remove-Item Alias:tmux` |
| Bash or Zsh | `alias tmux=bloodmux` | `unalias tmux` |
| Command Prompt | `doskey tmux=bloodmux $*` | `doskey tmux=` |

Use `bloodmux` in scripts and pipe commands since interactive aliases are local to a shell. On upgrade, move aside the old Bloodmux compatibility copy of `tmux.exe` if you still have one beside the app. Keep any independent installation of tmux.

### Outside Bloodmux

For ordinary PowerShell, put `bloodmux.exe` on your user PATH or invoke it by path. On this machine `~\.local\bin\bloodmux.exe` is a hard link to the project executable. If a rebuild deletes and recreates the file, refresh that link.

For an ordinary WSL login shell, link the launcher from the project directory on the mounted Windows drive. The destination must be on your WSL PATH. This setup is already in place on this machine.

```bash
mkdir -p "$HOME/.local/bin"
ln -sT "$PWD/wsl/bloodmux" "$HOME/.local/bin/bloodmux"
bloodmux --help
```

The link points to the project, so update it if you move the folder. WSL needs Windows interop enabled and execute access to the launcher.

## Stream one pane into another

The following uses the [tmux pipe-pane and display-message syntax](https://man.openbsd.org/tmux.1#pipe-pane). In the PowerShell pane of the session above, create an empty pane, connect it to WSL output, and send two commands.

```powershell
bloodmux split-window -v -d -t dev:0.1 empty
bloodmux pipe-pane -O -t dev:0.1 'bloodmux display-message -I -t dev:0.2'
bloodmux send-keys -t dev:0.1 'echo first' Enter
bloodmux send-keys -t dev:0.1 'echo second' Enter
```

If your PowerShell version drops empty arguments to native programs, replace `''` with `empty`. New output continues to flow until you disconnect it.

```powershell
bloodmux pipe-pane -t dev:0.1
```

- `pipe-pane -O` passes **new** terminal output to a command's standard input. This is the default direction. The stream includes prompts, echoed input and terminal control sequences. Existing screen contents are available separately with `capture-pane -p`.
- `display-message -I` reads standard input into a display-only pane. The receiver can belong to another session. Use the full target, for example `logs:0.0`. The receiver resolves a numeric index to a stable pane ID at connection time.
- `pipe-pane -I` feeds a command's standard output directly to the selected shell as keystrokes. `-IO` enables both directions. Only connect trusted output to an interactive shell. Newlines can run commands. Avoid connections that echo input back to their source.
- `-o` toggles an existing pipe. Each source has one pipe at a time. A stalled receiver can stop the pipe after 4 MiB of queued output.
- On Windows, the pipe command runs under `cmd.exe /d /s /c`, including when the CLI is started from WSL. To run a Linux utility in that command, invoke `wsl.exe`. Native Linux hosts run pipe commands with `/bin/sh -c`.

## Addressing and session control

This implements a subset of the [tmux command interface](https://man.openbsd.org/tmux.1). Window and pane indices start at zero. `dev:0.1` means session `dev`, window 0, pane 1. `dev:` refers to the active pane in that session. `1` and `%1` use the current session. A pane index can change on close. A `%` ID stays fixed for the life of the pane and is local to its named session.

```powershell
bloodmux ls
bloodmux has-session -t dev
bloodmux list-panes -t dev -F '#{pane_id} #{session_name}:#{window_index}.#{pane_index}'
bloodmux display-message -p -t dev:0.1 '#{pane_id}'
bloodmux select-pane -t dev:0.0
bloodmux resize-pane -Z -t dev:0.0
bloodmux detach-client -s dev
bloodmux attach-session -t dev
```

`new-session -d` creates a hidden window. Detaching hides a session and keeps its processes running. Closing a window or running `kill-session -t dev` ends its processes. `kill-pane -t dev:0.1` ends just one pane. Session names use 1–48 ASCII letters, numbers, hyphens or underscores. Names are case-insensitive on Windows. On Windows, each session listens on a named pipe restricted to its owner. Linux session names are case-sensitive and the host and client check user IDs on the local Unix socket. Programs running under the same account can operate the sessions.

`split-window` supports `-h` (right), `-v` (below), `-d` (keep focus), `-P` (print target), `-F` and `-t`. The last argument selects `powershell`, `wsl`, `pwsh` or `cmd` on Windows, and `bash`, `sh`, `zsh` or `fish` on Linux. Use `empty` on either platform for a display-only pane. `capture-pane` without `-p` updates the session buffer. `set-buffer` and `paste-buffer` use the same buffer.

## Window controls

| Action | Gesture |
| --- | --- |
| Split the active tile | Click **Split pane**, press Alt+Enter or Alt+O, then choose a shell |
| Split in a specific direction | Alt+R for right or Alt+D for down, then choose a shell |
| Open WSL directly | Alt+Shift+Enter |
| Resize | Drag a divider or press Alt+Shift+Arrow |
| Swap with a neighbor | Ctrl+Alt+Arrow |
| Rename a pane | Alt+Shift+R |
| New tab | **+ Tab**, Ctrl+Shift+T or Alt+T |
| Split tab out | Alt+Shift+T |
| Switch tabs in one tile | Alt+PageUp / Alt+PageDown |
| Search terminal history | Ctrl+Shift+F |
| Jobs and agents | Alt+J |
| Toggle scratchpad | Alt+S |
| Save or open a workspace template | Alt+P, then type template |
| Open a URL or Markdown reference | Ctrl+click |
| Preview file by name | Alt+P, then Preview file. Tab and Shift+Tab cycle matches. |
| Insert preview command in shell / toggle Markdown in preview | Ctrl+Shift+M |
| Save / restore a layout | Ctrl+Shift+S / Ctrl+Shift+O |
| Move | Alt+drag to an edge for a split or to the center for tabs |
| Focus | Click a pane or tab, Alt+Arrow, Alt+0 through Alt+8, or Alt+N |
| Float or return to the tiled layout | Alt+Space |
| Move a floating pane | Drag its title bar, or hold Alt and drag inside it |
| Resize a floating pane | Drag any edge or corner |
| Zoom and restore | Alt+F |
| Copy | Drag to select text, then right-click or press Ctrl+C or Ctrl+Shift+C |
| Interrupt a command | Ctrl+C with no selection |
| Paste | Ctrl+V, Ctrl+Shift+V or Shift+Insert in PowerShell and WSL |
| Scroll history | Mouse wheel or Shift+PageUp/PageDown |
| Send selected or typed text | Alt+M, Tab for target, Enter to insert or Ctrl+Enter to run |
| Command menu with Copy and Paste | Right-click without a selection, Shift+right-click, Alt+P or Ctrl+Shift+P |
| Close focused pane | Ctrl+F4 or Alt+W, then Enter to confirm or Esc to cancel |

In Bloodmux text fields, click to place the caret, drag to select, or double-click a word to select it. Ctrl+Left/Right moves by word. Ctrl+Shift+Left/Right extends or shrinks the selection by word. Letters, digits and underscores stay together, so double-clicking `build_log2` in `build_log2.txt` selects just `build_log2`.

Shift+click, Shift+Left/Right and Shift+Home/End extend the selection. Ctrl+A selects all. Ctrl+C, Ctrl+X and Ctrl+V copy, cut and paste. Backspace and Delete both remove selected text. With no selection they erase the character before or after the caret, respectively. The caret follows the Windows blink setting and disappears when the window loses focus.

Click a dialog button or use the shortcut shown on it. **Esc** dismisses the dialog. In the Send dialog, **Change pane** cycles through targets, **Insert** pastes the text, and **Insert and run** also sends Enter. Drag off a button before releasing to cancel the click.

Right-click targets the pane under the pointer. Bloodmux asks for confirmation before pasting multiple lines or control characters. The window uses the desktop clipboard, separate from the session buffer used by `paste-buffer`.

The Ctrl+B prefix accepts `%`, `"`, `o`, `z`, `x`, `m` and `d` for right split, down split, next pane, zoom, close, send and detach. Both split shortcuts open the shell picker. Ctrl+B twice sends a literal Ctrl+B.

## Compatibility

Bloodmux implements a subset of tmux commands and its own configuration and session protocols. It cannot attach to a tmux server or load tmux plugins. Terminal mouse reporting, input methods, complex glyphs and some full-screen programs may differ from other terminals. On Windows, the fixed-pixel grid uses Consolas and Segoe UI. On Linux, Cairo and Pango draw the interface with DejaVu fonts.
