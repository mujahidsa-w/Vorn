#!/usr/bin/env bash
set -euo pipefail

echo "[1/4] Installing Blender (headless-capable)"
sudo apt-get update
sudo apt-get install -y --no-install-recommends blender
sudo apt-get clean
sudo rm -rf /var/lib/apt/lists/*

echo "[2/4] Installing Python MCP SDK"
python -m pip install --user --upgrade pip
python -m pip install --user -r requirements-blender-mcp.txt

echo "[3/4] Installing Claude Code CLI"
npm install -g @anthropic-ai/claude-code

echo "[4/4] Checking tools"
blender --version | head -n 2
claude --version
python -c "import mcp; print('MCP Python SDK: OK')"

echo "Setup complete. Authenticate Claude with: claude"
