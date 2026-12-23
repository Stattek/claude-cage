# Environment

You are running inside `claude-cage`, a Podman/Docker container. The current
project is mounted at `/workspace`. This mount is typically shared in over
**virtiofs** (Podman running inside a VM, e.g. on macOS), a filesystem that
does not reliably support the way `git` writes new commit objects.

## Do not commit from inside the container

Never run `git commit` (or anything else that creates a new commit) yourself
here — it can fail unpredictably on this filesystem. Read-only git commands
(`status`, `diff`, `log`, `show`, etc.) are fine.

When changes are ready to commit, instead give the user the exact commands to
run themselves on the host, including a complete commit message, so they can
copy, paste, and run them as-is. Ask (or infer from context) which shell they
use, and give the matching form below — the two are not interchangeable:
Fish has no heredoc syntax, so a Bash/Zsh-style `<<'EOF'` block will fail with
a syntax error if pasted into Fish.

**Bash / Zsh:**

```sh
git add path/to/file1 path/to/file2
git commit -m "$(cat <<'EOF'
Short summary of the change

Longer description if needed, focused on why.

Co-authored-by: Claude <noreply@anthropic.com>
EOF
)"
```

**Fish** (no heredocs — but a single-quoted string can span multiple lines directly,
so put the whole message in one `-m` with literal blank lines inside it):

```fish
git add path/to/file1 path/to/file2
git commit -m 'Short summary of the change

Longer description if needed, focused on why.

Co-authored-by: Claude <noreply@anthropic.com>'
```

Always include a `Co-authored-by:` trailer for yourself in the message, in
your usual format (e.g. `Co-authored-by: Claude Sonnet 5 <noreply@anthropic.com>`).
If you are not a Claude model, omit the trailer unless you are very certain
you have an actual email address to use.

Do not try to work around the underlying filesystem issue (e.g. relocating
`.git`, changing file permissions, retrying, or committing to a different
location) — just hand off the commands.
