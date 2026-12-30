# Bloodmux licensing

The Bloodmux application, command-line tools, tests, original documentation and artwork in this repository are distributed under the [GNU General Public License version 3](../LICENSE) (`GPL-3.0-only`). Third-party materials keep their own terms.

## Blood packages and runtime

[package.lock](../package.lock) pins `pty`, `vt`, `md`, `ansi`, `html` and `ui.tokens` to [Blood commit 5e39bf1](https://github.com/anomalyco/blood/tree/5e39bf1df33b6f948a10ad29dc8060682bf0233d). Bloodmux uses the PTY package's native helper through the package's FFI. The application source is written in Blood.

The [MIT license for Blood](../notices/LICENSE), [upstream third-party notices](../notices/THIRD-PARTY-NOTICES.md) and [Unicode license](../notices/UNICODE-LICENSE.txt) are preserved from that revision. The notices describe the wider Blood distribution, including components outside this application's dependency graph. The file named `notices/LICENSE` applies to Blood. The repository's root `LICENSE` applies to Bloodmux.

## Platform dependencies

| Platform | Dependencies | How Bloodmux uses them |
| --- | --- | --- |
| Windows | Win32, ConPTY, Direct2D, DirectWrite and GDI | Calls operating system APIs. The source tree includes no Windows SDK, Microsoft DLLs or fonts. |
| Linux | [SDL2](https://www.libsdl.org/license.php) | Dynamically linked under the zlib license. |
| Linux | [Cairo](https://www.cairographics.org/) | Dynamically linked under the LGPL 2.1 option. |
| Linux | [Pango and PangoCairo](https://github.com/GNOME/pango/blob/main/COPYING), [GLib and GObject](https://github.com/GNOME/glib/blob/main/COPYING) | Dynamically linked system libraries under GNU Library or Lesser GPL terms. |

Shells, WSL distributions, fonts and the user's own tmux installation are separate. The repository contains no bundled copies of them.

## Binary distribution

When you publish binaries, include the [GPLv3 text](../LICENSE) and retain the third-party notices. Make the complete corresponding source for that exact build available under section 6 of GPLv3. For a download release, provide equivalent source access alongside the binaries, including build scripts, modifications and the source of incorporated dependencies that the license requires. A lockfile records versions and does not itself supply their source. Check the terms of any extra libraries or runtimes you bundle separately.
