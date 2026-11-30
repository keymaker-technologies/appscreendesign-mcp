#!/usr/bin/env bash
# Register the AppScreenDesign remote MCP server with Claude Code.
set -euo pipefail
claude mcp add --transport http appscreendesign https://appscreendesign.com/mcp
claude mcp list
