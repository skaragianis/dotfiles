vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float)
-- Pressing <Esc> in normal mode clears the search highlight
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { silent = true })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local bufnr = args.buf
    vim.keymap.set("n", "<leader>ih", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
    end, { buffer = bufnr, desc = "Toggle inlay hints" })
    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { buffer = bufnr, desc = "Code action" })
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = bufnr, desc = "Rename symbol" })
  end,
})
vim.keymap.set('n', '-', "<CMD>Oil --float<CR>", { desc = "Open parent directory" })
vim.keymap.set("n", "<leader>t", "<CMD>Neotree toggle filesystem right<CR>", { desc = "Toggle file tree" })
vim.keymap.set("n", "<leader>nf", "<CMD>Neotree show filesystem right<CR>", { desc = "Neo-tree Filesystem" })
vim.keymap.set("n", "<leader>nb", "<CMD>Neotree show buffers right<CR>", { desc = "Neo-tree Buffers" })
vim.keymap.set("n", "<leader>ng", "<CMD>Neotree show git_status right<CR>", { desc = "Neo-tree Git Status" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center" })
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search match and center" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Prev search match and center" })
vim.keymap.set("n", "<C-f>", "<C-f>zz", { desc = "Page down and center" })
vim.keymap.set("n", "<C-b>", "<C-b>zz", { desc = "Page up and center" })
-- Move between splits; at the edge, carry on into the next tmux or Rex pane.
-- Both pass these keys to Neovim (see ~/.tmux.conf and ~/.config/rex/init.lua),
-- so Neovim has to hand focus back. tmux goes first, as it may run inside Rex.
local function navigate(key, dir, tmux_flag)
  vim.keymap.set('n', '<C-' .. key .. '>', function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(key)
    if vim.api.nvim_get_current_win() ~= win then return end
    if vim.env.TMUX then
      vim.system({ 'tmux', 'select-pane', '-t', vim.env.TMUX_PANE, tmux_flag })
    elseif vim.env.REX_BLOCK then
      vim.system({ 'rex', 'focus', dir })
    end
  end, { silent = true, desc = 'Focus ' .. dir })
end

navigate('h', 'left', '-L')
navigate('j', 'down', '-D')
navigate('k', 'up', '-U')
navigate('l', 'right', '-R')
vim.keymap.set("n", "<C-w>|", "<C-w>v", { desc = "Split right" })
vim.keymap.set("n", "<C-w>-", "<C-w>s", { desc = "Split below" })
vim.keymap.set("n", "<C-w>%", "<C-w>v", { desc = "Split right" })
vim.keymap.set("n", '<C-w>"', "<C-w>s", { desc = "Split below" })
