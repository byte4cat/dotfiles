---@diagnostic disable: undefined-global
---------------------------
---- BUILT-IN KEYBOARD ----
---------------------------

-- Applies the "keyboard" choices of requirements/hosts/<host>.conf (menu:
-- ./install --reconfigure) to a laptop's own keyboard. External keyboards keep
-- their layout. The names must match KEYBOARD_OPTIONS in lib/host_config.
local xkb_options = {
	["caps-to-ctrl"] = "ctrl:nocaps",
	-- Only the left pair: laptops have no right Win key.
	["swap-win-alt"] = "altwin:swap_lalt_lwin",
}

-- saved_choices: the value of the "keyboard" line, or "" without one
local function saved_choices()
	local host_file = io.open("/etc/hostname", "r")
	if not host_file then
		return ""
	end
	local host = (host_file:read("l") or ""):match("^%s*(.-)%s*$")
	host_file:close()

	local path = os.getenv("HOME") .. "/dotfiles/requirements/hosts/" .. host .. ".conf"
	local conf = io.open(path, "r")
	if not conf then
		return ""
	end
	local choices = ""
	for line in conf:lines() do
		choices = line:gsub("#.*", ""):match("^%s*keyboard%s*=%s*(.*)$") or choices
	end
	conf:close()
	return choices
end

local options = {}
for choice in saved_choices():gmatch("%S+") do
	table.insert(options, xkb_options[choice])
end

if #options > 0 then
	hl.device({
		name = "at-translated-set-2-keyboard",
		kb_options = table.concat(options, ","),
	})
end
