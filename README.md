# claude-cage

Run [Claude Code](https://claude.ai/code) and [opencode](https://opencode.ai/)
in a rootless [Podman](https://podman.io/) container.

`claude-cage` builds an Arch Linux image with common development tools (Rust,
Go, Python, Node.js, C/C++) and opens a shell in it, with your current directory
mounted at `/workspace`.

This is a fork of
[svenjacobs/claude-cage](https://github.com/svenjacobs/claude-cage).

## Installation

You need Podman, preferably in rootless mode. Clone the repository:

```sh
git clone https://github.com/Stattek/claude-cage.git
```

Then add its `bin` directory to your `PATH`:

```sh
# Bash / Zsh
export PATH="/path/to/claude-cage/bin:$PATH"
```

```fish
# Fish
fish_add_path /path/to/claude-cage/bin
```

## Usage

Run `claude-cage` from a project directory, then start an agent from the shell:

```sh
claude-cage
claude    # or: opencode
```

The image is built on first use.

| Option | Description |
| --- | --- |
| `--volume SUFFIX` | Use the home volume `claude-cage-home-SUFFIX`. |
| `--rebuild` | Rebuild the image without cache, updating its packages. |
| `-h`, `--help` | Show help and exit. |

Other arguments are passed to `bash`, not `claude`. To start an agent directly,
use `-c`:

```sh
claude-cage -c "claude --resume"
```

### Running commands in a running container

While `claude-cage` is running, use `podman exec` from another terminal on the
host to run any command in the same container, such as a second shell:

```sh
podman exec -it CONTAINER_NAME bash
```

Replace `CONTAINER_NAME` with the container's name or ID, shown by `podman ps`,
and `bash` with the command you want to run.

## Home volumes

Settings, credentials and history are kept in a Podman volume mounted at
`/home/dev`. All projects share `claude-cage-home` unless you pass `--volume`.
Use a separate volume for projects you don't trust.

The files in `container/` are only copied into **new** volumes. To update an
existing volume, edit the files inside the container.

## Local models

`container/opencode-template.jsonc` is an empty opencode configuration. To use a
model server running on the host, such as `llama-server`, add it as a provider:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "llama.cpp": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "llama-server (local)",
      "options": {
        // change the port to match your server
        "baseURL": "http://host.containers.internal:8080/v1"
      },
      "models": {
        "your-model-id": { "name": "Your model" }
      }
    }
  }
}
```

Use `host.containers.internal` rather than `localhost`, which refers to the
container itself.

For new volumes, edit the template and run `claude-cage --rebuild` before
creating the volume. For an existing volume, edit
`~/.config/opencode/opencode.jsonc` inside the container.

## Security

The container limits what an agent can reach, but it is not a complete barrier:

- **Mounted files are writable.** Don't run it from your home directory, and
  review changes before running project code on the host. If you mount this
  repository, that includes the `claude-cage` script itself.
- **Network access is unrestricted**, including your local network.
- **Credentials in the home volume** can be read by anything in the container.
- **Memory usage is uncapped** and processes have the potential to use
  as much memory as possible.

`sudo` doesn't work inside the container. To add system packages, edit the
`Dockerfile` and run `claude-cage --rebuild`.

## Committing changes

Review and commit from the host. Commits from inside the container are not
supported because they can fail on some Podman file shares, and your git
identity and signing keys are not available there.
