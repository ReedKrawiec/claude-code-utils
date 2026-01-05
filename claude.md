# AgentContainer

Sandboxed Docker environment for running Claude Code safely.

## Utilities

### `sclaude`
**Location:** `~/.local/bin/sclaude`

Interactive sandboxed Claude Code session. Commits changes to the current branch after session ends.

```bash
sclaude
```

### `agent`
**Location:** `~/.local/bin/agent`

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

### `vclaude`
**Location:** `~/.local/bin/vclaude`

Interactive sandboxed Claude Code session with embedded Chrome browser and Chrome DevTools MCP. Like `sclaude` but with browser automation capabilities.

```bash
vclaude
```

**Browser access:** The URL is displayed on startup (ports are dynamically allocated to allow multiple instances).

### `vagent`
**Location:** `~/.local/bin/vagent`

Interactive Claude Code session with git worktrees, embedded Chrome, and Chrome DevTools MCP. Like `agent` but with browser automation capabilities.

```bash
vagent [branch-name]
```

**Examples:**
```bash
vagent
# Creates branch: vagent/session-2026-01-04-143022
# Worktree: /tmp/agent-worktrees/<repo>/vagent/session-2026-01-04-143022

vagent scrape-data
# Creates branch: vagent/scrape-data
# Worktree: /tmp/agent-worktrees/<repo>/vagent/scrape-data
```

**Browser access:** The URL is displayed on startup (ports are dynamically allocated to allow multiple instances).

## Docker Images

### claude-sandbox
Built from `Dockerfile` in this repo. Creates a `claude-sandbox` image with:
- Ubuntu 24.04 base
- Node.js, git, curl
- Non-root `claude` user (required for `--dangerously-skip-permissions`)
- Claude Code CLI installed

**Build:**
```bash
docker build -t claude-sandbox .
```

### claude-sandbox-visual
Built from `Dockerfile.visual` in this repo. Creates a `claude-sandbox-visual` image with everything in `claude-sandbox` plus:
- Chrome browser (or Chromium on arm64)
- Xvfb virtual display
- noVNC for browser viewing via web interface
- Chrome DevTools MCP server for browser automation

**Build:**
```bash
docker build -f Dockerfile.visual -t claude-sandbox-visual .
```

**Ports:**
- `6080` - noVNC web interface (dynamically mapped to host)
- `5900` - VNC (internal only, proxied by noVNC)
- `9222` - Chrome DevTools Protocol (internal only, used by MCP)

Note: Only port 6080 is exposed externally. `vclaude` and `vagent` use Docker's dynamic port allocation (`-p 0:6080`) to allow multiple instances. The actual URL is displayed on startup.

## Volume Mounts

All utilities use Docker named volumes for credential persistence:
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

**vclaude:** Like sclaude but with Chrome browser available. The browser URL is displayed on startup. Claude can control the browser via Chrome DevTools MCP.

**vagent:** Like agent but with Chrome browser available. Combines worktree isolation with browser automation capabilities.
