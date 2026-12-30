# Jobs, logs and agent status

Use a job for a noninteractive command whose completion matters. Use [pane input](panes.md) when a task needs an existing interactive shell, its unsaved state, or its profile. A job gets a new background workspace and its own host shell. It does not inherit an interactive pane's aliases, shell variables or last `cd`. Give `-c` an absolute working directory.

## Launch once and keep the returned ID

Use the session the user specified or an [isolated session](recovery.md) you created. Verify the target first. Substitute the actual project and command. The examples assume a live session named `dev`. Use an unused workspace name. Each example intentionally prints a diagnostic and exits with code 17.

**PowerShell controlling Windows**

```powershell
$session = 'dev'
$root = (Get-Location).Path
$name = 'check_' + [guid]::NewGuid().ToString('N').Substring(0,8)
$id = bloodmux run-shell -bP -t $session -n $name -c $root -F '#{pane_id}' 'echo check failed && exit /b 17'
if ($LASTEXITCODE -ne 0 -or $id -notmatch '^%[0-9]+$') { throw 'Check list-jobs before retrying' }
$target = "${session}:$id"
$printed = bloodmux wait-job -t $target -T 30
$code = $LASTEXITCODE
bloodmux job-log -t $target
[pscustomobject]@{ Target=$target; Printed=$printed; Status=$code }
```

Use a PowerShell session that allows inspecting nonzero native exits. If the calling harness throws on a failed native command, catch it and still retrieve the log. Save `$LASTEXITCODE` immediately. Do not store job IDs in PowerShell's read-only `$PID` or use `$Host` as a mutable variable.

**Bash controlling native Linux**

```bash
session=dev
name="check_$$_$RANDOM"
cmd='echo check-failed && exit 17'
id=$(bloodmux run-shell -bP -t "$session" -n "$name" -c "$PWD" -F '#{pane_id}' "$cmd") || exit 1
[[ $id =~ ^%[0-9]+$ ]] || exit 1
target="$session:$id"
code=0
printed=$(bloodmux wait-job -t "$target" -T 30) || code=$?
bloodmux job-log -t "$target"
printf 'target=%s printed=%s status=%s\n' "$target" "$printed" "$code"
```

Run this as a script or subshell so a failed guard cannot exit a user's interactive shell. For Bash in WSL controlling Windows, use the Windows client consistently, a Windows drive path for `-c` and cmd syntax such as `'echo check-failed && exit /b 17'`. Shell pipes and redirection inside the command belong inside the quoted argument.

## Interpret completion

- With `-bP -F '#{pane_id}'` successful launch prints a stable ID. Use `wait-job` for the result. If launch is uncertain, reconcile `list-jobs -J -t dev` by title, workspace and ID before submitting again.
- `wait-job -T 0` probes immediately. `-T N` bounds the wait in integer seconds. Without `-T` the client can wait indefinitely. A client timeout leaves the job running.
- A completed job prints its numeric exit code on stdout. The client returns the same code for 0–255 and 1 for a larger code. Code 124 **with printed 124** is a real program result. Status 124 with empty stdout and a timeout diagnostic on stderr means the deadline elapsed. A stopped job returns 129 with a diagnostic. Distinguish a printed 129 from that case too. Keep stdout and stderr separate.
- If the client reports a missing target or unavailable status, use `list-jobs -J -t dev` and `job-history -J -t dev`. A failed query is not proof of a failed job. Do not rerun the job to obtain a better diagnostic.

## Read logs without consuming another reader's progress

Examples below assume the returned ID was `%7`. Use the actual ID.

```sh
bloodmux job-log -t dev:%7
bloodmux job-log -t dev:%7 -r reviewer_48
bloodmux job-log -t dev:%7 -r reviewer_48
bloodmux job-history -J -t dev
```

The first command reads all retained text. A named reader gets the retained log on its first call, then new bytes. Reuse one reader name for a consumer and choose different names for independent consumers. Repeated empty reads can mean an active but quiet job. Poll with a delay and a deadline, then drain once after completion. Each job keeps up to 128 KiB and 32 reader positions. The marker `[earlier job output discarded]` means the log is partial. Invalid UTF-8 can cause a read error.

After a completed job is closed, its stable ID remains usable for `job-log` and `wait-job` while among the last 32 archived jobs in that session. `job-history -J` contains `pane_id`, `title`, `state` and `exit_code`. The archive disappears when the session ends. Preserve needed evidence before cleanup. Closing an active job stops it.

## Agent state and events

Only set state on an interactive pane the agent owns or has been asked to annotate. In a Bloodmux pane, read `BLOODMUX_PANE` and `BLOODMUX_SESSION` from the environment and confirm both against the chosen host. Never mark the user's focused pane just because no ID is available.

```sh
bloodmux set-option -p -t dev:%3 '@agent-state' running
bloodmux show-options -pv -t dev:%3 '@agent-state'
bloodmux set-option -p -t dev:%3 '@agent-state' waiting
bloodmux set-option -p -t dev:%3 '@agent-state' done
bloodmux set-option -p -t dev:%3 '@agent-state' off
```

Use `failed` on failure, `waiting` when input is required and `off` to clear your marker. Respect pre-existing state. `list-jobs -J` can include marked interactive panes. Check the boolean `job` before calling `wait-job`. Real jobs manage their own state.

```sh
bloodmux events -t dev
bloodmux events -t dev 42
bloodmux subscribe -t dev 1
```

Events are newline-delimited JSON objects with `seq`, `name`, `window_id`, `pane_id`, `status` and `time_ms`. Pass the last observed sequence instead of the example 42 to retrieve later records. The host retains 512 events. On an expired or ahead-of-session cursor, re-list live state and reseed with `events` without a cursor. `subscribe` emits future events only. Its count limits the number of events and provides no time limit. Use an external deadline or poll `events` when waiting must be bounded. For an exit code, prefer `wait-job`.
