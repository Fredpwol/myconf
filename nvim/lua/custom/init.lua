local autocmd = vim.api.nvim_create_autocmd
local map = vim.keymap.set
-- Auto resize panes when resizing nvim window
-- autocmd("VimResized", {
--   pattern = "*",
--   command = "tabdo wincmd =",
-- })
--
--
autocmd("VimEnter", { command = "NvimTreeFocus" })


autocmd("BufWritePre", { pattern = "*", command = "lua vim.lsp.buf.format()" })

-- key remaps
map("n", "<C-u>", "<C-u>zz")
map("n", "<C-d>", "<C-d>zz")

-- Remap Ctrl+Arrow keys to Ctrl+h/j/k/l for movement
vim.api.nvim_set_keymap('n', '<C-Left>', '<C-h>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<C-Down>', '<C-j>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<C-Up>', '<C-k>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<C-Right>', '<C-l>', { noremap = true, silent = true })

if vim.lsp.inlay_hint then
  vim.lsp.inlay_hint.enable(true, { 0 })
end
