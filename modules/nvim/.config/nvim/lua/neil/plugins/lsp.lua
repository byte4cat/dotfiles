return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		{ "saghen/blink.cmp", version = "1.*" },
	},
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		-- 在 PATH 中找執行檔,但略過 mason/bin(用系統 / rustup 提供的版本)
		local function find_system_exe(name)
			for dir in vim.gsplit(vim.env.PATH or "", ":", { plain = true }) do
				if dir ~= "" and not dir:find("/mason/bin", 1, true) then
					local path = dir .. "/" .. name
					if vim.fn.executable(path) == 1 then
						return path
					end
				end
			end
			return name
		end

		local system_rust_analyzer = find_system_exe("rust-analyzer")
		local system_clangd = find_system_exe("clangd") -- pacman: clang
		local system_qmlls = find_system_exe("qmlls6") -- pacman: qt6-declarative

		local mason = require("mason")
		mason.setup()

		vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH

		-- Go tools come from `go install`; zsh adds GOPATH/bin to PATH, but nvim
		-- started from a desktop launcher does not inherit it.
		local go_bin = vim.env.HOME .. "/go/bin"
		if not vim.env.PATH:find(go_bin, 1, true) then
			vim.env.PATH = vim.env.PATH .. ":" .. go_bin
		end

		local mason_lspconfig = require("mason-lspconfig")
		local mason_tool_installer = require("mason-tool-installer")
		local keymap = require("neil.lsp-keybindings")

		local capabilities = require("blink.cmp").get_lsp_capabilities()
		capabilities.general = capabilities.general or {}
		capabilities.general.positionEncodings = { "utf-8", "utf-16" }

		vim.treesitter.language.register("html", "handlebars")

		-- LSP Servers 列表
		local servers = {
			"lua_ls",
			"gopls",
			"rust_analyzer",
			"templ",
			"clangd",
			"cmake",
			"ts_ls",
			"eslint",
			"emmet_language_server",
			"html",
			"ember",
			"cssls",
			"tailwindcss",
			"pyright",
			"jsonls",
			"dockerls",
			"docker_compose_language_service",
			"sqls",
			"taplo",
			-- "typos_lsp",
			"yamlls",
			"zls",
			"qmlls",
			"bashls",
			"tinymist",
		}

		-- 由系統提供、不透過 Mason 安裝的 servers
		local system_servers = {
			rust_analyzer = true, -- rustup component add rust-analyzer
			clangd = true, -- 與系統 clang 版本一致
			qmlls = true, -- 與系統 Qt 版本一致
			gopls = true, -- go install golang.org/x/tools/gopls@latest
		}

		local mason_servers = vim.tbl_filter(function(server)
			return not system_servers[server]
		end, servers)

		-- Formatters & Linters
		-- CLI tools also used outside nvim come from the system instead:
		--   pacman: stylua, shfmt, shellcheck (bashls diagnostics), ruff, clang-format (clang)
		--   go install: goimports, gofumpt, golines, golangci-lint
		local formatters_and_linters = {
			"prettierd",
			"sql-formatter",
		}

		local on_attach = function(client, bufnr)
			keymap.setup(bufnr)
		end

		local function apply_lsp_config(name, user_config)
			local final_config = vim.tbl_deep_extend("force", {
				capabilities = capabilities,
				on_attach = on_attach,
			}, user_config or {})

			vim.lsp.config(name, final_config)
			if not vim.lsp.is_enabled({ name = name }) then
				vim.lsp.enable(name)
			end
		end

		local skip_servers = {
			"rust_analyzer",
			"qmlls",
			"emmet_language_server",
			"tailwindcss",
			"vue_ls",
			"ts_ls",
			"clangd",
			-- "typos_lsp",
			"html",
			"ember",
		}

		for _, server in ipairs(servers) do
			local skip = false
			for _, s in ipairs(skip_servers) do
				if s == server then
					skip = true
					break
				end
			end
			if not skip then
				apply_lsp_config(server, {})
			end
		end

		-- =======================
		-- Custom Configurations
		-- =======================

		apply_lsp_config("html", {
			capabilities = capabilities,
			on_attach = on_attach,
			filetypes = { "html", "handlebars" },
			init_options = {
				configurationSection = { "html", "css", "javascript" },
				embeddedLanguages = { css = true, javascript = true },
				autoClosingTags = false,
			},
		})

		apply_lsp_config("ember", {
			capabilities = capabilities,
			on_attach = on_attach,
			filetypes = { "handlebars" },
		})

		-- Tailwind CSS
		apply_lsp_config("tailwindcss", {
			capabilities = capabilities,
			on_attach = on_attach,
			filetypes = { "html", "css", "javascriptreact", "typescriptreact", "vue", "svelte", "handlebars" },
		})

		-- Emmet
		apply_lsp_config("emmet_language_server", {
			capabilities = capabilities,
			on_attach = on_attach,
			filetypes = {
				"css",
				"sass",
				"scss",
				"less",
				"templ",
				"astro",
				"svelte",
				"eruby",
				"html",
				"javascriptreact",
				"typescriptreact",
				"handlebars",
			},
		})

		-- TypeScript
		apply_lsp_config("ts_ls", {
			capabilities = capabilities,
			on_attach = on_attach,
			filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
		})

		-- Rust Analyzer(使用 rustup 的版本,而非 Mason)
		apply_lsp_config("rust_analyzer", {
			cmd = { system_rust_analyzer },
		})
		-- apply_lsp_config("rust_analyzer", {
		-- 	capabilities = capabilities,
		-- 	on_attach = on_attach,
		-- 	settings = {
		-- 		["rust-analyzer"] = {
		-- 			pocMacro = { enable = true },
		-- 			cargo = {
		-- 				allFeatures = true,
		-- 				loadOutDirsFromCheck = true,
		-- 				autoreload = true,
		-- 			},
		-- 			checkOnSave = {
		-- 				enable = true,
		-- 				command = "check",
		-- 			},
		-- 		},
		-- 	},
		-- })

		-- ESLint
		apply_lsp_config("eslint", {
			capabilities = capabilities,
			settings = {
				workingDirectory = { mode = "auto" },
				nodePath = vim.fn.getcwd() .. "/node_modules",
			},
			on_attach = function(client, bufnr)
				on_attach(client, bufnr)
				vim.api.nvim_create_autocmd("BufWritePre", {
					buffer = bufnr,
					callback = function()
						pcall(function()
							vim.cmd("EslintFixAll")
						end)
					end,
				})
			end,
		})

		-- Clangd
		apply_lsp_config("clangd", {
			capabilities = capabilities,
			on_attach = on_attach,
			cmd = { system_clangd },
		})

		-- QML(使用系統 Qt 的 qmlls,而非 Mason)
		apply_lsp_config("qmlls", {
			cmd = { system_qmlls },
		})

		-- Typos
		-- apply_lsp_config("typos_lsp", {
		-- 	capabilities = capabilities,
		-- 	on_attach = on_attach,
		-- })

		-- Mason
		mason_lspconfig.setup({
			ensure_installed = mason_servers,
			automatic_installation = true,
		})

		mason_tool_installer.setup({
			ensure_installed = formatters_and_linters,
			run_on_start = true,
		})
	end,
}
