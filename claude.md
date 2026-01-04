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

Prompt-driven agent mode using git worktrees for isolation. Creates a new branch and worktree, runs Claude with the prompt, then commits results.

```bash
agent "<prompt>"
```

**Example:**
```bash
agent "Fix the login bug"
# Creates branch: agent/fix-the-login-bug
# Worktree: /tmp/agent-worktrees/<repo>/agent/fix-the-login-bug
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

Both utilities mount:
- `~/.claude` → `/home/claude/.claude` (settings, history, plugins)
- `~/.config/claude` → `/home/claude/.config/claude`
- Working directory → `/workspace`

**Note:** Auth credentials are stored in `~/.claude.json` which also needs to be mounted as `/home/claude/.claude.json` for authentication to work.

## Workflow

**sclaude:** Work interactively, changes commit to current branch.

**agent:**
1. Creates git worktree from current HEAD
2. Runs Claude with prompt in container
3. Commits changes to the worktree branch
4. Provides commands to review, merge, or clean up
