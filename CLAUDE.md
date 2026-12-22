# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Overview

`claude-cage` runs coding agents (Claude Code and opencode) in a rootless
Podman container. There is no build system or test suite.

- `Dockerfile`: builds the `claude-cage` image.
- `bin/claude-cage`: host-side launcher.
- `container/`: files copied into the image.

## `Dockerfile`

Based on `archlinux:latest`; packages are unpinned.

- Development tools and opencode come from `pacman`.
- `claude-code` comes from the AUR via `yay`, built by a temporary
  `yay-builder` user that is deleted afterwards.
- The container runs as `dev`. Create `dev` before any other user so it
  gets UID 1000: `--userns=keep-id` matches host and container users by
  UID number.
- The entrypoint is `bash`, so start `claude` or `opencode` from the shell.

## `bin/claude-cage`

POSIX `sh`; avoid bashisms. It:

- Handles `--help`, `--rebuild` and `--volume[=SUFFIX]`, and passes all
  other arguments to the entrypoint (`bash`, not `claude`).
- Builds the image on first use. `--rebuild` uses `--no-cache` to pick
  up new package versions.
- Mounts `$PWD` at `/workspace` and the volume `claude-cage-home[-SUFFIX]` at `/home/dev`.
- Sets `no-new-privileges`, so `sudo` cannot work at runtime. Install
  system packages in the `Dockerfile`.

This script runs unsandboxed on the host, so take extra care when changing it.

## `container/`

These files only seed a **new** home volume. Existing volumes keep their
own copies, even after a rebuild.

- `CLAUDE-TEMPLATE.md` → `~/.claude/CLAUDE.md`
- `opencode-template.jsonc` → `~/.config/opencode/opencode.jsonc`
- `bashrc-template` → `~/.bashrc`

## Working here

- Do not commit from inside the container; give the user commands to
  run on the host.
- Check launcher changes with `shellcheck bin/claude-cage` and `sh -n bin/claude-cage`.
- The image cannot be built from inside the container. Ask the user to
  run `claude-cage --rebuild` on the host.
