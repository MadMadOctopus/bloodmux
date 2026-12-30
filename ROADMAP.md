# Bloodmux roadmap

See the [user guide](docs/commands.md) for the features available today. The next priorities are installation and automation.

## Standard Windows and Linux installation

Make Bloodmux available on PATH from a fresh shell without installing the Blood toolchain or editing shell profiles.

The proposed distribution channels are a signed Windows MSI with WinGet and native Linux packages for APT (`.deb`) and DNF (`.rpm`). Keep the portable Windows ZIP available.

- [ ] **Windows** — Install the executable, WSL launcher and Start menu shortcut. Make `bloodmux` available on PATH in fresh PowerShell and Command Prompt sessions. Publish and test the WinGet manifest.
- [ ] **Linux** — Install the executable on the standard command path, plus a desktop entry, icon and manual page. Provide signed package repositories and document how users enable them and receive updates.
- [ ] **Coexistence** — Leave an existing `tmux` command untouched. Keep the alias opt-in. Document how to target the Windows host from WSL when native Linux Bloodmux is also installed.
- [ ] **Release checks** — On clean machines, install through each supported package manager, run `bloodmux --version` outside the installation directory, launch the app and control a session from another shell. Upgrade while preserving settings and saved layouts. Uninstall and verify that shortcuts and command entries are removed without deleting user data.

## A skill for coding agents

Ship a reusable `SKILL.md` and supporting examples that teach coding agents to operate the released Bloodmux CLI on Windows, in WSL and on native Linux.

- [ ] Explain the supported package-manager commands, version checks, session discovery, JSON output, stable pane IDs, named targets and differences in shell quoting and paths. Show how to identify the intended host from WSL.
- [ ] Include tested workflows for arranging workspaces, sending literal text and keys, reading selections and history, piping output, waiting for jobs, following logs and reporting agent state.
- [ ] Cover missing targets, timeouts, partial output, stale IDs and recovery. Distinguish reading output from sending input that can execute commands. Show how to clean up only resources the agent created.
- [ ] Give a fresh agent the skill and a test project. Verify that it can create an isolated workspace, run a job, diagnose a failure from its logs, report the result and clean up while leaving unrelated sessions intact.
