-- Cut a suggestion after the last line where every bracket it opened is closed,
-- so it never ends in the middle of a loop or function. Returns "" when no line
-- qualifies. Brackets inside strings and comments are counted too.
local function keep_complete_blocks(text, is_cut_off)
	local lines = vim.split(text, "\n", { plain = true })
	if is_cut_off then
		table.remove(lines) -- the last line may stop mid-expression
	end

	local depth, complete_count = 0, 0
	for index, line in ipairs(lines) do
		local _, opened = line:gsub("[%(%[{]", "")
		local _, closed = line:gsub("[%)%]}]", "")
		depth = depth + opened - closed
		if depth <= 0 then
			complete_count = index
		end
	end
	return table.concat(lines, "\n", 1, complete_count)
end

return {
	"milanglacier/minuet-ai.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	config = function()
		require("minuet").setup({
			debounce = 600,
			-- Minuet drops cursor moves made during the throttle window and never retries them,
			-- so typing right after a request gets no suggestion. Local requests cost nothing.
			throttle = 0,
			-- Seconds. The 3b model runs at about 24 tokens/s on this CPU, so 96 tokens need about 4s.
			request_timeout = 5,
			provider = "openai_fim_compatible",
			n_completions = 1,
			context_window = 512,
			provider_options = {
				openai_fim_compatible = {
					api_key = "TERM",
					name = "Ollama",
					end_point = "http://localhost:11434/v1/completions",
					model = "qwen2.5-coder:3b", -- 預設啟動的模型
					-- With streaming, a timeout would show the half-written text received so far.
					stream = false,
					get_text_fn = {
						no_stream = function(json)
							local choice = json.choices[1]
							return keep_complete_blocks(choice.text, choice.finish_reason == "length")
						end,
					},
					optional = {
						max_tokens = 96,
						top_p = 0.9,
						-- Stop at the first blank line to keep suggestions short and fast.
						stop = { "\n\n" },
					},
				},
			},
			virtualtext = {
				auto_trigger_ft = { "*" },
				keymap = {
					accept = "<A-a>",
					dismiss = "<A-d>",
					next = "<A-n>", -- also requests a suggestion when none is shown
				},
			},
			presets = {
				normal = {
					provider = "openai_fim_compatible",
					context_window = 512,
					provider_options = {
						openai_fim_compatible = {
							model = "qwen2.5-coder:7b",
							api_key = "TERM",
							name = "Ollama",
							end_point = "http://localhost:11434/v1/completions",
						},
					},
				},

				fast = {
					provider = "openai_fim_compatible",
					context_window = 512,
					provider_options = {
						openai_fim_compatible = {
							model = "qwen2.5-coder:3b",
							api_key = "TERM",
							name = "Ollama",
							end_point = "http://localhost:11434/v1/completions",
						},
					},
				},

				heavy = {
					provider = "openai_fim_compatible",
					context_window = 2048,
					provider_options = {
						openai_fim_compatible = {
							model = "qwen2.5-coder:14b",
							api_key = "TERM",
							name = "Ollama",
							end_point = "http://localhost:11434/v1/completions",
						},
					},
				},
			},
		})
	end,
}
