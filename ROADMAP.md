# Bloodmux roadmap

See the [user guide](docs/commands.md) for the features available today. The [v0.6.1 installers](docs/install.md) cover per-user Windows installation, APT installation from a local package, and shell scripts.

## Standard Windows and Linux installation

Make Bloodmux available on PATH from a fresh shell without installing the Blood toolchain or editing shell profiles.

- [x] **Windows downloads** — Per-user x64 MSI, Start menu shortcut, PATH, WSL launcher, PowerShell installer and portable ZIP.
- [x] **Linux downloads** — Ubuntu 24.04 amd64 Debian package, desktop entry, icon, manual page, Bash installer and Linux archive.
- [x] **Coexistence** — Leave an existing `tmux` command untouched. Keep the alias opt-in. Document how to target the Windows host from WSL when native Linux Bloodmux is also installed.
- [ ] **Windows distribution** — Sign packages and publish a tested WinGet manifest.
- [ ] **Linux distribution** — Provide signed APT and DNF repositories and build RPM packages.
- [ ] **Release checks** — On clean machines, install through each supported package manager, run `bloodmux --version` outside the installation directory, launch the app and control a session from another shell. Upgrade while preserving settings and saved layouts. Uninstall and verify that shortcuts and command entries are removed without deleting user data.

## A skill for coding agents

Ship a reusable [Bloodmux skill](skills/bloodmux/SKILL.md) and supporting examples that teach coding agents to operate the released Bloodmux CLI on Windows, in WSL and on native Linux.

- [x] Explain the supported package-manager commands, version checks, session discovery, JSON output, stable pane IDs, named targets and differences in shell quoting and paths. Show how to identify the intended host from WSL.
- [x] Include tested workflows for arranging workspaces, sending literal text and keys, reading selections and history, piping output, waiting for jobs, following logs and reporting agent state.
- [x] Cover missing targets, timeouts, partial output, stale IDs and recovery. Distinguish reading output from sending input that can execute commands. Show how to clean up only resources the agent created.
- [x] Give a fresh agent the skill and a test project. Verify that it can create an isolated workspace, run a job, diagnose a failure from its logs, report the result and clean up while leaving unrelated sessions intact.
