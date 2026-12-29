require("config.lazy")

vim.wo.relativenumber = true
local opt = vim.opt
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.title = false
opt.titlestring = ""

require("mason").setup()
local ls = require("luasnip")
vim.keymap.set({"i"}, "<Tab>", function() ls.expand() end, {silent = true})
vim.keymap.set({"i", "s"}, "<Tab>", function() ls.jump(1) end, {silent = true})
vim.keymap.set({"i", "s"}, "<S-Tab>", function() ls.jump(-1) end, {silent = true})
vim.keymap.set({"i", "s"}, "<C-E>", function()
	if ls.choice_active() then
		ls.change_choice(1)
	end
end, {silent = true})

vim.filetype.add({ extension = { goose = 'goose'}})
vim.lsp.config('goose', {
    cmd = { 'goose', 'lsp' },
    filetypes = { 'goose' },
    root_markers = { '.git' },
})
vim.lsp.config('lua_ls', {
    settings = { Lua = { diagnostics = { globals = {'vim'} } } },
})

vim.lsp.enable({"lua_ls", "pyright", "clangd", "cssls", "elixir_ls", "ts_ls", 'goose', 'rust_analyzer'})

-- Colorscheme and statusline; follows kitty's light/dark (see lua/config/theme.lua)
require("config.theme")
