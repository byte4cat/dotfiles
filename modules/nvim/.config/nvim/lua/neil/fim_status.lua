-- Lualine component for local completion (minuet): a spinner while a request
-- runs, then a short note when it ends without a suggestion.
-- Replaces minuet.lualine, whose spinner stops early when a new request cancels
-- an older one, because the older one reports its end after the new one starts.
local M = {}

local SPINNER_FRAMES = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
local SPINNER_FRAME_MS = 100
local NO_SUGGESTION_MS = 2000

local pending_requests = 0
local model = ""
local no_suggestion_until = 0

local function note_missing_suggestion()
	if pending_requests > 0 or vim.fn.mode() ~= "i" then
		return
	end
	-- Suggestions stay hidden while the completion menu is open
	if require("minuet.utils").completion_menu_visible() then
		return
	end
	if not require("minuet.virtualtext").action.is_visible() then
		no_suggestion_until = vim.uv.now() + NO_SUGGESTION_MS
	end
end

function M.setup()
	local group = vim.api.nvim_create_augroup("NeilFimStatus", { clear = true })

	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "MinuetRequestStartedPre",
		callback = function(event)
			pending_requests = pending_requests + event.data.n_requests
			model = event.data.model
			no_suggestion_until = 0
		end,
	})

	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "MinuetRequestFinished",
		callback = function()
			pending_requests = math.max(pending_requests - 1, 0)
			-- Minuet draws the suggestion right after this event
			vim.schedule(note_missing_suggestion)
		end,
	})
end

function M.status()
	local now = vim.uv.now()
	if pending_requests > 0 then
		local frame = math.floor(now / SPINNER_FRAME_MS) % #SPINNER_FRAMES + 1
		return model .. " " .. SPINNER_FRAMES[frame]
	end
	return now < no_suggestion_until and "fim no suggestion" or ""
end

return M
