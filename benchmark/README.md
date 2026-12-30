# MuxBench for Windows x64

MuxBench measures a visible Windows multiplexer using its normal CLI. The observer, in-pane sender, receiver, summary and comparison commands all live in the same standalone Blood executable. It has no dependency on Bloodmux internals. To adapt another app, edit a copy of `bloodmux.json`. See the [adapter contract](#adapter-contract).

## Run

[Build the runner](#build-from-source) in this folder and [build Bloodmux](../docs/build.md#windows-x64) one level above it. Run the examples from the `benchmark` directory.

Use a trusted release of each mux. Work from the same directory on the same Windows machine, account and display. Keep the power source, power plan, DPI, background workload, shell profile, antivirus settings and app render settings constant. Record the builds. Close other copies when practical. The runner creates fresh named sessions and stops only those sessions. Several windows appear during each pass. Leave them alone. An adapter is executable configuration, so inspect its arguments first.

From this directory in the Bloodmux checkout, run the following PowerShell commands. In a standalone copy substitute the full path to the app. An optional last parameter points to a separate CLI executable.

```powershell
foreach ($trial in 1..3) {
    .\muxbench.exe run .\bloodmux.json ..\bloodmux.exe ".\new-run$trial.json"
    if ($LASTEXITCODE -ne 0) { throw "Failed trial $trial" }
}
.\muxbench.exe summary new-run1.json new-run2.json new-run3.json
```

Use new output paths each time. A failed run returns a nonzero code. Wait for the runner to finish. Allow about a minute per pass depending on the app. For a head-to-head retest, alternate the order of the two apps on the same PC and allow a consistent settling time between runs.

```powershell
.\muxbench.exe compare bloodmux-run1.json rust-run1.json
.\muxbench.exe compare bloodmux-run1.json bloodmux-run2.json bloodmux-run3.json rust-run1.json rust-run2.json rust-run3.json
```

The first half of the paths belong to app A and the second half to app B. Output is Markdown. The delta is B minus A, in the original units, including percentage points for CPU. The tool checks the protocol, runner hash, CPU model, logical processor count, OS build, shell version, power plan, DPI and client size. Each group must use one adapter and one build. Matching metadata cannot prove two tests used the same physical machine or identical background conditions.

## Adapter contract

The JSON file has a display `name` and four arrays of literal command arguments. Executables are supplied separately. No shell parses the arrays. The runner substitutes `{session}` with an isolated name, `{pane}` with 0 or 1, and `{text}` with one literal line.

| Field | Required behavior |
|---|---|
| launch | Start a new visible process with one interactive Windows PowerShell 5.1 pane using `powershell.exe -NoLogo`. The process must own the window and stay alive until shutdown. |
| split | Split pane 0 horizontally, placing a second identical shell on the right. Keep pane 0 focused. |
| send | Through the real client, deliver the exact text and one Enter to the specified pane in this session. Preserve the inherited `MUXBENCH_*` variables. |
| stop | Gracefully close only the named test session, including its shells. |

The actual commands are shown in [bloodmux.json](bloodmux.json). A separate CLI or adapter adds its own launch cost. Document that cost. An app with a separate server, renderer or service needs a separate resource study before drawing whole-app conclusions.

## Protocol muxbench-win64-v1

Each pass consists of one unreported warmup launch, ten measured launches, then one fresh session for the resource and delivery tests. Raw samples, UTC start time, CPU, OS, power plan and executable hashes are included in the output.

- **Startup.** Start the monotonic clock immediately before spawning the host. Observe its first visible, non-minimized top-level window with a nonempty client area, polling with a 1 ms sleep. This is a visible-window observation and includes polling delay. It does not measure first paint. Then submit the ready probe via the CLI. Stop the second clock when PowerShell has started the helper and the observer has received its signal and the CLI has returned. This includes PowerShell startup, profile loading, CLI overhead and helper launch. These are repeated warm launches with no deliberate cache flushing.
- **Layout and idle.** Request an outer window of 1180 × 750 pixels. Record the client dimensions and DPI. Start the receiver in pane 1, where it blocks on console input. Wait two seconds, then sample ten seconds of idle time. Pane 0 remains at the prompt.
- **Delivery.** Invoke the sender inside pane 0. Exclude ten warmup deliveries. Send 100 unique 32-byte printable ASCII payloads, each followed by Enter, scheduled 100 ms apart. Only one message can be outstanding. The start timestamp is immediately before launching the real send CLI from pane 0. The end timestamp is taken inside pane 1 immediately after `ReadConsoleW` returns the full line. Both processes use the same Windows performance counter. The receiver checks the exact sequence and acknowledges each line through a separate event. No payload travels through that event. Timestamp subtraction excludes acknowledgement, disk writes, screen scraping and rendering after receipt. This measures user-facing command delivery, including process creation and terminal input handling. A failed CLI, missing line, wrong order or timed-out handshake fails the pass. Each delivery past its scheduled 100 ms slot counts as a deadline miss.
- **CPU and memory.** Sample the window-owning host PID every 250 ms while idle and again during the paced workload. CPU is the change in user plus kernel process time divided by actual elapsed wall time. The machine percentage divides again by logical processor count. A full logical processor equals 100% on the one-core scale. Memory is the arithmetic mean and sampled high water mark of resident working set and private committed bytes in MiB. These overlap and must never be added. Short peaks can fall between samples. Shells, console hosts, CLI subprocesses, helpers, other app processes and GPU memory are outside the PID measurement.
- **Summary.** Pool all timed observations across passes. Compute median and p95 by linear interpolation at `(n - 1) × p`. CPU and average memory figures are the medians of the per-pass values. Peak memory is the largest observed sample. Inspect raw `workload` data for phase duration, counters, actual send times, receive times and missed deadlines. Timing arrays in nanoseconds include ten warmups. The latency summary excludes them.

## Build from source

The runner targets Windows x64. Blood 0.0.26 with the Windows LLVM/MSVC toolchain can build this independent package from this directory.

```powershell
blood check
blood lint
blood test
blood build --release -o muxbench.exe
```

Use the same runner binary for both apps. A rebuild changes the recorded hash and may require rerunning the baseline.
