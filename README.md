# AgentContainer

A sandboxed Docker environment for running [Claude Code](https://claude.ai) safely, with utilities for both interactive sessions and autonomous agent-driven workflows.

## Features

- **Isolated execution** — Claude Code runs in a Docker container, keeping your host system safe
- **Git worktree integration** — Agent mode creates isolated branches for each task
- **Automatic commits** — Changes are committed automatically after sessions
- **Full Claude Code access** — Settings, history, and plugins are mounted from your host

## Quick Start

### Build the Docker image

```bash
docker build -t claude-sandbox .
```

### Interactive mode (`sclaude`)

Run an interactive Claude Code session in the sandbox. Changes commit to your current branch when the session ends.

```bash
sclaude
```

### Agent mode (`agent`)

Run Claude with a specific prompt. Creates an isolated git worktree so you can review changes before merging.

```bash
agent "Add unit tests for the auth module"
```

This will:
1. Create a new branch: `agent/add-unit-tests-for-the-auth-module`
2. Set up a worktree at `/tmp/agent-worktrees/<repo>/<branch>`
3. Run Claude with your prompt
4. Commit the results
5. Provide commands to review, merge, or clean up

## Installation

### Prerequisites

- [Docker](https://docs.docker.com/get-docker/) installed and running
- Git
- Bash shell

### Quick Install

Clone the repository and run the install script:

```bash
git clone https://github.com/your-username/agent-container.git
cd agent-container
./install.sh
```

The install script will:
1. Build the `claude-sandbox` Docker image
2. Copy `sclaude` and `agent` to `~/.local/bin/`
3. Make the scripts executable

### Manual Installation

If you prefer to install manually:

```bash
# Build the Docker image
docker build -t claude-sandbox .

# Copy scripts to your PATH
cp sclaude agent ~/.local/bin/
chmod +x ~/.local/bin/sclaude ~/.local/bin/agent
```

### First Run

On first run, you'll need to authenticate:

```bash
sclaude
# Inside the container, type: /login
# Follow the prompts to authenticate
# Credentials are saved for future sessions
```

### Custom Install Location

To install to a different directory:

```bash
INSTALL_DIR=/usr/local/bin ./install.sh
```

## Configuration

### Volume Mounts

The container mounts these directories from your host:

| Host | Container | Purpose |
|------|-----------|---------|
| `~/.claude` | `/home/claude/.claude` | Settings, history, plugins |
| `~/.config/claude` | `/home/claude/.config/claude` | Additional config |
| `~/.claude.json` | `/home/claude/.claude.json` | Auth credentials |
| Current directory | `/workspace` | Your project files |

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `AGENT_WORKTREE_DIR` | `/tmp/agent-worktrees` | Base directory for agent worktrees |

## Docker Image Details

The `claude-sandbox` image includes:

- Ubuntu 24.04 base
- Node.js and npm
- git and curl
- Non-root `claude` user (required for `--dangerously-skip-permissions`)
- Claude Code CLI pre-installed

## Workflows

### Interactive Development

Use `sclaude` when you want to work with Claude interactively on your current branch:

```bash
cd my-project
sclaude
# Work with Claude...
# Changes are committed when you exit
```

### Autonomous Tasks

Use `agent` to delegate a specific task to Claude in isolation:

```bash
agent "Refactor the database layer to use connection pooling"

# Review the changes
git diff main..agent/refactor-the-database-layer-to-use-connection-pooling

# Merge if satisfied
git merge agent/refactor-the-database-layer-to-use-connection-pooling

# Or discard
git branch -D agent/refactor-the-database-layer-to-use-connection-pooling
```

## Security

Running Claude Code in a Docker container provides isolation from your host system. The container runs as a non-root user (`claude`) and only has access to explicitly mounted directories.

## License

MIT
