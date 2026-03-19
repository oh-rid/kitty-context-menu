#!/bin/bash
# Uninstall kitty-context-menu

KITTY_CONF="$HOME/.config/kitty"

echo "Removing kitty-context-menu..."

rm -f "$KITTY_CONF/context_menu.sh"
rm -f "$KITTY_CONF/context_menu.swift"
rm -f "$KITTY_CONF/context_menu_bin"
rm -f "$KITTY_CONF/context_menu.py"

# Remove config block from kitty.conf
if [[ -f "$KITTY_CONF/kitty.conf" ]]; then
    sed -i '' '/# --- kitty-context-menu ---/,/# --- end kitty-context-menu ---/d' "$KITTY_CONF/kitty.conf"
    echo "Removed config from kitty.conf"
fi

echo "Done. Restart kitty to apply."
