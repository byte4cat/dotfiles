-- filters.custom takes vim regexes, matched against both the basename and the
-- path relative to cwd. A bare ".git" therefore hid anything with a character
-- before "git", e.g. ".gitlab-ci.yml" or "foo/gitstaff". Match whole names.
local function name_regex(name)
	return "^" .. vim.fn.escape(name, "\\.^$~[]*") .. "$"
end

-- filters.exclude takes Lua patterns, matched against the absolute path, so
-- "-" and "." in a plain name act as pattern items. Match the last component.
local function name_pattern(name)
	return "/" .. vim.pesc(name) .. "$"
end

return {
	"nvim-tree/nvim-tree.lua",
	cmd = { "NvimTreeToggle", "NvimTreeFocus" },
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	config = function()
		require("nvim-tree").setup({
			hijack_cursor = false,
			sync_root_with_cwd = true,
			view = {
				adaptive_size = true,
				side = "right",
			},
			renderer = {
				full_name = true,
				group_empty = true,
				special_files = {},
				symlink_destination = false,
				indent_markers = {
					enable = true,
				},
				icons = {
					git_placement = "signcolumn",
					show = {
						file = true,
						folder = true,
						folder_arrow = true,
						git = true,
					},
				},
			},
			update_focused_file = {
				enable = true,
				update_root = true,
				ignore_list = { "help" },
			},
			diagnostics = {
				enable = true,
				show_on_dirs = true,
			},
			filters = {
				enable = true,
				git_ignored = false,
				dotfiles = false,
				git_clean = false,
				no_buffer = false,
				no_bookmark = false,
				custom = vim.tbl_map(name_regex, {
					"node_modules",
					".vscode",
					".idea",
					".DS_Store",
					"__pycache__",
					".pytest_cache",
					".mypy_cache",
					".venv",
					".tox",
					"package-lock.json",
					".DS_Store",
					".git",
				}),
				exclude = vim.tbl_map(name_pattern, {
					".gitlab-ci",
					".env",
					".gitignore",
					".github",
					".gitmodules",
					".gitkeep",
					".gitconfig",
					".gitlab-ci.yml",
					"git-staff.lua",
				}),
			},
			actions = {
				change_dir = {
					enable = false,
					restrict_above_cwd = true,
				},
				open_file = {
					resize_window = true,
					window_picker = {
						chars = "aoeui",
					},
				},
				remove_file = {
					close_window = false,
				},
			},
			log = {
				enable = false,
				truncate = true,
				types = {
					all = false,
					config = false,
					copy_paste = false,
					diagnostics = false,
					git = false,
					profile = false,
					watcher = false,
				},
			},
		})
	end,
}
