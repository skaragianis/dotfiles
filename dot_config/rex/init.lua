local prefix = "ctrl+b>"

local function bind(key, action, args)
  rex.bind(prefix .. key, action, args)
end

-- bind('shift+\\', "pane.split", { direction = "right" })  -- replaced: tmux wins (~/.tmux.conf:32), by your decision
rex.bind("ctrl+b>shift+\\", "pane.split", { direction = "right" })
bind('shift+5', "pane.split", { direction = "right" })
bind('h', "pane.focus", { direction = "left" })
bind('j', "pane.focus", { direction = "down" })
bind('k', "pane.focus", { direction = "up" })
bind('l', "pane.focus", { direction = "right" })

-- prefix + HJKL moves the pane itself (~/.tmux.conf swap-pane bindings).
bind('shift+h', "pane.move", { direction = "left" })
bind('shift+j', "pane.move", { direction = "down" })
bind('shift+k', "pane.move", { direction = "up" })
bind('shift+l', "pane.move", { direction = "right" })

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
-- prefix + n/p moves between tabs, prefix + )/( between sessions (tmux defaults).
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>shift+0", "session.next")
rex.bind("ctrl+b>shift+9", "session.previous")
-- ctrl+b starts sequences, so pressing it twice sends ctrl+b to the program.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- ===== prefix + = (~/.config/tmux/equalize.sh) =====
-- Even out the window: n panes become a grid of ceil(sqrt(n)) columns, with the
-- leftover panes going to the first columns. Floating layers are left alone.
local function equalize(ctx)
  local sid = ctx.session_id
  local view, err = rex.call("session.view", { session_id = sid })
  if not view then error(err) end
  local root
  for _, w in ipairs(view.windows) do
    if w.window_id == view.active_window_id then
      for _, l in ipairs(w.layers) do
        if l.kind == "tiled" then root = l.layout end
      end
    end
  end

  local ids = {}
  local function walk(node)
    if not node then return end
    if node.split then
      walk(node.split.before)
      walk(node.split.after)
    elseif node.block_id then
      ids[#ids + 1] = node.block_id
    end
  end
  walk(root)
  local n = #ids
  if n < 2 then return end

  local function place(id, anchor, direction, ratio)
    local ok, move_err = rex.call("session.move_block", {
      session_id = sid, block_id = id, anchor_block_id = anchor,
      direction = direction, side = "after", ratio = ratio,
    })
    if not ok then error(move_err) end
  end

  -- Every pane but the first is moved exactly once, so none of the old splits
  -- survive. Column heads go first, then each column is filled downwards. Each
  -- split leaves the "before" pane 1/k of the space that k parts still share.
  local cols = math.ceil(math.sqrt(n))
  local columns, i = {}, 1
  for c = 1, cols do
    local rows = math.floor(n / cols) + (c <= n % cols and 1 or 0)
    columns[c] = {}
    for r = 1, rows do columns[c][r] = ids[i]; i = i + 1 end
  end
  for c = 2, cols do
    place(columns[c][1], columns[c - 1][1], "horizontal", 1 / (cols - c + 2))
  end
  for _, col in ipairs(columns) do
    for r = 2, #col do
      place(col[r], col[r - 1], "vertical", 1 / (#col - r + 2))
    end
  end
end
rex.action{ name = "equalize_panes", title = "Equalize Panes", run = equalize }
rex.bind("ctrl+b>=", "equalize_panes")

-- ===== Ghostty (~/.config/ghostty/config) =====
-- No keybind in this file has a Rex counterpart; nothing to bind.
