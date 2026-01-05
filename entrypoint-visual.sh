#!/bin/bash

# === Auth Restoration ===
AUTH_FILE="/home/claude/.claude.json"
STORED_AUTH="/home/claude/.claude/.claude.json"

if [ -f "$STORED_AUTH" ]; then
    cp "$STORED_AUTH" "$AUTH_FILE"
fi

# === Display Setup (silent) ===
export DISPLAY=:99

# Start virtual framebuffer
Xvfb :99 -screen 0 1920x1080x24 > /dev/null 2>&1 &
XVFB_PID=$!

# Start window manager
(sleep 0.5 && fluxbox > /dev/null 2>&1) &

# Start VNC server
(sleep 0.5 && x11vnc -display :99 -forever -shared -nopw -quiet > /dev/null 2>&1) &

# Start noVNC web server
(sleep 0.5 && websockify --web=/usr/share/novnc 6080 localhost:5900 > /dev/null 2>&1) &

# === Chrome Setup (background) ===
(
    sleep 1

    # Detect architecture
    ARCH=$(uname -m)

    # Find Chrome binary - check multiple locations
    # On ARM64, prefer Playwright's headless_shell because regular chrome crashes with crashpad errors
    if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
        # ARM64: Use Playwright's headless_shell (regular chrome crashes with crashpad errors)
        PLAYWRIGHT_HEADLESS=$(find /home/claude/.cache/ms-playwright /root/.cache/ms-playwright -name "headless_shell" -type f -executable 2>/dev/null | head -1)
        PLAYWRIGHT_CHROME=$(find /home/claude/.cache/ms-playwright /root/.cache/ms-playwright -path "*/chrome-linux/chrome" -type f -executable 2>/dev/null | head -1)

        if [ -n "$PLAYWRIGHT_HEADLESS" ]; then
            BROWSER_BIN="$PLAYWRIGHT_HEADLESS"
        elif [ -n "$PLAYWRIGHT_CHROME" ]; then
            BROWSER_BIN="$PLAYWRIGHT_CHROME"
        else
            echo "No Chrome browser found for ARM64" >&2
            exit 1
        fi
    elif [ -x /usr/bin/google-chrome-stable ] && /usr/bin/google-chrome-stable --version &>/dev/null; then
        BROWSER_BIN="/usr/bin/google-chrome-stable"
    elif [ -x /usr/bin/chromium-browser ] && /usr/bin/chromium-browser --version &>/dev/null; then
        BROWSER_BIN="/usr/bin/chromium-browser"
    else
        # Fallback: Look for Playwright-installed Chrome
        PLAYWRIGHT_HEADLESS=$(find /home/claude/.cache/ms-playwright /root/.cache/ms-playwright -name "headless_shell" -type f -executable 2>/dev/null | head -1)
        PLAYWRIGHT_CHROME=$(find /home/claude/.cache/ms-playwright /root/.cache/ms-playwright -path "*/chrome-linux/chrome" -type f -executable 2>/dev/null | head -1)

        if [ -n "$PLAYWRIGHT_HEADLESS" ]; then
            BROWSER_BIN="$PLAYWRIGHT_HEADLESS"
        elif [ -n "$PLAYWRIGHT_CHROME" ]; then
            BROWSER_BIN="$PLAYWRIGHT_CHROME"
        else
            echo "No Chrome browser found" >&2
            exit 1
        fi
    fi

    "$BROWSER_BIN" \
        --remote-debugging-port=9222 \
        --no-sandbox \
        --disable-gpu \
        --disable-dev-shm-usage \
        --disable-breakpad \
        --disable-background-timer-throttling \
        --disable-backgrounding-occluded-windows \
        --disable-renderer-backgrounding \
        --start-maximized \
        --user-data-dir=/home/claude/.chrome-profile \
        "about:blank" \
        > /dev/null 2>&1
) &
CHROME_PID=$!

# === Configure Chrome DevTools MCP (if needed, silent) ===
if ! grep -q "chrome-devtools" /home/claude/.claude/settings.json 2>/dev/null; then
    claude mcp add chrome-devtools -- npx -y chrome-devtools-mcp@latest --browser-url=http://127.0.0.1:9222 > /dev/null 2>&1 || true
fi

# === Wait for Chrome DevTools to be ready ===
echo -n "Waiting for Chrome..."
for i in {1..30}; do
    if curl -s http://127.0.0.1:9222/json/version > /dev/null 2>&1; then
        echo " ready"
        break
    fi
    sleep 0.5
done

# === Run Command ===
"$@"
EXIT_CODE=$?

# === Cleanup ===
# Kill Chrome
if [ -n "$CHROME_PID" ]; then
    kill $CHROME_PID 2>/dev/null || true
fi

# Kill display
if [ -n "$XVFB_PID" ]; then
    kill $XVFB_PID 2>/dev/null || true
fi

# Save auth
if [ -f "$AUTH_FILE" ]; then
    cp "$AUTH_FILE" "$STORED_AUTH"
fi

exit $EXIT_CODE
