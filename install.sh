#!/bin/bash
# Install kitty-context-menu
# Native macOS right-click context menu for Kitty terminal

set -e

KITTY_CONF="$HOME/.config/kitty"

echo "Installing kitty-context-menu..."

# Check kitty exists
if ! command -v kitty &>/dev/null; then
    echo "Error: kitty not found. Install it first: https://sw.kovidgoyal.net/kitty/"
    exit 1
fi

# Check macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo "Error: macOS only (uses NSMenu for native popup)"
    exit 1
fi

# Check Swift compiler
if ! command -v swiftc &>/dev/null; then
    echo "Error: swiftc not found. Install Xcode Command Line Tools: xcode-select --install"
    exit 1
fi

# Create config dir
mkdir -p "$KITTY_CONF"

# Copy files
cp context_menu.sh "$KITTY_CONF/"
cp context_menu.swift "$KITTY_CONF/"
chmod +x "$KITTY_CONF/context_menu.sh"

# Compile Swift binary
echo "Compiling native menu binary..."
swiftc "$KITTY_CONF/context_menu.swift" -o "$KITTY_CONF/context_menu_bin" -framework Cocoa
echo "Compiled: $KITTY_CONF/context_menu_bin"

# Check if kitty.conf already has our config
if grep -q "context_menu.sh" "$KITTY_CONF/kitty.conf" 2>/dev/null; then
    echo "kitty.conf already configured — skipping"
else
    echo "" >> "$KITTY_CONF/kitty.conf"
    cat >> "$KITTY_CONF/kitty.conf" << 'EOF'

# --- kitty-context-menu ---
# Right-click context menu (native macOS popup)
allow_remote_control socket-only
listen_on unix:/tmp/kitty-sock
copy_on_select clipboard

mouse_map right press ungrabbed discard_event
mouse_map right release ungrabbed launch --type=background ~/.config/kitty/context_menu.sh
# --- end kitty-context-menu ---
EOF
    echo "Added config to kitty.conf"
fi

echo ""
echo "Done! Restart kitty (Cmd+Q → reopen) to activate."
echo ""
echo "Menu items:"
echo "  Copy       — selected text (auto-copied on selection)"
echo "  Paste      — from clipboard"
echo "  Copy All   — entire scrollback to clipboard"
echo "  New Tab    — open new kitty tab"
echo "  Clear Screen — clear terminal + scrollback"
