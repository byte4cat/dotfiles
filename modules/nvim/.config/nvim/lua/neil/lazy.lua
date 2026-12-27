--[[
-- Setup initial configuration,
-- 
-- Primarily just download and execute lazy.nvim
--]]

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
	-- Move to the commit in lazy-lock.json. Otherwise lazy records the newer
	-- commit there on the first start, which leaves the dotfiles repo dirty.
	local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
	if vim.uv.fs_stat(lockfile) then
		local lock = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
		local pinned = lock["lazy.nvim"]
		if pinned then
			vim.fn.system({ "git", "-C", lazypath, "checkout", "--quiet", pinned.commit })
		end
	end
end

-- Add lazy to the `runtimepath`, this allows us to `require` it.
---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- Set up lazy, and load my `lua/neil/plugins/` folder
require("lazy").setup({ import = "neil.plugins" }, {
	change_detection = {
		notify = false,
	},
})
