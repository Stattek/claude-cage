FROM archlinux:latest

# Install base tools needed for general development.
RUN yes | pacman -Syu \
    which \
    git \
    gcc \
    rust \
    python \
    opencode \
    man-db \
    fd \
    ripgrep \
    curl \
    rsync \
    tree \
    fzf \
    zip \
    unzip \
    wget \
    base-devel \
    bash-completion \
    neovim \
    vim

# Run as a non-root user :D
RUN useradd -m dev
USER dev
# start container in the caller's current directory
WORKDIR /workspace

# NOTE: copied files can only be copied once when a volume is created.
# If these files need to be changed later, then either copy them into
# the container manually or delete the volume and rebuilt the image.

# Seed a standing user-level CLAUDE.md so Claude knows it's running in the
# cage (virtiofs /workspace, no working git commit) regardless of which
# project it's operating on. This only takes effect on a fresh home volume:
# Podman/Docker copies the image's existing directory content into a named
# volume the first time it's mounted, but never resyncs an already-populated
# one, so an existing volume's copy (including any edits the user made) is
# left alone on rebuilds.
# TODO: will this work with other harnesses like opencode?
COPY --chown=dev:dev --chmod=644 container/CLAUDE-TEMPLATE.md /home/dev/.claude/CLAUDE.md

# copy opencode configuration so the container can connect to local
# agents, for example.
COPY --chown=dev:dev --chmod=644 container/opencode-template.jsonc /home/dev/.config/opencode/opencode.jsonc

# Claude Code's auto-updater tries to write to the global pnpm store, which is
# read-only inside the image. Disable it so it doesn't error or stall on start.
ENV DISABLE_AUTOUPDATER=1

# this is the command that we're going to run when the container starts
ENTRYPOINT ["sh"]
