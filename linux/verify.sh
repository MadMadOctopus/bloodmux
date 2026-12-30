#!/usr/bin/env bash
# Same external-client scenario for a Linux build or a Windows .exe from WSL.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
bin=${1:-"$root/dist/linux-x86_64/bloodmux"}
s="bmcheck_$$_$RANDOM"
tmp=$(mktemp -d)
export BLOODMUX_SESSION=$s BLOODMUX_CONFIG= XDG_STATE_HOME="$tmp"
export SDL_VIDEODRIVER=${SDL_VIDEODRIVER:-dummy}
profile=bash
init='bm_value=48210'
result='echo "value=$((bm_value+7))"'
again='echo "kept=$((bm_value+8))"'
fail_job='echo job-output; exit 7'
if [[ $bin == *.exe ]]; then
    profile=powershell
    init='$bm_value=48210'
    result='"value=" + ($bm_value+7)'
    again='"kept=" + ($bm_value+8)'
    fail_job='echo job-output & exit /b 7'
    export BLOODMUX_AUTOSAVE=0 WSLENV="BLOODMUX_SESSION:BLOODMUX_AUTOSAVE:BLOODMUX_CONFIG:${WSLENV:-}"
else
    export BLOODMUX_AUTOSAVE=1
fi
bm() { "$bin" "$@"; }
expect() { [[ $1 == *"$2"* ]] || { printf 'Expected %s in %s\n' "$2" "$1" >&2; exit 1; }; }
wait_for() {
    local captured
    for i in {1..100}; do
        captured=$(bm capture-pane -pt "$1")
        if [[ $captured == *"$2"* ]]; then return; fi
        sleep .1
    done
    expect "$captured" "$2"
}
cleanup() {
    bm kill-session -t "$s" 2>/dev/null || :
    if [[ ${restoring:-0} == 1 ]]; then bm kill-session -t "copy_$s" 2>/dev/null || :; fi
}
trap 'echo "Failed on line $LINENO" >&2' ERR
bm --version
bm new-session -d -s "$s" -n Build "$profile"
trap cleanup EXIT
expect "$(bm list-sessions)" "$s:"
pane=$(bm display-message -p -t "$s:Build.0" '#{pane_id}')
[[ $pane =~ ^%[0-9]+$ ]]
expect "$(bm list-panes -sJ -t "$s")" "\"pane_id\":\"$pane\""
bm set-option -p -t "$s:$pane" '@agent-state' waiting
[[ $(bm show-options -pv -t "$s:$pane" '@agent-state') == waiting ]]
expect "$(bm events -t "$s")" agent-waiting
bm set-option -p -t "$s:$pane" '@agent-state' off
echo 'PASS stable pane ID, agent status and events'
bm new-window -dE -t "$s:" -n Monitor
bm send-keys -t "$s:Build.0" "$init" Enter
bm pipe-pane -O -t "$s:Build.0" "bloodmux display-message -I -t $s:Monitor.0"
bm send-keys -t "$s:$pane" -l -- "$result"
bm send-keys -t "$s:$pane" Enter
wait_for "$s:Build.0" value=48217
wait_for "$s:Monitor.0" value=48217
bm pipe-pane -t "$s:Build.0"
echo 'PASS named targeting and live pipe into a display-only pane'
bm attach-session -t "$s"
expect "$(bm list-sessions)" "$s: 2 windows, 2 pane(s) (attached)"
bm detach-client -s "$s"
bm attach-session -t "$s"
bm send-keys -t "$s:Build.0" "$again" Enter
wait_for "$s:Build.0" kept=48218
bm detach-client -s "$s"
echo 'PASS reattach preserves the original shell variable'
bm split-window -hd -t "$s:Build.0" empty
before=$(bm display-message -pt "$s:Build.0" '#{pane_width}')
bm resize-pane -R -t "$s:Build.0" 5
after=$(bm display-message -pt "$s:Build.0" '#{pane_width}')
[[ $after -gt $before ]]
bm new-tab -t "$s:Build.1" empty
bm select-tab -t "$s:Build.1"
expect "$(bm list-panes -sJ -t "$s")" '"pane_index":2'
echo "PASS split, resize ($before to $after columns), tab, select"
job=$(bm run-shell -bP -t "$s" -F '#{pane_id}' -n Verify "$fail_job")
code=0
printed=$(bm wait-job -t "$s:$job" -T 10) || code=$?
[[ $code == 7 && $printed == 7 ]]
expect "$(bm job-log -t "$s:$job" -r reviewer)" job-output
increment=$(bm job-log -t "$s:$job" -r reviewer)
[[ -z $increment ]]
expect "$(bm job-log -t "$s:$job")" job-output
bm kill-window -t "$s:Verify"
expect "$(bm job-log -t "$s:$job")" job-output
expect "$(bm job-history -J -t "$s")" "$job"
if bm capture-pane -p -t "$s:$job" 2>/dev/null; then exit 1; fi
echo 'PASS job exit code, reader cursor, archived log and stale pane ID'
expect "$(bm capture-pane -pJ -S -40 -t "$s:Monitor.0")" value=48217
bm find -t "$s:Monitor.0" value=48217
expect "$(bm read-selection -t "$s:Monitor.0")" value=48217
echo 'PASS printed history and selection'
if [[ $bin != *.exe ]]; then
    bm send-keys -t "$s:Build.0" 'cd /tmp' Enter
    for i in {1..50}; do
        here=$(bm display-message -pt "$s:Build.0" '#{pane_current_path}')
        [[ $here == /tmp ]] && break
        sleep .1
    done
    [[ $here == /tmp ]]
    bm new-tab -t "$s:Build.0" sh
    [[ $(bm display-message -pt "$s:Build.3" '#{pane_current_path}') == /tmp ]]
    echo 'PASS changed and inherited shell directory'
    bm save-template -t "$s:Build" pair
    bm load-template -d -t "$s" -n Reused pair
    expect "$(bm list-windows -t "$s")" Reused
    bm save-session -t "$s" "$tmp/manual.json"
    bm kill-session -t "$s"
    for i in {1..50}; do
        if ! bm has-session -t "$s" 2>/dev/null; then break; fi
        sleep .1
    done
    bm recover-session -d -s "copy_$s" -t "$s"
    restoring=1
    expect "$(bm list-windows -t "copy_$s")" Reused
    expect "$(bm list-panes -sJ -t "copy_$s")" '"pane_index":2'
    echo 'PASS templates and automatic recovery into a separate session'
fi
