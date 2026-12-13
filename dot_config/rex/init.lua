local prefix = "ctrl+b>"

local function bind(key, action, args)
  rex.bind(prefix .. key, action, args)
end

-- bind('shift+\\', "pane.split", { direction = "right" })  -- replaced: tmux wins (~/.tmux.conf:32), by your decision
rex.bind("ctrl+b>shift+\\", "pane.split", { direction = "right" })
bind('shift+5', "pane.split", { direction = "down" })
bind('h', "pane.focus", { direction = "left" })
bind('j', "pane.focus", { direction = "down" })
bind('k', "pane.focus", { direction = "up" })
bind('l', "pane.focus", { direction = "right" })

-- Replaced by the vim-aware navigation below (like vim-tmux-navigator):
-- rex.bind('ctrl+h', "pane.focus", { direction = "left" })
-- rex.bind('ctrl+j', "pane.focus", { direction = "down" })
-- rex.bind('ctrl+k', "pane.focus", { direction = "up" })
-- rex.bind('ctrl+l', "pane.focus", { direction = "right" })
-- When the focused pane runs (n)vim or tmux, the key goes to it: Neovim moves between its
-- own windows and calls `rex focus <dir>` at the edge. Otherwise Rex moves focus.
local TERMINAL = "com.superlogical.terminal"
local function is_vim(block_id)
  local p = rex.block.call(TERMINAL, "process", { block_id = block_id })
  local fg = p and p.foreground
  if not fg then return false end
  for _, n in ipairs({ fg.name, fg.argv0 }) do
    -- tmux too: tmux (with your is_vim bindings) and Neovim decide where the key goes.
    if n and n:match("^g?n?vim?x?$") or n == "view" or n == "vimdiff" or n == "nvimdiff" or n == "tmux" then
      return true
    end
  end
  return false
end
for key, dir in pairs({ ["ctrl+h"] = "left", ["ctrl+j"] = "down", ["ctrl+k"] = "up", ["ctrl+l"] = "right" }) do
  rex.bind(key, function(ctx, ev)
    if ctx.block_id and is_vim(ctx.block_id) then
      return false -- not handled: Rex sends the key to the terminal (vim)
    end
    rex.call("session.focus_direction", { session_id = ctx.session_id, direction = dir })
    return true
  end)
end

-- ===== cmd+k (your decision) =====
-- cmd+k clears the terminal instead of opening the session picker (Rex default).
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

-- ===== tmux (~/.tmux.conf) =====
-- ~/.tmux.conf:32 (bind |) is the ctrl+b>shift+\ line above, replacing the old one in place.
rex.bind("ctrl+b>r", "client.config.reload")                      -- ~/.tmux.conf:8
rex.bind("ctrl+b>-", "pane.split", { direction = "down" })        -- ~/.tmux.conf:33
-- ctrl+b starts sequences, so pressing it twice sends ctrl+b to the program.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- ===== Ghostty (~/.config/ghostty/config) =====
-- No keybind in this file has a Rex counterpart; nothing to bind.
