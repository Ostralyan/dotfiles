-- Migrated from tmux (~/.config/tmux/tmux.conf), prefix alt+a.

rex.bind("alt+a>alt+a", "pane.send_key", { key = "alt+a" })
-- tmux join-pane equivalents: pick a tab to move this pane into.
rex.bind("alt+a>j", "pane.move_to_tab")
rex.bind("alt+a>shift+j", "pane.move_to_tab")
rex.bind("alt+a>r", "client.config.reload")
rex.bind("alt+a>c", "client.tab.new")
rex.bind("alt+a>,", "client.tab.rename")
rex.bind("alt+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("alt+a>-", "pane.split", { direction = "down" })
rex.bind("alt+shift+h", "client.tab.previous")
rex.bind("alt+shift+l", "client.tab.next")

-- tmux defaults
rex.bind("alt+a>z", "pane.zoom")
rex.bind("alt+a>x", "pane.close")
rex.bind("alt+a>[", "pane.copy_mode.enter")
rex.bind("alt+a>s", "session.switch")
rex.bind("alt+a>shift+4", "session.rename") -- prefix $
rex.bind("alt+a>o", "pane.focus_next")
rex.bind("alt+a>=", "pane.balance")
for i = 1, 9 do
  rex.bind("alt+a>" .. i, "client.tab.goto", { index = i })
end

-- Resizing (tmux bind -r): plain sequences, plus a repeat mode (alt+a then ctrl+r).
rex.bind("alt+a>ctrl+j", "pane.resize", { amount = 15, direction = "down" })
rex.bind("alt+a>ctrl+k", "pane.resize", { amount = 15, direction = "up" })
rex.bind("alt+a>ctrl+h", "pane.resize", { amount = 15, direction = "left" })
rex.bind("alt+a>ctrl+l", "pane.resize", { amount = 15, direction = "right" })

rex.mode("repeat", { exclusive = true })
rex.bind("alt+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/ctrl+j", "pane.resize", { amount = 15, direction = "down" })
rex.bind("repeat/ctrl+k", "pane.resize", { amount = 15, direction = "up" })
rex.bind("repeat/ctrl+h", "pane.resize", { amount = 15, direction = "left" })
rex.bind("repeat/ctrl+l", "pane.resize", { amount = 15, direction = "right" })

-- Smart pane switching with awareness of Vim splits (vim-tmux-navigator).
-- If vim/nvim/fzf is in the foreground, pass alt+hjkl through; else move focus.
local vim_names = { vi = true, vim = true, nvim = true, view = true, vimx = true,
  lvim = true, vimdiff = true, nvimdiff = true, gvim = true, fzf = true }

local function is_vim(ctx)
  local ok, r = pcall(rex.call, "block.method",
    { session_id = ctx.session_id, block_id = ctx.block_id, method = "process" })
  if not ok or not r or not r.foreground then return false end
  local name = (r.foreground.name or ""):lower()
  return vim_names[name] == true
end

local nav = { h = "left", j = "down", k = "up", l = "right" }

rex.action({ name = "smart_focus", title = "Smart Focus Pane", run = function(ctx, args)
  local key = args.key
  if is_vim(ctx) then
    rex.client.queue("pane.send_key", { key = "alt+" .. key })
  else
    rex.client.queue("pane.focus", { direction = nav[key] })
  end
end })

for key in pairs(nav) do
  rex.bind("alt+" .. key, "smart_focus", { key = key })
end
