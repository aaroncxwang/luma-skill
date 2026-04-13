#!/usr/bin/env bash
# Luma MCP Server Setup
# Usage: LUMA_API_KEY=secret-xxx bash setup.sh
set -e

if [ -z "$LUMA_API_KEY" ]; then
  echo "Error: LUMA_API_KEY environment variable is required."
  echo "Get your key from: Luma → Calendar Settings → API"
  echo "Usage: LUMA_API_KEY=secret-xxx bash setup.sh"
  exit 1
fi

echo "→ Installing uv (Python package manager)..."
if ! command -v uv &>/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
else
  echo "  uv already installed: $(uv --version)"
fi

echo "→ Cloning luma-events-mcp..."
LUMA_MCP_DIR="$HOME/luma-events-mcp"
if [ ! -d "$LUMA_MCP_DIR" ]; then
  git clone https://github.com/montaguegabe/luma-events-mcp "$LUMA_MCP_DIR"
else
  echo "  Already cloned at $LUMA_MCP_DIR"
fi

echo "→ Installing Python dependencies..."
cd "$LUMA_MCP_DIR"
uv sync --quiet

echo "→ Saving API key..."
# Add to .env if not already present
ENV_FILE="$HOME/.env"
if ! grep -q "LUMA_API_KEY" "$ENV_FILE" 2>/dev/null; then
  echo "LUMA_API_KEY=$LUMA_API_KEY" >> "$ENV_FILE"
else
  # Update existing entry
  sed -i "s/^LUMA_API_KEY=.*/LUMA_API_KEY=$LUMA_API_KEY/" "$ENV_FILE"
fi

echo "→ Configuring mcporter..."
UV_BIN="$(which uv || echo $HOME/.local/bin/uv)"

# Remove existing config if present
mcporter config remove luma-events 2>/dev/null || true

mcporter config add luma-events \
  --command "$UV_BIN" \
  --args "--directory" --args "$LUMA_MCP_DIR" \
  --args "run" --args "python" --args "-m" --args "luma" \
  --env "LUMA_API_KEY=$LUMA_API_KEY"

echo "→ Testing connection..."
RESULT=$(mcporter list luma-events 2>&1 | grep "tools ·" || echo "")
if echo "$RESULT" | grep -q "tools"; then
  echo "✓ Luma MCP connected — $RESULT"
else
  echo "⚠ Could not verify connection. Run: mcporter list luma-events"
fi

echo ""
echo "✓ Setup complete. Usage:"
echo "  mcporter call luma-events.list_events"
echo "  mcporter call luma-events.create_event name='My Event' start_at=2026-01-01T18:00:00Z end_at=2026-01-01T20:00:00Z"
