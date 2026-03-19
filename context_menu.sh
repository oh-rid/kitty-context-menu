#!/bin/bash
# Kitty right-click context menu
# Native macOS popup at cursor via compiled Swift binary
#
# copy_on_select clipboard in kitty.conf means:
# - selecting text immediately copies to clipboard
# - "Copy" in menu is confirmation UX (already copied)

KITTY_SOCKET="unix:$(ls /tmp/kitty-sock* 2>/dev/null | head -1)"
MENU_BIN="$HOME/.config/kitty/context_menu_bin"

# Clean previous choice
rm -f /tmp/kitty-menu-choice

# Check clipboard — if it has content, show Copy option
# (selection already copied by copy_on_select)
CLIP_SIZE=$(pbpaste 2>/dev/null | wc -c | tr -d ' ')

if [ "$CLIP_SIZE" -gt 0 ]; then
    ITEMS="Copy,Paste,---,Copy All,New Tab,Clear Screen"
else
    ITEMS="Paste,---,Copy All,New Tab,Clear Screen"
fi

# Show native popup, get choice
CHOICE=$("$MENU_BIN" "$ITEMS" 2>/dev/null)

[ -z "$CHOICE" ] && exit 0

case "$CHOICE" in
    Copy)
        # Already in clipboard via copy_on_select
        # This is just UX confirmation — no action needed
        ;;
    Paste)
        kitty @ --to "$KITTY_SOCKET" action paste_from_clipboard
        ;;
    "Copy All")
        kitty @ --to "$KITTY_SOCKET" get-text --match recent:0 --extent all 2>/dev/null | pbcopy
        ;;
    "New Tab")
        kitty @ --to "$KITTY_SOCKET" launch --type=tab
        ;;
    "Clear Screen")
        kitty @ --to "$KITTY_SOCKET" action clear_terminal_and_scrollback
        ;;
esac
