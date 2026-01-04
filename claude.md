# AgentContainer

Sandboxed Docker environment for running Claude Code safely.

## Utilities

### `sclaude`
**Location:** `/Users/sprd/.local/bin/sclaude`

Interactive sandboxed Claude Code session. Commits changes to the current branch after session ends.

```bash
sclaude
```

### `agent`
**Location:** `/Users/sprd/.local/bin/agent`

Interactive Claude Code session using git worktrees for isolation. Creates a new branch and worktree, opens the TUI, then commits results.

```bash
agent [branch-name]
```

**Examples:**
```bash
agent
# Creates branch: agent/session-2026-01-04-143022
# Worktree: /tmp/agent-worktrees/<repo>/agent/session-2026-01-04-143022

agent fix-login
# Creates branch: agent/fix-login
# Worktree: /tmp/agent-worktrees/<repo>/agent/fix-login

agent fix-login  # run again
# Resumes existing worktree if present, or uses existing branch
```

**Environment variables:**
- `AGENT_WORKTREE_DIR` - Base directory for worktrees (default: `/tmp/agent-worktrees`)

## Docker Image

Built from `Dockerfile` in this repo. Creates a `claude-sandbox` image with:
- Ubuntu 24.04 base
- Node.js, git, curl
- Non-root `claude` user (required for `--dangerously-skip-permissions`)
- Claude Code CLI installed

**Build:**
```bash
docker build -t claude-sandbox .
```

## Volume Mounts

Both utilities use Docker named volumes for credential persistence:
- `claude-credentials` → `/home/claude/.claude` (settings, history, credentials)
- `claude-config` → `/home/claude/.config/claude`
- Working directory → `/workspace`

**First run:** You'll need to login once using `/login` inside the container. Credentials persist in the named volumes across container restarts.

## Workflow

**sclaude:** Work interactively, changes commit to current branch.

**agent:**
1. Creates git worktree from current HEAD (or resumes existing)
2. Opens Claude TUI in container
3. Commits changes to the worktree branch on exit
4. Provides commands to review, merge, or clean up
