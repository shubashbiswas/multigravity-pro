#!/bin/bash
set -euo pipefail

REPO="shubashbiswas/multigravity-pro"
BRANCH="main"
RAW="https://raw.githubusercontent.com/$REPO/$BRANCH"
INSTALL_DIR="/usr/local/bin"

# ── helpers ──────────────────────────────────────────────────────────────────
print_step () { echo "  → $1"; }
abort ()       { echo "Error: $1" >&2; exit 1; }

# ── platform ─────────────────────────────────────────────────────────────────
case "$(uname -s)" in
  Darwin)
    PLATFORM="darwin"
    ;;
  Linux)
    PLATFORM="linux"
    ;;
  *)
    abort "unsupported platform. Multigravity currently supports macOS and Linux."
    ;;
esac

# ── preflight ────────────────────────────────────────────────────────────────
command -v curl &>/dev/null || abort "curl is required but not found"

# fall back to ~/.local/bin if /usr/local/bin isn't writable without sudo
if [ ! -w "$INSTALL_DIR" ]; then
  INSTALL_DIR="$HOME/.local/bin"
  mkdir -p "$INSTALL_DIR"
  # warn if not in PATH
  if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo "Warning: $INSTALL_DIR is not in your PATH."
    echo "  Add this to your shell profile (~/.zshrc or ~/.bashrc):"
    echo "    export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
  fi
fi

echo "Installing Multigravity to $INSTALL_DIR ..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd 2>/dev/null || echo "")"

# ── install multigravity script ──────────────────────────────────────────────
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/multigravity" ]; then
  print_step "Installing multigravity from local directory..."
  cp "$SCRIPT_DIR/multigravity" "$INSTALL_DIR/multigravity"
else
  print_step "Downloading multigravity..."
  curl -fsSL "$RAW/multigravity" -o "$INSTALL_DIR/multigravity"
fi
chmod +x "$INSTALL_DIR/multigravity"

# ── install macOS icon ───────────────────────────────────────────────────────
if [ "$PLATFORM" = "darwin" ]; then
  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/icon.icns" ]; then
    print_step "Installing icon from local directory..."
    cp "$SCRIPT_DIR/icon.icns" "$INSTALL_DIR/icon.icns"
  else
    print_step "Downloading icon..."
    curl -fsSL "$RAW/icon.icns" -o "$INSTALL_DIR/icon.icns"
  fi
fi

echo ""
echo "✓ Multigravity installed successfully!"
echo ""
echo "Usage:"
echo "  multigravity help"
echo "  multigravity new <profile-name>"
echo "  multigravity <profile-name>"

if [ "$PLATFORM" = "linux" ]; then
  if ! "$INSTALL_DIR/multigravity" doctor 2>/dev/null | grep -q 'Antigravity: Found'; then
    echo ""
    echo "Note:"
    echo "  Antigravity was not auto-detected yet."
    echo "  On Linux, install Antigravity IDE ('antigravity-ide' or 'antigravity') on PATH."
    echo "  On WSL, install Antigravity IDE on Windows (or inside WSL),"
    echo "  or launch Multigravity with MULTIGRAVITY_APP=/path/to/antigravity."
  fi
fi
