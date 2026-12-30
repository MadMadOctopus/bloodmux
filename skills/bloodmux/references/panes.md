# Workspace and pane workflows

Examples assume the intended host has a session named `dev` and a workspace named `Build`. Replace all example names and IDs with verified targets. A Windows host can contain a WSL pane. That does not turn the host into Linux.

## Inspect before touching a terminal

```sh
bloodmux list-windows -J -t dev
bloodmux list-panes -sJ -t dev
bloodmux list-panes -J -t dev:Build
bloodmux display-message -p -t dev:Build.0 '#{session_name}:#{pane_id} #{pane_current_path}'
```

The list commands return JSON arrays. The `-s` flag on `list-panes` includes every workspace. `list-sessions` returns human-readable lines. Do not assume every command implements `-J`. Resolve the actual pane ID even if a title looks unique.

**PowerShell** — get one stable target without selecting the pane.

```powershell
$rows = bloodmux list-panes -sJ -t dev
if ($LASTEXITCODE -ne 0) { throw 'Cannot list panes' }
$found = @((ConvertFrom-Json -InputObject ($rows -join ' ')) |
    Where-Object { $_.window_name -eq 'Build' -and $_.pane_index -eq 0 })
if ($found.Count -ne 1) { throw 'Resolve the pane again' }
$target = 'dev:' + $found[0].pane_id
bloodmux capture-pane -pJ -S -40 -t $target
```

**Bash** — use the format option when a JSON tool is unavailable.

```bash
(
  id=$(bloodmux display-message -p -t dev:Build.0 '#{pane_id}') || exit 1
  [[ $id =~ ^%[0-9]+$ ]] || exit 1
  bloodmux capture-pane -pJ -S -40 -t "dev:$id"
)
```

Pane JSON includes `session_name`, `window_name`, `window_index`, `window_id`, `pane_id`, `pane_index`, `pane_title`, `pane_current_path`, `profile`, `state`, `agent_state`, `job`, `exit_code`, `active`, `visible`, `floating`, `grouped`, `columns`, `rows` and `history_size`. The host can report a starting directory until it learns a changed path. `#{pane_current_command}` reports the shell profile even when another program is running.

### History and selections

- `capture-pane -p -t dev:%3` prints the live screen. `-J` joins soft wraps. `-S -40` includes up to 40 previous rows and the screen. `-S - -E -1` selects scrollback before live row 0 when history exists. Check `history_size` first because ranges clamp to available rows. `-S -` alone requests all retained rows. Limit output to what's relevant.
- `read-selection -t dev:%3` prints the selected text without changing focus or the system clipboard. Empty output on success means there is no selected text to return.
- `find -t dev:%3 needle` opens the interactive search field and changes focus. For a read-only lookup, filter a printed capture locally. Screen captures can be incomplete when a program redraws or history is evicted. A capture error during concurrent paging can be retried as a fresh read.
- `set-buffer` and `paste-buffer` share one buffer across the session. Avoid overwriting the user's buffer when direct input is sufficient.

## Arrange an isolated workspace

On an authorized session, choose an unused workspace name. The trailing colon in `dev:` requests a free window index. `-d` avoids selecting the new workspace or pane where supported. `-P` prints a target. Use the returned IDs for subsequent operations.

```sh
bloodmux new-window -dP -t dev: -n Review -F '#{window_id} #{pane_id}'
bloodmux split-window -hdP -t dev:Review.0 -F '#{pane_id}'
bloodmux new-tab -dP -t dev:Review.0 -F '#{pane_id}'
bloodmux list-panes -J -t dev:Review
```

Omit the last profile for the platform default, or append an explicit [host profile](hosts.md). Add `-c` before the profile to specify a directory. Use `-h` for a right split or `-v` for a split below. A workspace holds at most nine panes, including tabs.

| Intent | Example with verified targets |
| --- | --- |
| Select a particular pane, including a hidden tab | `bloodmux select-pane -t dev:%3` |
| Cycle tabs in a tile | `bloodmux select-tab -t dev:%3` or add `-p` for previous |
| Assign a pane title | `bloodmux select-pane -T Worker -t dev:%3` |
| Move a divider five columns | `bloodmux resize-pane -R -t dev:%3 5` |
| Group two panes as tabs | `bloodmux group-pane -s dev:%4 -t dev:%3` |
| Separate a tab | `bloodmux ungroup-pane -t dev:%4` |
| Swap panes in the same workspace | `bloodmux swap-pane -d -s dev:%3 -t dev:%4` |
| Move across workspaces in the same session | `bloodmux move-pane -dh -s dev:%4 -t dev:Build.0` |
| Toggle floating or zoom | `bloodmux float-pane -t dev:%3` or `bloodmux resize-pane -Z -t dev:%3` |

Check `floating` on panes and `zoomed` on windows before toggling. A resize needs a divider in that direction. Moving the last pane out removes its source workspace. Inspect the new layout before doing more work. Named workspaces cannot contain a dot or colon. For numeric workspace names use `dev:=123.0` to force lookup by name.

## Send literal text and keys

To enter a command in a verified idle shell, send one literal argument, then submit separately only if requested. This example expects an empty command line in a shell that understands `echo`.

```sh
bloodmux send-keys -t dev:%3 -l -- 'echo Enter is a word'
bloodmux send-keys -t dev:%3 Enter
bloodmux capture-pane -pJ -t dev:%3
```

Options precede the text. `--` ends option parsing. Without `-l`, named keys such as `Enter`, `Tab`, `Escape`, `BSpace`, `Space`, arrows and `C-c` produce control input. Arguments concatenate without automatic spaces. `-l` makes the word Enter literal, but does not neutralize control characters or quote the line for the target shell. Avoid using Ctrl+C or line-clearing shortcuts to prepare a user's terminal.

Input acceptance is asynchronous. Check for a new result within a deadline. The echoed command alone does not confirm execution. Do not resend merely because the first capture is empty. Prefer [a job](jobs.md) if you need an exit code.

## Mirror new output without running it

Use a source that has no existing pipe or whose pipe the user explicitly wants replaced. One source supports one pipe. Starting another can replace it. Do not guess whether a pipe already exists from a screen capture. For a dedicated source in `dev:Build.0`, create an unused display workspace and route the stream.

```sh
bloodmux new-window -dE -t dev: -n Mirror
bloodmux pipe-pane -O -t dev:Build.0 'bloodmux display-message -I -t dev:Mirror.0'
bloodmux capture-pane -pJ -t dev:Mirror.0
```

The receiving command runs on the host. The quoted command above works in Bash and PowerShell. Its output appears only after the source produces new bytes. To seed old output separately use a printed capture. The stream includes prompts, echoed input and control sequences. A stalled receiver can stop the pipe. Both endpoints can belong to different named sessions on the same host.

Use `bloodmux pipe-pane -t dev:Build.0` to stop the pipe you created while its source still exists. `display-message -I` accepts stdin only for display-only panes. `pipe-pane -I` feeds command output into an interactive pane and can execute commands. Avoid untrusted input and feedback loops.
