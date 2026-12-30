# Session lifecycle and recovery

## Choose the lifetime

| Goal | Action |
| --- | --- |
| Inspect an existing session | `bloodmux has-session -t dev`, then `bloodmux list-panes -sJ -t dev` |
| Add a workspace while keeping the current view | `bloodmux new-window -dP -t dev: -n Review -F '#{window_id}'` |
| Keep processes alive while hiding the desktop window | `bloodmux detach-client -s dev` |
| Return to live processes | `bloodmux attach-session -t dev` |
| Export the layout as JSON to stdout | `bloodmux save-session -p -t dev` |
| Start new shells in a saved layout | `restore-session` for an export or `recover-session` for an automatic snapshot |

Attaching and detaching change the visible UI. Use only when requested. A job already creates a workspace, so skip `new-window` when [running a background check](jobs.md) alone. Sessions share access with other processes under the same account. Isolation here protects a user's existing work from accidental changes.

## Create a disposable session

Pick an unused name of 1–48 ASCII letters, digits, hyphens or underscores. Windows is case-insensitive. Linux is case-sensitive. Create in a real project directory. Verify the client first using [host selection](hosts.md). These examples suppress automatic layout writes just for a disposable host. Keep the actual name and creation result until cleanup.

**Windows PowerShell**

```powershell
$session = 'agent_' + [guid]::NewGuid().ToString('N')
$created = $false
$prior = $env:BLOODMUX_AUTOSAVE
try {
    $env:BLOODMUX_AUTOSAVE = '0'
    bloodmux new-session -d -s $session -n Work -c (Get-Location).Path
    $created = $LASTEXITCODE -eq 0
} finally { $env:BLOODMUX_AUTOSAVE = $prior }
if (!$created) { throw 'Session creation failed. Do not clean up this name.' }
bloodmux list-panes -sJ -t $session
```

**Bash on native Linux**

```bash
session="agent_$$_${RANDOM}_${RANDOM}"
created=no
if BLOODMUX_AUTOSAVE=0 bloodmux new-session -d -s "$session" -n Work -c "$PWD"; then
  created=yes
  bloodmux list-panes -sJ -t "$session"
fi
```

Proceed only if creation succeeded and the expected workspace exists. For headless native tests prefix creation with `SDL_VIDEODRIVER=dummy`. WSL targeting the Windows host uses a Windows working directory and Windows environment. Pass overrides to the EXE with WSLENV if necessary. For persistent sessions leave autosave enabled.

### Cleanup

1. Check `list-windows -J`, `list-panes -sJ` and `list-jobs -J` for the exact session. Collect requested output before closing. Stop only your own pipes. If unexpected work has appeared, preserve it and report the conflict.
2. In a shared session, close only the pane or workspace created for this task, using an ID you recorded, for example `bloodmux kill-window -t dev:@2`. Closing the last pane removes its workspace. Closing the last workspace ends the session. Killing a running job interrupts it.
3. For a verified disposable session created by this task, use `if ($created) { bloodmux kill-session -t $session }` in PowerShell or `if [[ $created == yes ]]; then bloodmux kill-session -t "$session"; fi` in Bash. This ends **all** its processes immediately. Check `list-sessions` again after shutdown. Never use the sample `dev` as a cleanup default.

If a target is missing, check the host and session first. Resolve a new ID from fresh listings only when the intended target is unambiguous. Session names and IDs may be reused. A timeout after a write leaves its outcome uncertain. Do not assume ownership of a session found after failed creation.

## Export and recover

Work only with trusted layouts. They contain titles and directory paths that can be private. Use a new destination name and an unused export path in the host's filesystem. For example, on Linux with a writable private project directory:

```bash
bloodmux save-session -t dev "$PWD/dev-layout.json"
bloodmux restore-session -d -s review "$PWD/dev-layout.json"
bloodmux list-panes -sJ -t review
```

On Windows pass an absolute drive path to both commands. Without a filename, the commands use per-session quick saves. Automatic snapshots are separate. To recover `dev` into a fresh detached session choose one:

```sh
bloodmux recover-session -d -t dev -s recovered
bloodmux recover-session -pd -t dev -s older
```

The second command reads the previous automatic layout. Automatic state lives under `%LOCALAPPDATA%\Bloodmux` on Windows and `$XDG_STATE_HOME/bloodmux` (default `~/.local/state/bloodmux`) on Linux. A normal close starts fresh next time. An unexpected exit can trigger a recovery prompt. `new-session -R -s dev` explicitly requests the prompt.

Restore and recovery start **fresh shells**. Expect layouts, profiles, titles and directories, with no command replay, live jobs, scrollback or shell variables. Inspect the recovered panes before sending anything. Do not replay commands from history automatically.

## Workspace templates and scratchpad

```sh
bloodmux list-templates -t dev
bloodmux save-template -t dev:Build 'Build and logs'
bloodmux load-template -d -t dev -n Copy 'Build and logs'
bloodmux list-panes -sJ -t dev
```

Saving writes a persistent template. Use `-f` only to overwrite one intentionally. Loading starts a new workspace with fresh IDs. `bloodmux scratchpad -t dev` toggles the session's scratchpad, which is outside the saved layout. Hiding it leaves its process alive. A repeated toggle can undo the first operation.
