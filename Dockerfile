FROM ubuntu:24.04

RUN apt-get update && apt-get install -y \
    curl \
    git \
    nodejs \
    npm \
    sudo \
    tmux \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user (Claude Code blocks --dangerously-skip-permissions as root)
RUN useradd -m -s /bin/bash claude && \
    echo "claude ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER claude
WORKDIR /home/claude

RUN curl -fsSL https://claude.ai/install.sh | bash

ENV PATH="/home/claude/.local/bin:${PATH}"

# Entrypoint script that restores/saves .claude.json from the mounted volume
RUN echo '#!/bin/bash\n\
AUTH_FILE="/home/claude/.claude.json"\n\
STORED_AUTH="/home/claude/.claude/.claude.json"\n\
\n\
# Restore auth from volume if it exists\n\
if [ -f "$STORED_AUTH" ]; then\n\
    cp "$STORED_AUTH" "$AUTH_FILE"\n\
fi\n\
\n\
# Run the command\n\
"$@"\n\
EXIT_CODE=$?\n\
\n\
# Save auth back to volume if it exists\n\
if [ -f "$AUTH_FILE" ]; then\n\
    cp "$AUTH_FILE" "$STORED_AUTH"\n\
fi\n\
\n\
exit $EXIT_CODE' > /home/claude/entrypoint.sh && chmod +x /home/claude/entrypoint.sh

WORKDIR /workspace

ENTRYPOINT ["/home/claude/entrypoint.sh", "/bin/bash", "-c"]
