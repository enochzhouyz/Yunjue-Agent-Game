#!/usr/bin/env bash
set -e

# Install uv if not present (https://docs.astral.sh/uv/getting-started/installation/)
if ! command -v uv &> /dev/null; then
    echo "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
fi

# Sync main project (creates .venv from pyproject.toml)
uv sync

# Create and use a separate venv for dynamic tools (crawl4ai, playwright)
uv venv .dynamic_tools_venv
source .dynamic_tools_venv/bin/activate

uv pip install -U crawl4ai
crawl4ai-setup
playwright install-deps

# System packages: run with sudo if you have permission, or install npm manually
if command -v sudo &> /dev/null; then
    sudo apt-get update
    sudo apt-get install -y npm
else
    echo "Skipping apt install (no sudo). Install npm manually if needed."
fi

# Global npm package (optional)
if command -v npm &> /dev/null; then
    npm install -g @openai/codex
else
    echo "npm not found. Install Node/npm then run: npm install -g @openai/codex"
fi
