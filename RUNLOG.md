# Run Log

## 2026-01-05: Fix dynamic port allocation for vclaude/vagent

### Problem
`vclaude` failed with port conflict error:
```
docker: Error response from daemon: Bind for 0.0.0.0:6080 failed: port is already allocated.
```

The scripts attempted to find an available port manually, but this approach had race conditions and was unnecessarily complex.

### Root Cause
- Scripts were exposing both VNC (5900) and noVNC (6080) ports externally
- Port 5900 and 9222 are only used internally (noVNC proxies VNC, MCP uses Chrome DevTools)
- Manual port finding logic was error-prone

### Changes Made

#### `vclaude`
- Use Docker's dynamic port allocation (`-p 0:6080`) instead of manual port finding
- Start container detached, query allocated port with `docker port`, then attach
- Removed VNC port 5900 exposure (internal only)
- Added cleanup trap to stop container on exit

#### `vagent`
- Same dynamic port allocation approach
- Removed VNC port 5900 exposure
- Simplified tmux status line (URL printed to stdout instead)

#### `entrypoint-visual.sh`
- Removed hardcoded "Browser visible at: http://localhost:6080" message
- Now just prints "Display server ready" since actual port is determined by docker run

#### `CLAUDE.md`
- Updated port documentation to clarify:
  - 6080: noVNC (dynamically mapped to host)
  - 5900: VNC (internal only)
  - 9222: Chrome DevTools Protocol (internal only)

### Result
Multiple `vclaude`/`vagent` instances can now run simultaneously, each getting a unique dynamically-allocated port.
