# Vagents

Sandboxed Docker environments for running [Claude Code](https://claude.ai/code) safely.

Run Claude Code in isolated containers with automatic git integration, worktree-based branches, and optional browser automation via Chrome DevTools MCP.

## Features

- **Sandboxed Execution** - Claude Code runs in Docker containers, keeping your host system safe
- **Git Worktree Integration** - Agent modes create isolated branches for each task
- **Automatic Commits** - Changes are committed automatically when sessions end
- **Credential Persistence** - Login once, credentials persist across container restarts
- **Browser Automation** - Visual variants include Chrome + DevTools MCP for web scraping and testing

## Quick Start

```bash
# Clone and install
git clone https://github.com/your-username/vagents.git
cd vagents
./install.sh

# Run your first session
sclaude
# Type /login to authenticate (only needed once)
```

## Commands

| Command | Description |
|---------|-------------|
| `sclaude` | Interactive Claude session, commits to current branch |
| `agent [name]` | Claude session in isolated git worktree |
| `vclaude` | Claude session with Chrome browser + DevTools MCP |
| `vagent [name]` | Worktree session with Chrome browser + DevTools MCP |

All commands support `--inherit-env` to pass environment variables to the container.

### sclaude

Simple sandboxed Claude Code session. Work interactively, and changes are committed to your current branch when you exit.

```bash
cd my-project
sclaude
```

### agent

Creates an isolated git worktree for Claude to work in. Review changes before merging.

```bash
# Auto-generated branch name
agent
# Creates: agent/session-2026-01-05-143022

# Custom branch name
agent fix-auth-bug
# Creates: agent/fix-auth-bug
```

After the session:
```bash
# Review changes
git diff main..agent/fix-auth-bug

# Merge if satisfied
git merge agent/fix-auth-bug

# Or discard
git worktree remove /tmp/agent-worktrees/myrepo/agent/fix-auth-bug
git branch -D agent/fix-auth-bug
```

### vclaude

Like `sclaude`, but with an embedded Chrome browser. Claude can control the browser via Chrome DevTools MCP for web scraping, testing, and automation.

```bash
vclaude
# Browser URL displayed on startup: http://localhost:<port>/vnc.html
```

### vagent

Combines worktree isolation with browser automation. Best for autonomous web tasks.

```bash
vagent scrape-data
# Creates: vagent/scrape-data
# Browser URL displayed on startup
```

## Installation

### Prerequisites

- [Docker](https://docs.docker.com/get-docker/) installed and running
- Git
- Bash shell

### Automated Install

```bash
git clone https://github.com/your-username/vagents.git
cd vagents
./install.sh
```

This will:
1. Build the `claude-sandbox` Docker image
2. Build the `claude-sandbox-visual` Docker image (with Chrome)
3. Install all scripts to `~/.local/bin/`

### Manual Install

```bash
# Build images
docker build -t claude-sandbox .
docker build -f Dockerfile.visual -t claude-sandbox-visual .

# Copy scripts
cp sclaude agent vclaude vagent ~/.local/bin/
chmod +x ~/.local/bin/{sclaude,agent,vclaude,vagent}
```

### Custom Install Location

```bash
INSTALL_DIR=/usr/local/bin ./install.sh
```

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `AGENT_WORKTREE_DIR` | `/tmp/agent-worktrees` | Base directory for agent worktrees |
| `INSTALL_DIR` | `~/.local/bin` | Installation directory for scripts |

### Passing Environment Variables to Containers

Use `--inherit-env` to pass your current environment variables into the container:

```bash
# Pass API keys, tokens, etc. to the container
export OPENAI_API_KEY=sk-...
export GITHUB_TOKEN=ghp_...
sclaude --inherit-env

# Works with all commands
agent --inherit-env fix-bug
vclaude --inherit-env
vagent --inherit-env scrape-data
```

This is useful for passing API keys, tokens, or other configuration that Claude Code or your scripts might need.

Note: Some variables are excluded for safety (PWD, HOME, USER, PATH, SHELL, TERM, HOSTNAME).

### Volume Mounts

Credentials and settings are persisted using Docker named volumes:

| Volume | Container Path | Purpose |
|--------|----------------|---------|
| `claude-credentials` | `/home/claude/.claude` | Settings, history, credentials |
| `claude-config` | `/home/claude/.config/claude` | Additional configuration |

Your project directory is mounted at `/workspace` inside the container.

## Docker Images

### claude-sandbox

Base image for `sclaude` and `agent`.

- Ubuntu 24.04
- Node.js and npm
- Git, curl, tmux
- Non-root `claude` user
- Claude Code CLI pre-installed

```bash
docker build -t claude-sandbox .
```

### claude-sandbox-visual

Extended image for `vclaude` and `vagent` with browser support.

Everything in `claude-sandbox` plus:
- Chrome (or Chromium on ARM64)
- Xvfb virtual display
- noVNC for browser viewing via web interface
- Chrome DevTools MCP server for browser automation

```bash
docker build -f Dockerfile.visual -t claude-sandbox-visual .
```

**Ports:**
- `6080` - noVNC web interface (dynamically mapped)
- `5900` - VNC (internal, proxied by noVNC)
- `9222` - Chrome DevTools Protocol (internal, used by MCP)

## Authentication

On first run, authenticate with Claude:

```bash
sclaude
# Inside the container:
/login
# Follow the prompts
```

Credentials are stored in the `claude-credentials` Docker volume and persist across container restarts.

## Workflows

### Interactive Development

Use `sclaude` for pair programming with Claude on your current branch:

```bash
cd my-project
sclaude
# Chat with Claude, make changes together
# Changes auto-commit on exit
```

### Autonomous Tasks

Use `agent` to delegate tasks. Claude works in isolation, you review before merging:

```bash
agent "refactor database layer"
# Claude works in worktree...
# Review and merge when ready
git merge agent/refactor-database-layer
```

### Web Automation

Use `vclaude` or `vagent` when tasks involve browser interaction:

```bash
vclaude
# Open http://localhost:<port>/vnc.html to watch
# Claude can navigate, click, fill forms, scrape data
```

## Security

- Containers run as non-root user (`claude`)
- Only explicitly mounted directories are accessible
- Network access is available (required for Claude Code)
- Visual variants use `--no-sandbox` for Chrome (container isolation provides sandboxing)

## Troubleshooting

### "not in a git repository"

`agent` and `vagent` require a git repository. Initialize one:

```bash
git init
git commit --allow-empty -m "Initial commit"
```

### Browser not loading

Wait a few seconds after startup. Check the URL printed in the terminal.

### Permission denied

Ensure scripts are executable:

```bash
chmod +x ~/.local/bin/{sclaude,agent,vclaude,vagent}
```

### Docker not running

Start Docker Desktop or the Docker daemon:

```bash
# macOS/Windows: Start Docker Desktop
# Linux:
sudo systemctl start docker
```

## License

MIT
