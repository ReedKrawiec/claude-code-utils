#!/bin/bash
set -e

INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "AgentContainer Installer"
echo "========================"
echo ""

# Check for Docker
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed or not in PATH"
    echo "Please install Docker first: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check Docker is running
if ! docker info &> /dev/null; then
    echo "Error: Docker daemon is not running"
    echo "Please start Docker and try again"
    exit 1
fi

echo "Building Docker image..."
docker build -t claude-sandbox "$SCRIPT_DIR"
echo ""

# Create install directory if needed
mkdir -p "$INSTALL_DIR"

echo "Installing scripts to $INSTALL_DIR..."

# Install sclaude
cp "$SCRIPT_DIR/sclaude" "$INSTALL_DIR/sclaude"
chmod +x "$INSTALL_DIR/sclaude"
echo "  Installed: sclaude"

# Install agent
cp "$SCRIPT_DIR/agent" "$INSTALL_DIR/agent"
chmod +x "$INSTALL_DIR/agent"
echo "  Installed: agent"

echo ""

# Check if INSTALL_DIR is in PATH
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo "Note: $INSTALL_DIR is not in your PATH"
    echo ""
    echo "Add this to your shell profile (~/.bashrc, ~/.zshrc, etc.):"
    echo ""
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
fi

echo "Installation complete!"
echo ""
echo "First run setup:"
echo "  1. Run 'sclaude' in any directory"
echo "  2. Type '/login' to authenticate with Claude"
echo "  3. Credentials are saved for future sessions"
echo ""
echo "Usage:"
echo "  sclaude          - Interactive Claude session (commits to current branch)"
echo "  agent [name]     - Agent session with isolated worktree"
