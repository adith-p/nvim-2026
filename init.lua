---@diagnostic disable: missing-fields

-- =============================================================================
-- Minimal Neovim 0.12 config — uses vim.pack (built-in package manager)
-- =============================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- =============================================================================
-- Options
-- =============================================================================
local opt = vim.opt

opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus" -- share OS clipboard (needs wl-copy/xclip)
opt.undofile = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.hlsearch = true
opt.breakindent = true
opt.inccommand = "split" -- live preview of :s substitutions

opt.wrap = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true

opt.ignorecase = true
opt.smartcase = true
opt.splitbelow = true
opt.splitright = true
opt.updatetime = 250
opt.timeoutlen = 300

opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- =============================================================================
-- Diagnostics
-- =============================================================================
vim.diagnostic.config({
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = " ",
		},
	},
	virtual_text = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = { border = "rounded", source = true },
})

-- =============================================================================
-- Keymaps
-- =============================================================================
local map = function(mode, lhs, rhs, desc)
	vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlight")

-- Window navigation
map("n", "<C-h>", "<C-w>h", "Window left")
map("n", "<C-j>", "<C-w>j", "Window down")
map("n", "<C-k>", "<C-w>k", "Window up")
map("n", "<C-l>", "<C-w>l", "Window right")

-- Resize windows
map("n", "<C-Up>", "<cmd>resize +2<cr>", "Resize up")
map("n", "<C-Down>", "<cmd>resize -2<cr>", "Resize down")
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", "Resize left")
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", "Resize right")

-- Move lines in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", "Move line down")
map("v", "K", ":m '<-2<CR>gv=gv", "Move line up")

-- Keep cursor centred when jumping
map("n", "<C-d>", "<C-d>zz", "Scroll down")
map("n", "<C-u>", "<C-u>zz", "Scroll up")
map("n", "n", "nzzzv", "Next result")
map("n", "N", "Nzzzv", "Prev result")

-- Save / quit
map("n", "<leader>w", "<cmd>w<cr>", "Save")
map("n", "<leader>q", "<cmd>q<cr>", "Quit")
map("n", "<leader>Q", "<cmd>qa!<cr>", "Force quit all")

-- Buffers
map("n", "[b", "<cmd>bprev<cr>", "Prev buffer")
map("n", "]b", "<cmd>bnext<cr>", "Next buffer")
map("n", "<leader>bd", "<cmd>bdelete<cr>", "Delete buffer")

-- Quickfix
map("n", "[q", "<cmd>cprev<cr>", "Prev quickfix")
map("n", "]q", "<cmd>cnext<cr>", "Next quickfix")

-- Diagnostics
map("n", "[d", vim.diagnostic.goto_prev, "Prev diagnostic")
map("n", "]d", vim.diagnostic.goto_next, "Next diagnostic")
map("n", "<leader>e", vim.diagnostic.open_float, "Diagnostic float")
map("n", "<leader>dl", vim.diagnostic.setloclist, "Diagnostic list")

-- File explorer
map("n", "<leader>fe", "<cmd>Explore<cr>", "File explorer")

-- =============================================================================
-- Autocommands
-- =============================================================================
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
	group = augroup("highlight_yank", { clear = true }),
	pattern = "*",
	callback = function()
		vim.highlight.on_yank({ timeout = 200 })
	end,
})

autocmd("BufReadPost", {
	group = augroup("restore_cursor", { clear = true }),
	callback = function()
		local mark = vim.api.nvim_buf_get_mark(0, '"')
		local lcount = vim.api.nvim_buf_line_count(0)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

autocmd("BufWritePre", {
	group = augroup("trim_whitespace", { clear = true }),
	pattern = "*",
	callback = function()
		local pos = vim.api.nvim_win_get_cursor(0)
		vim.cmd([[%s/\s\+$//e]])
		vim.api.nvim_win_set_cursor(0, pos)
	end,
})

autocmd("FileType", {
	group = augroup("close_with_q", { clear = true }),
	pattern = { "help", "man", "qf", "lspinfo", "checkhealth", "query" },
	callback = function(ev)
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
	end,
})

autocmd("BufWritePre", {
	group = augroup("format_on_save", { clear = true }),
	callback = function()
		vim.lsp.buf.format({ async = false })
	end,
})
-- =============================================================================
-- Plugins via vim.pack  (Neovim 0.12 built-in)
-- Run  :pack install  to fetch. Run  :pack update  to update all.
-- =============================================================================
vim.pack.add({
	-- Syntax highlighting
	"https://github.com/nvim-treesitter/nvim-treesitter",

	-- Completion (blink.cmp v2 requires blink.lib)
	"https://github.com/saghen/blink.lib",
	"https://github.com/saghen/blink.cmp",

	-- LSP
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",

	-- Fuzzy finder
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/nvim-telescope/telescope.nvim",

	-- Keymap hints
	"https://github.com/folke/which-key.nvim",

	-- Colorscheme
	"https://github.com/catppuccin/nvim",
}, { confirm = false })

-- =============================================================================
-- Colorscheme
-- =============================================================================
vim.cmd.colorscheme("catppuccin")
-- Transparent background (let terminal bg show through)
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none" })

-- =============================================================================
-- Treesitter
-- =============================================================================
-- vim.pack places plugins in opt/ — packadd loads them onto runtimepath
vim.cmd("packadd nvim-treesitter")

local ts_ok, ts = pcall(require, "nvim-treesitter.configs")
if ts_ok then
	ts.setup({
		auto_install = true,
		highlight = { enable = true },
		indent = { enable = true },
	})
	pcall(function()
		require("nvim-treesitter.install").update("all")
	end)
end

-- =============================================================================
-- Completion  (blink.cmp)
-- =============================================================================
require("blink.cmp").setup({
	completion = {
		documentation = { auto_show = true },
	},
	keymap = {
		["<C-p>"] = { "select_prev", "fallback_to_mappings" },
		["<C-n>"] = { "select_next", "fallback_to_mappings" },
		["<C-y>"] = { "select_and_accept", "fallback" },
		["<C-e>"] = { "cancel", "fallback" },
		["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
		["<C-b>"] = { "scroll_documentation_up", "fallback" },
		["<C-f>"] = { "scroll_documentation_down", "fallback" },
		["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
	},
	fuzzy = { implementation = "lua" },
})

-- =============================================================================
-- LSP  (mason + lspconfig)
-- =============================================================================
local lsp_servers = {
	lua_ls = { Lua = { workspace = { library = vim.api.nvim_get_runtime_file("lua", true) } } },
	pyright = { python = { analysis = { typeCheckingMode = "basic", autoSearchPaths = true } } },
	ts_ls = {},
	bashls = {},
	jsonls = {},
	html = {},
	cssls = {},
}

require("mason").setup()
require("mason-lspconfig").setup()
require("mason-tool-installer").setup({
	ensure_installed = vim.tbl_keys(lsp_servers),
})

for server, settings in pairs(lsp_servers) do
	vim.lsp.config(server, {
		settings = settings,
		on_attach = function(_, bufnr)
			local lmap = function(lhs, rhs, desc)
				vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
			end
			lmap("gd", vim.lsp.buf.definition, "Go to definition")
			lmap("gD", vim.lsp.buf.declaration, "Go to declaration")
			lmap("gr", vim.lsp.buf.references, "References")
			lmap("gi", vim.lsp.buf.implementation, "Implementation")
			lmap("gy", vim.lsp.buf.type_definition, "Type definition")
			lmap("K", vim.lsp.buf.hover, "Hover docs")
			lmap("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
			lmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
			lmap("<leader>f", vim.lsp.buf.format, "Format buffer")
			lmap("<C-s>", vim.lsp.buf.signature_help, "Signature help")
		end,
	})
end

-- =============================================================================
-- Telescope  +  <leader>s* search keymaps
-- =============================================================================
require("telescope").setup({})

local b = require("telescope.builtin")

-- Files & text
map("n", "<leader>sf", b.find_files, "[S]earch [F]iles")
map("n", "<leader>sg", b.live_grep, "[S]earch by [G]rep")
map("n", "<leader>sw", b.grep_string, "[S]earch current [W]ord")
map("n", "<leader>s.", b.oldfiles, "[S]earch recent files")
map("n", "<leader>sb", b.buffers, "[S]earch [B]uffers")
map("n", "<leader><leader>", b.buffers, "[ ] Open buffers")

-- Neovim internals
map("n", "<leader>sh", b.help_tags, "[S]earch [H]elp tags")
map("n", "<leader>sk", b.keymaps, "[S]earch [K]eymaps")
map("n", "<leader>sc", b.commands, "[S]earch [C]ommands")
map("n", "<leader>sm", b.man_pages, "[S]earch [M]an pages")
map("n", "<leader>sq", b.quickfix, "[S]earch [Q]uickfix")
map("n", "<leader>sr", b.registers, "[S]earch [R]egisters")
map("n", "<leader>sp", b.builtin, "[S]earch builtin [P]ickers")
map("n", "<leader>st", b.colorscheme, "[S]earch [T]hemes")

-- LSP
map("n", "<leader>sd", b.diagnostics, "[S]earch [D]iagnostics")
map("n", "<leader>ss", b.lsp_document_symbols, "[S]earch document [S]ymbols")
map("n", "<leader>sS", b.lsp_workspace_symbols, "[S]earch workspace [S]ymbols")

-- Git
map("n", "<leader>sgf", b.git_files, "[S]earch [G]it [F]iles")
map("n", "<leader>sgc", b.git_commits, "[S]earch [G]it [C]ommits")
map("n", "<leader>sgb", b.git_branches, "[S]earch [G]it [B]ranches")

-- Current buffer fuzzy + resume
map("n", "<leader>s/", b.current_buffer_fuzzy_find, "[S]earch [/] current buffer")
map("n", "<leader>sR", b.resume, "[S]earch [R]esume last picker")

-- =============================================================================
-- Which-key  (keymap hints)
-- =============================================================================
require("which-key").setup({
	spec = {
		{ "<leader>s", group = "[S]earch", icon = { icon = "", color = "green" } },
		{ "<leader>sg", group = "[S]earch [G]it" },
	},
})

-- uncomment to auto-update all plugins on startup:
-- vim.pack.update()
