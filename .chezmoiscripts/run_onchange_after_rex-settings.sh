#!/bin/sh
# Apply Rex.app settings that live in macOS preferences, not init.lua.
# Mirrors the Ghostty look (catppuccin mocha, FantasqueSansM 16, warp cursor).
# Needs Rex.app running with Remote Control on (Settings > General); skips otherwise.
# Edit this file to re-run it on the next `chezmoi apply`.

command -v rex >/dev/null 2>&1 || { echo "rex-settings: rex not installed, skipping"; exit 0; }
rex config reload >/dev/null 2>&1 || true

# Target this Mac's Rex.app (a paired phone is also an app client).
client=$(rex client ls --json 2>/dev/null | jq -r '[.clients[] | select(.info.kind == "app" and .info.platform == "macos" and .principal.transport == "unix" and .connection_state == "connected")][0].client_id // empty')
[ -n "$client" ] || { echo "rex-settings: Rex.app not connected, skipping"; exit 0; }

set_() { rex -C "$client" do "$@" >/dev/null 2>&1 || echo "rex-settings: could not apply $1 (is Rex.app running with Remote Control on?)"; }

set_ client.setting.terminal.keyboard.option value=sends_alt
set_ client.setting.terminal.typography.font "value=FantasqueSansM Nerd Font Mono"
set_ client.setting.terminal.typography.size value=16
set_ client.setting.terminal.cursor.shaders value=true
set_ client.setting.terminal.cursor.shader value=warp
set_ client.setting.interface.appearance.style value=glass
set_ client.setting.interface.appearance.scheme value=dark

# Theme: import Ghostty's mocha (Rex saves it as "Imported Theme" and selects it).
# Skip if a custom dark theme is already set, to avoid duplicate imports.
if ! defaults read com.superlogical.rex Workspace.darkThemeID 2>/dev/null | grep -q '^custom-'; then
  set_ client.theme.import "path=$HOME/.config/ghostty/themes/catppuccin-mocha.conf"
fi
exit 0
