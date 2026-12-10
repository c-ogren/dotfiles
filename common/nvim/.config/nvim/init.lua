--------------------------------------------------
-- Leader
--------------------------------------------------

vim.g.mapleader = " "
vim.g.maplocalleader = " "

--------------------------------------------------
-- Options
--------------------------------------------------

vim.opt.updatetime = 250
-- Default 1000ms makes keys that start a mapping (e.g. leader) feel laggy.
vim.opt.timeoutlen = 300

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.scrolloff = 8

vim.opt.termguicolors = true
vim.opt.undofile = true
vim.opt.clipboard = "unnamedplus"

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2

vim.opt.signcolumn = "yes"

vim.opt.cursorline = true
vim.opt.cursorlineopt = "both"

vim.opt.guicursor = {
	"n-v-c:block-Cursor",
	"i-ci-ve:ver25-Cursor",
	"r-cr:hor20-Cursor",
	"o:hor50-Cursor",
}

vim.opt.completeopt = {
	"menu",
	"menuone",
	"noselect",
}

-- Neovim 0.11+
vim.o.winborder = "rounded"
--------------------------------------------------
-- Italic keywords
--------------------------------------------------

-- Treesitter captures to italicize. Add a language
-- suffix to scope one to a single filetype,
-- e.g. "@keyword.modifier.rust".
local italic_groups = {
	"@keyword", -- let, impl, where, var, typedef
	"@keyword.return", -- return, yield
	"@keyword.function", -- fn, function
	"@keyword.modifier", -- pub, const, static, extern, readonly, private
	"@keyword.type", -- struct, enum, union, interface, class
	"@keyword.coroutine", -- async, await
	"@keyword.import", -- use, import, export, #include
	"@keyword.conditional", -- if, else, match, switch, case
	"@keyword.repeat", -- for, while, loop, do
	"@keyword.exception", -- try, catch, throw
}

-- Merge style attrs into a group while keeping the
-- theme's colors. Undefined captures fall back to their
-- parent (@keyword.return.rust -> @keyword.return -> @keyword).
local function add_style(group, attrs)
	local name = group
	local hl = vim.api.nvim_get_hl(0, { name = name, link = false })

	while vim.tbl_isempty(hl) and name:find("%.") do
		name = name:gsub("%.[^.]*$", "")
		hl = vim.api.nvim_get_hl(0, { name = name, link = false })
	end

	vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", hl, attrs))
end

--------------------------------------------------
-- Deutan-friendly highlights
--------------------------------------------------

-- One palette for inline, sign, and float diagnostics.
local diagnostic_colors = {
	Error = "#ffa198", -- salmon
	Warn = "#e3b341", -- yellow
	Info = "#79c0ff", -- light blue
	Hint = "#b7fcfe", -- pale cyan
	Ok = "#39c5cf", -- cyan
}

-- Underline shape per severity, so they differ
-- without relying on color.
local diagnostic_underlines = {
	Error = "undercurl",
	Warn = "underdashed",
	Info = "underdotted",
	Hint = "underdotted",
	Ok = "underline",
}

local function apply_highlights()
	for _, group in ipairs(italic_groups) do
		add_style(group, { italic = true })
	end

	-- Bold function definitions only. Calls and LSP
	-- function tokens otherwise fall back to @function,
	-- so pin them to the plain style first.
	for _, group in ipairs({
		"@function.call",
		"@function.method.call",
		"@lsp.type.function",
		"@lsp.type.method",
	}) do
		add_style(group, {})
	end

	add_style("@function", { bold = true })
	add_style("@function.method", { bold = true })

	local float_bg = "#1f2428"
	local border = "#6e7681"

	-- Main editor
	vim.api.nvim_set_hl(0, "Normal", {
		bg = "NONE",
	})

	-- Line numbers
	vim.api.nvim_set_hl(0, "LineNr", {
		fg = "#6e7681",
	})

	vim.api.nvim_set_hl(0, "CursorLineNr", {
		fg = "#ffffff",
		bg = "#30363d",
		bold = true,
	})

	-- Current line
	vim.api.nvim_set_hl(0, "CursorLine", {
		bg = "#21262d",
	})

	-- Cursor
	vim.api.nvim_set_hl(0, "Cursor", {
		fg = "#0d1117",
		bg = "#ffffff",
	})

	-- Floating windows
	vim.api.nvim_set_hl(0, "NormalFloat", {
		bg = float_bg,
	})

	vim.api.nvim_set_hl(0, "FloatBorder", {
		bg = float_bg,
		fg = border,
	})

	vim.api.nvim_set_hl(0, "FloatTitle", {
		bg = float_bg,
	})

	-- Completion menu
	vim.api.nvim_set_hl(0, "Pmenu", {
		bg = float_bg,
	})

	vim.api.nvim_set_hl(0, "PmenuSel", {
		bg = "#30363d",
		fg = "#ffffff",
		bold = true,
	})

	vim.api.nvim_set_hl(0, "PmenuSbar", {
		bg = float_bg,
	})

	vim.api.nvim_set_hl(0, "PmenuThumb", {
		bg = border,
	})

	-- Diagnostics
	--
	-- Severity is shown by color, sign icon, and
	-- underline shape. Errors are also bold.
	for severity, color in pairs(diagnostic_colors) do
		local bold = severity == "Error"

		vim.api.nvim_set_hl(0, "Diagnostic" .. severity, {
			fg = color,
			bold = bold,
		})

		vim.api.nvim_set_hl(0, "DiagnosticVirtualText" .. severity, {
			fg = color,
			bold = bold,
		})

		vim.api.nvim_set_hl(0, "DiagnosticFloating" .. severity, {
			bg = float_bg,
			fg = color,
			bold = bold,
		})

		vim.api.nvim_set_hl(0, "DiagnosticUnderline" .. severity, {
			sp = color,
			[diagnostic_underlines[severity]] = true,
		})
	end

	-- Diff mode (:diffthis, fugitive, diffview)
	--
	-- Matches GitSigns and delta:
	-- Add = blue, Change = yellow, Delete = salmon.
	-- No fg on add/change, so syntax colors show through.
	vim.api.nvim_set_hl(0, "DiffAdd", {
		bg = "#0f2a4a",
	})

	vim.api.nvim_set_hl(0, "DiffChange", {
		bg = "#262c36",
	})

	vim.api.nvim_set_hl(0, "DiffText", {
		bg = "#4a3d10",
		bold = true,
	})

	vim.api.nvim_set_hl(0, "DiffDelete", {
		bg = "#3b1b1d",
		fg = "#ffa198",
	})

	-- Search
	add_style("CurSearch", { bold = true })

	-- GitSigns
	--
	-- Add    = blue
	-- Change = yellow
	-- Delete = salmon
	--
	-- Avoids relying on green/red distinction.
	vim.api.nvim_set_hl(0, "GitSignsAdd", {
		fg = "#58a6ff",
	})

	vim.api.nvim_set_hl(0, "GitSignsUntracked", {
		fg = "#58a6ff",
	})

	vim.api.nvim_set_hl(0, "GitSignsChange", {
		fg = "#e3b341",
	})

	vim.api.nvim_set_hl(0, "GitSignsChangedelete", {
		fg = "#e3b341",
	})

	vim.api.nvim_set_hl(0, "GitSignsDelete", {
		fg = "#ffa198",
	})

	vim.api.nvim_set_hl(0, "GitSignsTopdelete", {
		fg = "#ffa198",
	})

	-- Telescope
	vim.api.nvim_set_hl(0, "TelescopeNormal", {
		bg = float_bg,
	})

	vim.api.nvim_set_hl(0, "TelescopeBorder", {
		bg = float_bg,
		fg = border,
	})

	vim.api.nvim_set_hl(0, "TelescopePromptNormal", {
		bg = float_bg,
	})

	vim.api.nvim_set_hl(0, "TelescopeResultsNormal", {
		bg = float_bg,
	})

	vim.api.nvim_set_hl(0, "TelescopePreviewNormal", {
		bg = float_bg,
	})

	vim.api.nvim_set_hl(0, "TelescopeSelection", {
		bg = "#30363d",
		fg = "#ffffff",
		bold = true,
	})

	-- JSON: the theme gives object keys (@property.json) its string
	-- colour, so keys and values read as one light blue. Keys take the
	-- keyword orange instead: blue against orange stays distinct in the
	-- colourblind palette. Covers jsonc too (tsconfig.json, same parser).
	vim.api.nvim_set_hl(0, "@property.json", { link = "@keyword" })

	-- Embedded terminal
	vim.api.nvim_set_hl(0, "TerminalNormal", {
		bg = float_bg,
	})

	-- Same ANSI palette as Ghostty, so :terminal output
	-- looks the same as outside nvim. The colorscheme's
	-- own slot 8 is nearly the float background, which
	-- hid zsh autosuggestions.
	for i, color in ipairs({
		"#161b22",
		"#e5534b",
		"#58a6ff",
		"#d29922",
		"#1f6feb",
		"#f6fec1",
		"#39c5cf",
		"#768390",
		"#484f58",
		"#ffa198",
		"#79c0ff",
		"#e3b341",
		"#58a6ff",
		"#db61a2",
		"#b7fcfe",
		"#ffffff",
	}) do
		vim.g["terminal_color_" .. (i - 1)] = color
	end
end

-- Reapply custom colors whenever a colorscheme loads.
vim.api.nvim_create_autocmd("ColorScheme", {
	callback = apply_highlights,
})

--------------------------------------------------
-- General keymaps
--------------------------------------------------

vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })

vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })

vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Find buffers" })

vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Help tags" })

vim.keymap.set("n", "<leader>fw", "<cmd>Telescope grep_string<CR>", { desc = "Grep word under cursor" })

vim.keymap.set("n", "<leader>fr", "<cmd>Telescope lsp_references<CR>", { desc = "LSP references" })

vim.keymap.set("n", "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "Document symbols" })

vim.keymap.set("n", "<leader>fS", "<cmd>Telescope lsp_workspace_symbols<CR>", { desc = "Workspace symbols" })

vim.keymap.set("n", "<leader>fd", "<cmd>Telescope diagnostics<CR>", { desc = "Diagnostics" })

vim.keymap.set("n", "<leader>fk", "<cmd>Telescope keymaps<CR>", { desc = "Keymaps" })

vim.keymap.set("n", "<leader>fo", "<cmd>Telescope oldfiles<CR>", { desc = "Recent files" })

vim.keymap.set("n", "<leader>fc", "<cmd>Telescope resume<CR>", { desc = "Resume last picker" })

--------------------------------------------------
-- File explorer
--------------------------------------------------

vim.keymap.set("n", "<leader>n", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })

--------------------------------------------------
-- LSP
--------------------------------------------------

vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "LSP Hover" })

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })

vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })

vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { desc = "LSP Implementation" })

vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "LSP Rename" })

vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "LSP Code Action" })

vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, { desc = "LSP Signature Help" })

--------------------------------------------------
-- Jump history
--------------------------------------------------

vim.keymap.set("n", "<C-h>", "<C-o>", { desc = "Jump Back" })

vim.keymap.set("n", "<C-l>", "<C-i>", { desc = "Jump Forward" })

--------------------------------------------------
-- Save / buffers
--------------------------------------------------

vim.keymap.set("n", "<leader>w", "<cmd>w<CR>", { desc = "Save" })

vim.keymap.set("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })

vim.keymap.set("n", "<S-h>", "<cmd>bprev<CR>", { desc = "Previous buffer" })

--------------------------------------------------
-- Window navigation
--------------------------------------------------

vim.keymap.set("n", "<leader>h", "<C-w>h", { desc = "Move to left window" })

vim.keymap.set("n", "<leader>j", "<C-w>j", { desc = "Move to bottom window" })

vim.keymap.set("n", "<leader>k", "<C-w>k", { desc = "Move to top window" })

vim.keymap.set("n", "<leader>l", "<C-w>l", { desc = "Move to right window" })

--------------------------------------------------
-- Search / scrolling QoL
--------------------------------------------------

vim.keymap.set("n", "<leader><space>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Page down and center" })

vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Page up and center" })

vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result and center" })

vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result and center" })

--------------------------------------------------
-- Visual mode QoL
--------------------------------------------------

vim.keymap.set("v", "<", "<gv", { desc = "Indent left and keep selection" })

vim.keymap.set("v", ">", ">gv", { desc = "Indent right and keep selection" })

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move line down" })

vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move line up" })

vim.keymap.set("x", "<leader>p", [["_dP]], { desc = "Paste without replacing register" })

vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })

--------------------------------------------------
-- Embedded terminal
--------------------------------------------------

vim.keymap.set("n", "<leader>tt", function()
	-- Windows: 'shell' stays cmd.exe (the compile-and-run commands
	-- below rely on its quoting), but the terminal itself is PowerShell.
	if vim.fn.has("win32") == 1 and vim.fn.executable("pwsh") == 1 then
		vim.cmd("botright 10split | terminal pwsh -NoLogo")
	else
		vim.cmd("botright 10split | terminal")
	end
	vim.cmd("startinsert")
end, {
	desc = "Open terminal at bottom",
})

vim.api.nvim_create_autocmd("TermOpen", {
	callback = function()
		vim.wo.winhighlight = "Normal:TerminalNormal"
	end,
})

vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

--------------------------------------------------
-- Diagnostics
--------------------------------------------------

-- A distinct icon per severity, so they differ
-- without relying on color.
local diagnostic_icons = {
	[vim.diagnostic.severity.ERROR] = " ",
	[vim.diagnostic.severity.WARN] = " ",
	[vim.diagnostic.severity.INFO] = " ",
	[vim.diagnostic.severity.HINT] = " ",
}

vim.diagnostic.config({
	virtual_text = {
		prefix = function(diagnostic)
			return diagnostic_icons[diagnostic.severity]
		end,
	},

	signs = {
		text = diagnostic_icons,
	},

	underline = true,
	severity_sort = true,

	float = {
		border = "rounded",
		source = true,
	},
})

vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })

vim.keymap.set("n", "[d", function()
	vim.diagnostic.jump({
		count = -1,
		float = true,
	})
end, {
	desc = "Previous diagnostic",
})

vim.keymap.set("n", "]d", function()
	vim.diagnostic.jump({
		count = 1,
		float = true,
	})
end, {
	desc = "Next diagnostic",
})

vim.keymap.set("n", "<leader>xd", vim.diagnostic.setloclist, { desc = "Diagnostics location list" })

--------------------------------------------------
-- Rust-specific config
--------------------------------------------------

vim.g.rustaceanvim = {
	tools = {
		-- rustaceanvim can automatically use clippy
		-- when it is installed.
		enable_clippy = true,
	},
}

-- Path for a compiled binary. Windows only runs files with an
-- executable extension, and clang/rustc `-o name` adds none there.
local function exe_path(base)
	return vim.fn.has("win32") == 1 and base .. ".exe" or base
end

-- Name of the Cargo binary a file belongs to: the bin whose
-- entry file it is, else the bin with the deepest folder
-- holding it (src/bin/foo/util.rs -> foo, src/util.rs -> the
-- src/main.rs bin). Asks cargo, so [[bin]] paths and renames
-- work. nil when cargo fails or the crate has no binaries.
local function cargo_bin_for(root, file)
	local result = vim.system({
		"cargo",
		"metadata",
		"--no-deps",
		"--format-version",
		"1",
		"--manifest-path",
		root .. "/Cargo.toml",
	}):wait()

	if result.code ~= 0 then
		return nil
	end

	-- normalize: Windows paths use backslashes.
	file = vim.fs.normalize(file)

	local manifest = vim.fs.normalize(root .. "/Cargo.toml")
	local best, best_len

	for _, package in ipairs(vim.json.decode(result.stdout).packages) do
		if vim.fs.normalize(package.manifest_path) == manifest then
			for _, target in ipairs(package.targets) do
				if vim.tbl_contains(target.kind, "bin") then
					local src = vim.fs.normalize(target.src_path)

					if src == file then
						return target.name
					end

					local dir = vim.fs.dirname(src) .. "/"

					if file:sub(1, #dir) == dir and #dir > (best_len or 0) then
						best, best_len = target.name, #dir
					end
				end
			end
		end
	end

	return best
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "rust",

	callback = function()
		vim.opt_local.shiftwidth = 4
		vim.opt_local.tabstop = 4

		-- Same key as C's compile-and-run. Inside a Cargo
		-- project, cargo run (the current file's binary when in
		-- src/bin/); otherwise rustc the lone file.
		vim.keymap.set("n", "<leader>cr", function()
			vim.cmd("write")

			local root = vim.fs.root(0, "Cargo.toml")
			local cmd

			if root then
				local bin = cargo_bin_for(root, vim.fn.expand("%:p"))

				cmd = "cd " .. vim.fn.shellescape(root) .. " && cargo run"

				if bin then
					cmd = cmd .. " --bin " .. vim.fn.shellescape(bin)
				end
			else
				local file = vim.fn.expand("%:p")
				local output = exe_path(vim.fn.expand("%:p:r"))

				cmd = "rustc -g "
					.. vim.fn.shellescape(file)
					.. " -o "
					.. vim.fn.shellescape(output)
					.. " && "
					.. vim.fn.shellescape(output)
			end

			vim.cmd("botright 12split | terminal " .. cmd)
			vim.cmd("startinsert")
		end, {
			buffer = true,
			desc = "Compile and run Rust",
		})

		vim.keymap.set("n", "<leader>rr", function()
			vim.cmd.RustLsp("runnables")
		end, {
			buffer = true,
			desc = "Rust runnables",
		})

		vim.keymap.set("n", "<leader>rd", function()
			vim.cmd.RustLsp("debuggables")
		end, {
			buffer = true,
			desc = "Rust debuggables",
		})

		vim.keymap.set("n", "<leader>rm", function()
			vim.cmd.RustLsp("expandMacro")
		end, {
			buffer = true,
			desc = "Expand Rust macro",
		})

		vim.keymap.set("n", "K", function()
			vim.cmd.RustLsp({ "hover", "actions" })
		end, {
			buffer = true,
			desc = "Rust hover actions",
		})
	end,
})

--------------------------------------------------
-- C config
--------------------------------------------------

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "cpp" },

	-- match clang-format's default (LLVM style, 2-space indent)
	callback = function()
		vim.opt_local.shiftwidth = 2
		vim.opt_local.tabstop = 2
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "c",

	callback = function(args)
		vim.keymap.set("n", "<leader>cr", function()
			vim.cmd("write")

			local file = vim.fn.expand("%:p")
			local output = exe_path(vim.fn.expand("%:p:r"))

			-- clang matches clangd's diagnostics; fall back to
			-- gcc where clang isn't installed.
			local cc = vim.fn.executable("clang") == 1 and "clang" or "gcc"

			vim.cmd(
				"botright 12split | terminal "
					.. cc
					.. " -Wall -Wextra -Wpedantic -g "
					.. vim.fn.shellescape(file)
					.. " -o "
					.. vim.fn.shellescape(output)
					.. " && "
					.. vim.fn.shellescape(output)
			)

			vim.cmd("startinsert")
		end, {
			buffer = args.buf,
			desc = "Compile and run C",
		})
	end,
})

--------------------------------------------------
-- Java config
--------------------------------------------------

-- Directory a Java file's package hangs off, derived from
-- its `package` line (src/com/ex/Main.java with
-- `package com.ex;` -> src). Falls back to the file's dir.
-- Used by jdtls (build-less projects) and the javac linter.
local function java_source_root(bufnr)
	-- normalize: Windows paths use backslashes.
	local dir = vim.fs.normalize(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":p:h"))

	for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)) do
		local pkg = line:match("^%s*package%s+([%w_%.]+)%s*;")

		if pkg then
			local suffix = "/" .. pkg:gsub("%.", "/")

			if dir:sub(-#suffix) == suffix then
				return dir:sub(1, -#suffix - 1)
			end

			break
		end
	end

	return dir
end

--------------------------------------------------
-- Lazy.nvim bootstrap
--------------------------------------------------

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end

vim.opt.rtp:prepend(lazypath)

--------------------------------------------------
-- Plugins
--------------------------------------------------

require("lazy").setup({

	------------------------------------------------
	-- GitHub colorblind theme
	------------------------------------------------

	{
		"projekt0n/github-nvim-theme",
		name = "github-theme",
		lazy = false,
		priority = 1000,

		config = function()
			require("github-theme").setup({
				options = {
					transparent = true,
					styles = {
						comments = "italic",
					},
				},
			})

			vim.cmd.colorscheme("github_dark_colorblind")
		end,
	},

	------------------------------------------------
	-- LSP
	------------------------------------------------

	{
		"neovim/nvim-lspconfig",

		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
		},

		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			-- Use mise's TypeScript 6 as the fallback tsserver when a
			-- project has none. vim.system throws if mise isn't on PATH
			-- (e.g. nvim launched from rofi), hence the pcall. Failure
			-- must not stop the rest of the LSP setup (clangd).
			local ok, result = pcall(function()
				return vim.system({
					"mise",
					"where",
					"npm:typescript@6",
				}, { text = true }):wait()
			end)

			local init_options

			if ok and result.code == 0 then
				init_options = {
					tsserver = {
						fallbackPath = vim.trim(result.stdout) .. "/node_modules/typescript/lib",
					},
				}
			else
				vim.notify(
					"Could not locate TypeScript 6 through mise; ts_ls will use the project's TypeScript:\n"
						.. (ok and result.stderr or tostring(result)),
					vim.log.levels.WARN
				)
			end

			vim.lsp.config("ts_ls", {
				cmd = {
					"typescript-language-server",
					"--stdio",
				},

				init_options = init_options,

				filetypes = {
					"javascript",
					"javascriptreact",
					"typescript",
					"typescriptreact",
				},

				root_markers = {
					"tsconfig.json",
					"package.json",
					".git",
				},
			})

			vim.lsp.enable("ts_ls")

			-- TypeScript 7 (the native compiler) ships no tsserver.js, so
			-- ts_ls can't use it; it has its own language server instead
			-- (`tsc --lsp`, the `tsc` config in nvim-lspconfig). Use that in
			-- projects whose TypeScript is 7 or newer, and ts_ls elsewhere.
			local function ts7_root(bufnr)
				local root = vim.fs.root(bufnr, "node_modules")
				if not root then
					return nil
				end
				local f = io.open(vim.fs.joinpath(root, "node_modules/typescript/package.json"))
				if not f then
					return nil
				end
				local ok, pkg = pcall(vim.json.decode, f:read("*a"))
				f:close()
				local version = ok and type(pkg) == "table" and vim.version.parse(pkg.version or "")
				if version and version.major >= 7 then
					return root
				end
			end

			vim.lsp.config("ts_ls", {
				root_dir = function(bufnr, on_dir)
					if not ts7_root(bufnr) then
						on_dir(vim.fs.root(bufnr, { "tsconfig.json", "package.json", ".git" }))
					end
				end,
			})

			vim.lsp.config("tsc", {
				-- The project's own tsc: the one on PATH is mise's
				-- TypeScript 6, which has no language server. (Wrapping
				-- lspconfig's own root_dir doesn't work: overriding the
				-- config reloads lsp/tsc.lua and loses the tsc it found.)
				cmd = function(dispatchers, config)
					local tsc = vim.fs.joinpath(config.root_dir, "node_modules/.bin/tsc")
					return vim.lsp.rpc.start({ tsc, "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
				end,
				root_dir = function(bufnr, on_dir)
					local root = ts7_root(bufnr)
					if root then
						on_dir(root)
					end
				end,
			})
			vim.lsp.enable("tsc")

			vim.lsp.config("clangd", {
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--header-insertion=iwyu",
					"--completion-style=detailed",
				},

				root_markers = {
					"compile_commands.json",
					"compile_flags.txt",
					".clangd",
					".clang-format",
					".git",
				},
			})

			vim.lsp.enable("clangd")

			-- Java: completion, signature help, hover,
			-- imports, refactors. Needs `jdtls` on PATH
			-- (AUR: jdtls).
			vim.lsp.config("jdtls", {
				-- Maven/Gradle/Ant root if there is one
				-- (multi-module markers win). Otherwise the
				-- package's source root, so plain .java
				-- files get full checking instead of
				-- "non-project file, only syntax errors".
				root_dir = function(bufnr, on_dir)
					on_dir(vim.fs.root(bufnr, {
						{ "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" },
						{ "pom.xml", "build.gradle", "build.gradle.kts", "build.xml" },
					}) or java_source_root(bufnr))
				end,

				-- One workspace per full root path; the
				-- lspconfig default keys on the basename,
				-- so every `src` root would share one.
				cmd = function(dispatchers, config)
					local data_dir = vim.fn.stdpath("cache")
						.. "/jdtls/workspace/"
						.. config.root_dir:gsub("[/\\:]", "%%")

					return vim.lsp.rpc.start({ "jdtls", "-data", data_dir }, dispatchers, {
						cwd = config.cmd_cwd,
						env = config.cmd_env,
						detached = config.detached,
					})
				end,

				settings = {
					java = {
						-- Build-less roots are already the
						-- source root (see root_dir).
						project = {
							sourcePaths = {
								".",
							},
						},

						signatureHelp = {
							enabled = true,
						},

						completion = {
							-- Suggest e.g. assertEquals before
							-- the static import exists.
							favoriteStaticMembers = {
								"org.junit.jupiter.api.Assertions.*",
								"org.mockito.Mockito.*",
								"java.util.Objects.requireNonNull",
							},
						},
					},
				},
			})

			-- Without jdtls, Java falls back to the javac
			-- linter instead of erroring on every open.
			if vim.fn.executable("jdtls") == 1 then
				vim.lsp.enable("jdtls")
			end
		end,
	},

	------------------------------------------------
	-- Completion
	------------------------------------------------

	{
		"hrsh7th/nvim-cmp",

		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"L3MON4D3/LuaSnip",
		},

		config = function()
			local cmp = require("cmp")

			cmp.setup({
				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},

				mapping = cmp.mapping.preset.insert({
					["<C-Space>"] = cmp.mapping.complete(),

					["<C-n>"] = cmp.mapping.select_next_item(),
					["<C-p>"] = cmp.mapping.select_prev_item(),

					["<CR>"] = cmp.mapping.confirm({
						select = true,
					}),
				}),

				sources = cmp.config.sources({
					{ name = "nvim_lsp" },
					{ name = "buffer" },
					{ name = "path" },
				}),

				window = {
					completion = {
						border = "rounded",

						winhighlight = "Normal:Pmenu,"
							.. "FloatBorder:FloatBorder,"
							.. "CursorLine:PmenuSel,"
							.. "Search:None",
					},

					documentation = {
						border = "rounded",

						winhighlight = "Normal:Pmenu,"
							.. "FloatBorder:FloatBorder,"
							.. "CursorLine:PmenuSel,"
							.. "Search:None",
					},
				},
			})
		end,
	},

	------------------------------------------------
	-- Treesitter
	------------------------------------------------

	{
		"nvim-treesitter/nvim-treesitter",

		-- Current Treesitter should not be
		-- lazy-loaded.
		lazy = false,

		build = ":TSUpdate",

		config = function()
			local parsers = {
				"typescript",
				"tsx",
				"javascript",
				"rust",
				"c",
				"cpp",
				"java",
				"lua",
				"json",
				"css",
				"scss",
				"html",
				"diff",
				"regex",
			}

			require("nvim-treesitter").install(parsers)

			vim.api.nvim_create_autocmd("FileType", {
				pattern = {
					"typescript",
					"typescriptreact",
					"javascript",
					"javascriptreact",
					"c",
					"cpp",
					"java",
					"rust",
					"lua",
					"json",
					"css",
					"scss",
					"html",
				},

				callback = function()
					local ok = pcall(vim.treesitter.start)

					if ok then
						vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end,
			})
		end,
	},

	------------------------------------------------
	-- Indent guides
	------------------------------------------------

	{
		"lukas-reineke/indent-blankline.nvim",

		main = "ibl",

		event = {
			"BufReadPre",
			"BufReadPost",
			"BufNewFile",
		},

		opts = {
			indent = {
				char = "│",
			},

			scope = {
				enabled = true,
				show_start = true,
				show_end = true,
				injected_languages = true,
			},
		},
	},

	------------------------------------------------
	-- GitSigns
	------------------------------------------------

	{
		"lewis6991/gitsigns.nvim",

		config = function()
			require("gitsigns").setup({

				-- Shape + color.
				-- Better than color alone.
				signs = {
					add = {
						text = "+",
					},

					change = {
						text = "~",
					},

					delete = {
						text = "_",
					},

					topdelete = {
						text = "‾",
					},

					changedelete = {
						text = "~",
					},

					untracked = {
						text = "?",
					},
				},

				on_attach = function(bufnr)
					local gs = require("gitsigns")

					local function map(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, {
							buffer = bufnr,
							desc = desc,
						})
					end

					map("n", "]c", function()
						gs.nav_hunk("next")
					end, "Next Git hunk")

					map("n", "[c", function()
						gs.nav_hunk("prev")
					end, "Previous Git hunk")

					map("n", "<leader>gs", gs.stage_hunk, "Stage Git hunk")

					map("n", "<leader>gr", gs.reset_hunk, "Reset Git hunk")

					map("n", "<leader>gp", gs.preview_hunk, "Preview Git hunk")

					map("n", "<leader>gb", function()
						gs.blame_line({
							full = true,
						})
					end, "Blame line")

					map("n", "<leader>gd", gs.diffthis, "Git diff buffer")
				end,
			})
		end,
	},

	------------------------------------------------
	-- Linting
	------------------------------------------------

	{
		"mfussenegger/nvim-lint",

		config = function()
			local lint = require("lint")

			-- Manual TypeScript project check.
			lint.linters.tsc_no_emit = {
				cmd = "pnpm",
				stdin = false,

				args = {
					"exec",
					"tsc",
					"--noEmit",
					"--pretty",
					"false",
				},

				ignore_exitcode = true,

				parser = require("lint.parser").from_pattern("([^%(]+)%((%d+),(%d+)%)%: error TS%d+%: (.+)", {
					"file",
					"lnum",
					"col",
					"message",
				}, {
					source = "tsc",
					severity = vim.diagnostic.severity.ERROR,
				}),
			}

			-- Java compile check: errors + -Xlint warnings.
			--
			-- -sourcepath lets sibling classes resolve.
			-- Class files go to a cache dir, not the
			-- project.
			local severities = {
				error = vim.diagnostic.severity.ERROR,
				warning = vim.diagnostic.severity.WARN,
				note = vim.diagnostic.severity.INFO,
			}

			lint.linters.javac = {
				cmd = "javac",
				stdin = false,
				stream = "stderr",
				ignore_exitcode = true,

				args = {
					"-Xlint:all",
					"-proc:none",
					"-implicit:none",
					"-d",
					vim.fn.stdpath("cache") .. "/javac-lint",
					"-sourcepath",
					function()
						return java_source_root(0)
					end,
				},

				-- javac prints a header line, the source
				-- line, a caret line marking the column,
				-- then indented detail lines.
				parser = function(output, bufnr)
					local bufname = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":p")
					local diagnostics = {}
					local current

					for line in vim.gsplit(output, "\n") do
						local file, lnum, kind, msg = line:match("^(.+%.java):(%d+): (%a+): (.*)$")

						if file then
							current = nil

							if vim.fn.fnamemodify(file, ":p") == bufname then
								current = {
									lnum = tonumber(lnum) - 1,
									col = 0,
									message = msg,
									severity = severities[kind] or vim.diagnostic.severity.ERROR,
									source = "javac",
									after_caret = false,
								}

								table.insert(diagnostics, current)
							end
						elseif current and line:match("^%s*%^%s*$") then
							current.col = line:find("^", 1, true) - 1
							current.after_caret = true
						elseif current and current.after_caret and line:match("^  %S") then
							current.message = current.message .. "\n" .. vim.trim(line)
						end
					end

					return diagnostics
				end,
			}

			-- ESLint runs automatically.
			--
			-- tsc does NOT run on every save because
			-- project-wide tsc can be expensive.
			--
			-- Rust diagnostics/clippy are handled by
			-- rustaceanvim/rust-analyzer.
			lint.linters_by_ft = {
				java = {
					"javac",
				},

				typescript = {
					"eslint",
				},

				typescriptreact = {
					"eslint",
				},

				javascript = {
					"eslint",
				},

				javascriptreact = {
					"eslint",
				},
			}

			vim.api.nvim_create_autocmd("BufWritePost", {
				callback = function(args)
					-- jdtls already reports Java errors (with
					-- the real classpath); javac is only the
					-- fallback when jdtls isn't running.
					if
						vim.bo[args.buf].filetype == "java"
						and #vim.lsp.get_clients({
							bufnr = args.buf,
							name = "jdtls",
						}) > 0
					then
						return
					end

					-- Strudel files use the javascript filetype,
					-- but ESLint doesn't know Strudel's globals.
					local filename = vim.api.nvim_buf_get_name(args.buf)
					if filename:match("%.str$") or filename:match("%.std$") then
						return
					end

					lint.try_lint()
				end,
			})

			vim.keymap.set("n", "<leader>tc", function()
				lint.try_lint("tsc_no_emit")
			end, {
				desc = "TypeScript project check",
			})
		end,
	},

	------------------------------------------------
	-- Formatting
	------------------------------------------------

	{
		"stevearc/conform.nvim",

		config = function()
			local conform = require("conform")

			-- A formatter that fails (prettier on broken JSON, say) shows as
			-- a diagnostic on the line it names, refreshed on every format and
			-- cleared once the file formats. conform on its own notifies only
			-- the first failure in a row, without the error, so saving a
			-- still-broken file again said nothing.
			local format_ns = vim.api.nvim_create_namespace("format_result")

			local function show_format_result(bufnr, err)
				if not vim.api.nvim_buf_is_valid(bufnr) then
					return
				end
				-- Only a formatter's own failure; "No formatters available"
				-- (Markdown, plain text) isn't a problem with the file.
				local source = err and err:match("^Formatter '([^']+)'")
				if not source then
					vim.diagnostic.reset(format_ns, bufnr)
					return
				end
				-- prettier: "SyntaxError: ... (4:1)"; rustfmt: "--> <stdin>:2:13".
				local line, col = err:match("%((%d+):(%d+)%)")
				if not line then
					line, col = err:match(":(%d+):(%d+)")
				end
				local message = (err:gsub("^Formatter '[^']+' error: ", "")):match("[^\n]+") or err
				message = message
					:gsub("^%[error%]%s*", "")
					:gsub(vim.pesc(vim.api.nvim_buf_get_name(bufnr)) .. ":%s*", "")
					:gsub("%s*%(%d+:%d+%)$", "")
				vim.diagnostic.set(format_ns, bufnr, {
					{
						lnum = line and tonumber(line) - 1 or 0,
						col = col and tonumber(col) - 1 or 0,
						severity = vim.diagnostic.severity.ERROR,
						source = source,
						message = message,
					},
				})
			end

			conform.setup({
				formatters_by_ft = {
					typescript = {
						"prettier",
					},

					typescriptreact = {
						"prettier",
					},

					javascript = function(bufnr)
						local filename = vim.api.nvim_buf_get_name(bufnr)

						if filename:match("%.str$") or filename:match("%.std$") then
							return {
								"prettier_strudel",
							}
						end

						return {
							"prettier",
						}
					end,

					javascriptreact = {
						"prettier",
					},

					json = {
						"prettier",
					},

					-- JSON with comments: tsconfig.json, .jsonc
					jsonc = {
						"prettier",
					},

					rust = {
						"rustfmt",
					},

					c = {
						"clang_format",
					},

					cpp = {
						"clang_format",
					},

					lua = {
						"stylua",
					},
				},

				formatters = {
					prettier_strudel = {
						inherit = "prettier",
						append_args = {
							"--parser",
							"babel",
						},
					},
				},

				-- A function, so every save's result reaches
				-- show_format_result.
				format_on_save = function(bufnr)
					return {
						timeout_ms = 500,
						lsp_format = "fallback",
					}, function(err)
						show_format_result(bufnr, err)
					end
				end,

				-- Failures show as diagnostics instead (above).
				notify_on_error = false,
			})

			vim.keymap.set("n", "<leader>fm", function()
				local bufnr = vim.api.nvim_get_current_buf()
				conform.format({
					async = true,
					lsp_format = "fallback",
				}, function(err)
					show_format_result(bufnr, err)
				end)
			end, {
				desc = "Format buffer",
			})
		end,
	},

	------------------------------------------------
	-- Nvim Tree
	------------------------------------------------

	{
		"nvim-tree/nvim-tree.lua",

		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},

		opts = {},
	},

	------------------------------------------------
	-- Telescope
	------------------------------------------------

	{
		"nvim-telescope/telescope.nvim",

		dependencies = {
			"nvim-lua/plenary.nvim",
		},

		config = function()
			require("telescope").setup({
				defaults = {

					borderchars = {
						"─",
						"│",
						"─",
						"│",
						"╭",
						"╮",
						"╯",
						"╰",
					},

					vimgrep_arguments = {
						"rg",
						"--color=never",
						"--no-heading",
						"--with-filename",
						"--line-number",
						"--column",
						"--smart-case",
						"--hidden",
						"--glob=!.git/*",
					},
				},

				pickers = {
					find_files = {
						theme = "dropdown",
						hidden = true,

						find_command = {
							"rg",
							"--files",
							"--hidden",
							"--glob=!.git/*",
						},
					},

					live_grep = {
						theme = "dropdown",

						additional_args = function()
							return {
								"--hidden",
								"--glob=!.git/*",
							}
						end,
					},
				},
			})
		end,
	},

	------------------------------------------------
	-- Autopairs
	------------------------------------------------

	{
		"windwp/nvim-autopairs",

		event = "InsertEnter",

		opts = {},
	},

	------------------------------------------------
	-- Rust
	------------------------------------------------

	{
		"mrcjkb/rustaceanvim",

		version = "^9",

		-- rustaceanvim handles its own lazy
		-- initialization.
		lazy = false,
	},

	{
		"saecki/crates.nvim",

		event = {
			"BufRead Cargo.toml",
		},

		config = true,
	},

	------------------------------------------------
	-- Which-key
	------------------------------------------------

	{
		"folke/which-key.nvim",

		event = "VeryLazy",

		opts = {
			preset = "modern",
		},
	},

	------------------------------------------------
	-- Flash
	------------------------------------------------

	{
		"folke/flash.nvim",

		event = "VeryLazy",

		opts = {},

		keys = {
			{
				"s",
				mode = {
					"n",
					"x",
					"o",
				},

				function()
					require("flash").jump()
				end,

				desc = "Flash",
			},

			-- Not in visual mode: nvim-surround owns visual `S`.
			{
				"S",
				mode = {
					"n",
					"o",
				},

				function()
					require("flash").treesitter()
				end,

				desc = "Flash Treesitter",
			},

			{
				"r",
				mode = "o",

				function()
					require("flash").remote()
				end,

				desc = "Remote Flash",
			},

			{
				"R",
				mode = {
					"o",
					"x",
				},

				function()
					require("flash").treesitter_search()
				end,

				desc = "Treesitter Search",
			},

			{
				"<C-s>",
				mode = "c",

				function()
					require("flash").toggle()
				end,

				desc = "Toggle Flash Search",
			},
		},
	},

	------------------------------------------------
	-- Surround
	------------------------------------------------

	{
		"kylechui/nvim-surround",

		version = "*",
		event = "VeryLazy",

		opts = {},
	},

	------------------------------------------------
	-- Trouble
	------------------------------------------------

	{
		"folke/trouble.nvim",

		cmd = "Trouble",

		opts = {},

		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<CR>",
				desc = "Diagnostics",
			},

			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<CR>",
				desc = "Buffer diagnostics",
			},

			{
				"<leader>xs",
				"<cmd>Trouble symbols toggle focus=false<CR>",
				desc = "Symbols",
			},

			{
				"<leader>xr",
				"<cmd>Trouble lsp toggle focus=false win.position=right<CR>",
				desc = "LSP refs/defs",
			},

			{
				"<leader>xl",
				"<cmd>Trouble loclist toggle<CR>",
				desc = "Location list",
			},

			{
				"<leader>xq",
				"<cmd>Trouble qflist toggle<CR>",
				desc = "Quickfix list",
			},
		},
	},

	------------------------------------------------
	-- Strudel (local plugin, ~/dev/strudel-play.nvim)
	------------------------------------------------

	{
		dir = "~/dev/strudel-play.nvim",
		-- Skip on machines without the checkout (e.g. Windows).
		cond = vim.fn.isdirectory(vim.fn.expand("~/dev/strudel-play.nvim")) == 1,
		build = "npm ci",
		-- Not lazy: it registers the .str filetype at startup.
		lazy = false,

		opts = {
			-- Gold, so playing events stand out from blue selections.
			highlight = { bg = "#4a3d10", fg = "#e3b341", bold = true },
		},

		keys = {
			{
				"<leader>sp",
				"<cmd>StrudelPlay<CR>",
				desc = "Strudel play / update",
			},
			{
				"<leader>ss",
				"<cmd>StrudelStop<CR>",
				desc = "Strudel stop",
			},
			{
				"<leader>sq",
				"<cmd>StrudelQuit<CR>",
				desc = "Strudel quit engine",
			},
		},
	},

	------------------------------------------------
	--- Cloak
	------------------------------------------------

	{
		"laytan/cloak.nvim",
		config = function()
			require("cloak").setup({
				enabled = true,
				cloak_character = "*",
				patterns = {
					{
						file_pattern = ".env*",
						cloak_pattern = "=.+",
					},
				},
			})
		end,
	},
	------------------------------------------------
	-- Oil
	------------------------------------------------

	{
		"stevearc/oil.nvim",

		opts = {
			view_options = {
				show_hidden = true,
			},
		},

		keys = {
			{
				"-",
				"<cmd>Oil<CR>",
				desc = "Open parent directory",
			},
		},
	},

	------------------------------------------------
	-- Todo comments
	------------------------------------------------

	{
		"folke/todo-comments.nvim",

		dependencies = {
			"nvim-lua/plenary.nvim",
		},

		opts = {},
	},

	------------------------------------------------
	-- Better buffer removal
	------------------------------------------------

	{
		"nvim-mini/mini.bufremove",

		config = function()
			require("mini.bufremove").setup()

			vim.keymap.set("n", "<leader>bd", function()
				require("mini.bufremove").delete(0, false)
			end, {
				desc = "Close buffer",
			})
		end,
	},

	------------------------------------------------
	-- Snacks
	------------------------------------------------

	{
		"folke/snacks.nvim",

		priority = 1000,
		lazy = false,

		opts = {
			bigfile = {
				enabled = true,
			},

			notifier = {
				enabled = true,
			},

			quickfile = {
				enabled = true,
			},

			words = {
				enabled = true,
			},

			scroll = {
				enabled = true,
			},

			picker = {
				enabled = true,
				ui_select = true,
			},
		},

		keys = {
			{
				"]r",

				function()
					Snacks.words.jump(1)
				end,

				desc = "Next reference",
			},

			{
				"[r",

				function()
					Snacks.words.jump(-1)
				end,

				desc = "Previous reference",
			},

			{
				"<leader>uh",

				function()
					Snacks.notifier.show_history()
				end,

				desc = "Notification history",
			},
		},
	},

	------------------------------------------------
	-- Sessions
	------------------------------------------------

	{
		"folke/persistence.nvim",

		event = "BufReadPre",

		opts = {},

		keys = {
			{
				"<leader>qs",

				function()
					require("persistence").load()
				end,

				desc = "Restore session",
			},
		},
	},

	------------------------------------------------
	-- Lualine
	------------------------------------------------

	{
		"nvim-lualine/lualine.nvim",

		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},

		opts = {
			options = {
				theme = "auto",
				globalstatus = true,
			},
		},
	},

	------------------------------------------------
	-- LSP progress
	------------------------------------------------

	{
		"j-hui/fidget.nvim",
		opts = {},
	},

	------------------------------------------------
	-- DAP
	------------------------------------------------

	{
		"mfussenegger/nvim-dap",

		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text",
		},

		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			dapui.setup()

			require("nvim-dap-virtual-text").setup()

			dap.listeners.before.attach.dapui_config = function()
				dapui.open()
			end

			dap.listeners.before.launch.dapui_config = function()
				dapui.open()
			end

			dap.listeners.before.event_terminated.dapui_config = function()
				dapui.close()
			end

			dap.listeners.before.event_exited.dapui_config = function()
				dapui.close()
			end

			vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })

			vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Continue" })

			vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "Step into" })

			vim.keymap.set("n", "<leader>do", dap.step_over, { desc = "Step over" })

			vim.keymap.set("n", "<leader>dO", dap.step_out, { desc = "Step out" })

			vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Toggle DAP UI" })
		end,
	},
}, {
	rocks = {
		enabled = false,
	},
})

--------------------------------------------------
-- Apply highlights once at startup
--------------------------------------------------

apply_highlights()
