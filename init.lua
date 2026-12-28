-- Configuration Neovim (>= 0.12) : base perso + outils Epitech
vim.g.mapleader = ' '

-- Plugins ------------------------------------------------------------------
vim.pack.add {
	{ src = "https://github.com/catppuccin/nvim", name = "catppuccin" }, -- thème
	{ src = "https://github.com/nvim-lualine/lualine.nvim" }, -- barre d'état
	{ src = "https://github.com/folke/snacks.nvim" }, -- picker, explorateur, lazygit
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" }, -- parsers (Rust...)
	{ src = "https://github.com/rachartier/tiny-inline-diagnostic.nvim" }, -- erreurs en ligne
	{ src = "https://github.com/neovim/nvim-lspconfig" }, -- configurations LSP
	{ src = "https://github.com/windwp/nvim-autopairs" }, -- paires automatiques
	{ src = "https://github.com/saghen/blink.lib" },
	{ src = "https://github.com/saghen/blink.cmp" }, -- autocomplétion
	{ src = "https://codeberg.org/andyg/leap.nvim" }, -- sauts dans le texte
}

-- Options ------------------------------------------------------------------
vim.cmd.colorscheme "catppuccin-nvim"
local o = vim.opt
o.showmode = false -- lualine affiche déjà le mode
o.number = true
o.shiftwidth, o.softtabstop = 4, 4
o.tabstop = 8 -- largeur d'affichage d'une tabulation
o.expandtab, o.smartindent = true, true
o.colorcolumn = "81"
o.signcolumn = "yes"
o.scrolloff = 5
o.ignorecase, o.smartcase = true, true
o.undofile = true
o.clipboard = "unnamedplus" -- yy et p utilisent le presse-papiers du système
o.splitright, o.splitbelow = true, true
vim.o.winborder = "rounded"

vim.diagnostic.config({
	virtual_text = false, -- géré par tiny-inline-diagnostic
	severity_sort = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "●",
			[vim.diagnostic.severity.WARN] = "●",
			[vim.diagnostic.severity.INFO] = "●",
			[vim.diagnostic.severity.HINT] = "●",
		},
	},
})

-- Configuration des plugins ------------------------------------------------
require('keywords_doc')
require('lualine').setup()
require('nvim-autopairs').setup {}
require('snacks').setup({
	picker = { enabled = true },
	explorer = { enabled = true },
	lazygit = { enabled = true },
})
require("tiny-inline-diagnostic").setup({
	preset = "ghost",
	options = { multilines = { enabled = true } },
})

local cmp = require('blink.cmp')
cmp.build():pwait()
cmp.setup({
	keymap = {
		["<CR>"] = { "accept", "fallback" },
		["<Tab>"] = { "select_next", "fallback" },
		["<S-Tab>"] = { "select_prev", "fallback" },
		["<Esc>"] = { "cancel", "fallback" },
	},
	completion = { accept = { auto_brackets = { enabled = true } } },
	sources = { default = { "lsp", "path", "snippets", "buffer" } },
})

-- En-tête Epitech ----------------------------------------------------------
local function project_name()
    local root = vim.fs.root(0, ".git") or vim.fn.getcwd()
    return vim.fs.basename(root)
end

local styles = {
    c = { "/*", "** ", "*/" },
    cpp = { "/*", "** ", "*/" },
    make = { "##", "## ", "##" },
    haskell = { "{-", "-- ", "-}" },
}

local function epi_header()
    local s = styles[vim.bo.filetype]
    if not s then
        return vim.notify("Pas d'en-tête pour ce type de fichier")
    end
    local file = vim.fn.expand("%:t")
    local lines = {
        s[1],
        s[2] .. "EPITECH PROJECT, " .. os.date("%Y"),
        s[2] .. project_name(),
        s[2] .. "File description:",
        s[2] .. file,
        s[3],
        "",
    }
    if file:match("%.h$") or file:match("%.hpp$") then
        local guard = file:upper():gsub("[^%w]", "_") .. "_"
        vim.list_extend(lines, {
            "#ifndef " .. guard,
            "    #define " .. guard,
            "",
            "#endif /* !" .. guard .. " */",
        })
    end
    local empty = vim.api.nvim_buf_line_count(0) == 1
        and vim.api.nvim_get_current_line() == ""
    vim.api.nvim_buf_set_lines(0, 0, empty and -1 or 0, false, lines)
end

vim.api.nvim_create_user_command("EpiHeader", epi_header, {})

local group = vim.api.nvim_create_augroup("epitech", {})
local function au(events, opts)
    opts.group = group
    vim.api.nvim_create_autocmd(events, opts)
end

vim.filetype.add({ extension = { h = "c" } })

au("BufNewFile", {
    pattern = { "*.c", "*.h", "*.cpp", "*.hpp", "*.hs", "Makefile" },
    callback = function() vim.schedule(epi_header) end,
})

-- Coding style : espaces en fin de ligne et colonnes > 80 ------------------
vim.api.nvim_set_hl(0, "EpiError", { bg = "#7a2e2e" })

au({ "BufWinEnter", "WinEnter", "FileType" }, {
    callback = function()
        for _, id in ipairs(vim.w.epi_matches or {}) do
            pcall(vim.fn.matchdelete, id)
        end
        vim.w.epi_matches = {}
        if styles[vim.bo.filetype] then
            vim.w.epi_matches = {
                vim.fn.matchadd("EpiError", [[\s\+$]]),
                vim.fn.matchadd("EpiError", [[\%>80v.]]),
            }
        end
    end,
})

-- Coding style : longueur et nombre de fonctions en C ----------------------
local ns = vim.api.nvim_create_namespace("epitech")

local function is_static(func)
    for child in func:iter_children() do
        if child:type() == "storage_class_specifier"
            and vim.treesitter.get_node_text(child, 0) == "static" then
            return true
        end
    end
    return false
end

local function check_functions(buf)
    local ok, parser = pcall(vim.treesitter.get_parser, buf, "c")
    if not ok or not parser then return end
    local root = parser:parse()[1]:root()
    local query = vim.treesitter.query.parse("c",
        "(function_definition body: (compound_statement) @body)")
    local diags, total, public = {}, 0, 0
    local function add(row, msg)
        table.insert(diags, { lnum = row, col = 0, message = msg,
            severity = vim.diagnostic.severity.WARN, source = "epitech" })
    end
    for _, body in query:iter_captures(root, buf) do
        local first, _, last = body:range()
        local length = last - first - 1
        total = total + 1
        if not is_static(body:parent()) then public = public + 1 end
        if length > 20 then
            add(first, "Fonction de " .. length .. " lignes (max 20)")
        end
        if total == 11 or public == 6 then
            add(first, "Trop de fonctions (max 10, dont 5 non static)")
        end
    end
    vim.diagnostic.set(ns, buf, diags)
end

au({ "BufReadPost", "BufNewFile", "TextChanged", "InsertLeave" }, {
    pattern = "*.c",
    callback = function(ev)
        vim.schedule(function()
            if vim.api.nvim_buf_is_valid(ev.buf) then
                vim.api.nvim_buf_call(ev.buf, function()
                    check_functions(ev.buf)
                end)
            end
        end)
    end,
})

au("FileType", {
	pattern = { "c", "cpp", "rust", "python", "haskell", "make" },
	callback = function() pcall(vim.treesitter.start) end,
})

-- LSP ----------------------------------------------------------------------
vim.lsp.config('clangd', {
	cmd = {
		'clangd',
		'--background-index', -- indexe tout le projet
		'--clang-tidy', -- avertissements supplémentaires
		'--header-insertion=never', -- pas de #include automatique
	},
})
vim.lsp.enable({ 'rust_analyzer', 'asm_lsp', 'clangd' })
if vim.fn.executable('pylsp') == 1 then vim.lsp.enable('pylsp') end
if vim.fn.executable('haskell-language-server-wrapper') == 1 then
	vim.lsp.enable('hls')
end

au("LspAttach", {
	callback = function(ev)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf })
	end,
})

-- Raccourcis ---------------------------------------------------------------
local map = vim.keymap.set

-- Snacks
map("n", "<leader>ff", Snacks.picker.files, { desc = "fichiers" })
map("n", "<leader>fg", Snacks.picker.grep, { desc = "rechercher dans le projet" })
map("n", "<leader>fb", Snacks.picker.buffers, { desc = "buffers" })
map("n", "<leader>fd", Snacks.picker.diagnostics, { desc = "diagnostics" })
map("n", "<leader>fs", Snacks.picker.lsp_symbols, { desc = "symboles" })
map("n", "<leader>fS", Snacks.picker.lsp_workspace_symbols, { desc = "symboles du projet" })
map("n", "<leader>fm", vim.lsp.buf.format, { desc = "formater" })
map("n", "<leader>fe", function() Snacks.explorer() end, { desc = "explorateur" })
map("n", "<leader>lg", function() Snacks.lazygit() end, { desc = "lazygit" })

-- Leap
map({ "n", "x", "o" }, "s", "<Plug>(leap)", { desc = "leap" })
map("n", "S", "<Plug>(leap-from-window)", { desc = "leap autres fenêtres" })

-- Epitech
local function make(target)
	return function()
		vim.cmd("silent wall")
		vim.cmd("make " .. target)
		vim.cmd("cwindow")
	end
end

map("n", "<leader>m", make(""), { desc = "make" })
map("n", "<leader>r", make("re"), { desc = "make re" })
map("n", "<leader>c", make("fclean"), { desc = "make fclean" })
map("n", "<leader>t", make("tests_run"), { desc = "tests unitaires" })
map("n", "<leader>h", epi_header, { desc = "en-tête Epitech" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "détail du diagnostic" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
