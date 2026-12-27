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

local options = {}
for choice in myEnv.hostChoice("keyboard"):gmatch("%S+") do
	table.insert(options, xkb_options[choice])
end

if #options > 0 then
	hl.device({
		name = "at-translated-set-2-keyboard",
		kb_options = table.concat(options, ","),
	})
end
