---@diagnostic disable: undefined-global
-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

local home = os.getenv("HOME")
local p = {}
p.mainMod = "SUPER"
p.secMod = "ALT" -- Sets "Alt" key as secondary modifier

-- hostChoice: the value of a key in requirements/hosts/<host>.conf (see
-- lib/host_config), or the default ("" if not given) when it is missing or empty
function p.hostChoice(key, default)
	default = default or ""
	local host_file = io.open("/etc/hostname", "r")
	if not host_file then
		return default
	end
	local host = (host_file:read("l") or ""):match("^%s*(.-)%s*$")
	host_file:close()

	local conf = io.open(home .. "/dotfiles/requirements/hosts/" .. host .. ".conf", "r")
	if not conf then
		return default
	end
	local value = ""
	for line in conf:lines() do
		value = line:gsub("#.*", ""):match("^%s*" .. key .. "%s*=%s*(.-)%s*$") or value
	end
	conf:close()
	return value ~= "" and value or default
end

-- session_path: our own bin directories in front of the login PATH. Keep the login
-- PATH: packages add directories to it in /etc/profile.d (rustup's rust-analyzer).
-- Duplicates are dropped because a config reload reads back the PATH set here.
local function session_path()
	local dirs, seen = {}, {}
	local function add(dir)
		if dir ~= "" and not seen[dir] then
			seen[dir] = true
			table.insert(dirs, dir)
		end
	end
	for _, dir in ipairs({
		"/.local/bin/wayland",
		"/.local/bin/common",
		"/.local/bin/hyprland",
		"/.local/bin/tools",
		"/.local/private/bin",
		"/.local/bin",
		"/.cargo/bin",
	}) do
		add(home .. dir)
	end
	for dir in (os.getenv("PATH") or "/usr/local/bin:/usr/bin"):gmatch("[^:]+") do
		add(dir)
	end
	return table.concat(dirs, ":")
end

-- builtin_panel: the name of a laptop's own screen, or nil on a desktop
local function builtin_panel()
	for card = 0, 3 do
		for _, connector in ipairs({ "eDP-1", "eDP-2", "LVDS-1", "DSI-1" }) do
			local file = io.open("/sys/class/drm/card" .. card .. "-" .. connector .. "/status", "r")
			if file then
				local status = file:read("l")
				file:close()
				if status == "connected" then
					return connector
				end
			end
		end
	end
	return nil
end

p.primaryMonitor = p.hostChoice("primary_monitor", builtin_panel() or "DP-1")
p.secondaryMonitor = p.hostChoice("secondary_monitor", "HDMI-A-1")
p.terminal = "ghostty"
p.sec_terminal = "alacritty"
p.browser = "firefox"
p.menu = "walker"
p.workMsg = "vesktop"
p.personalMsg = "signal-desktop"
p.babycam = "byte4work-babycam"
p.fileManager = "GTK_THEME=adw-gtk3-dark thunar"
p.terminalFileManager = p.terminal .. " -e yazi ~/Downloads"
-- p.music = p.terminal .. ' --title="spotify-player" -e spotify_player'
-- p.music = "spotify"
p.music = "spotify-launcher"
-- Agent 總覽(工作區 10,SUPER+0,只在左側直立螢幕)
p.herdr = p.terminal .. " -e herdr"
-- Super+A scratchpad: always attach the same tmux session (autostart and on_created_empty share it)
p.scratchpad = p.terminal .. ' -e bash -c "tmux new-session -A -s scratchpad; exec bash"'

local LauncherMenuEntry = {
	Wofi = "byte4work-wofi-entry",
	Walker = "byte4work-walker-entry",
}

local QuickMenuEntry = {
	Wofi = "byte4work-wofi-quick-menu",
	Walker = "byte4work-walker-quick-menu",
}

local PowerMenuEntry = {
	Wofi = "byte4work-wofi-power-menu",
	Walker = "byte4work-walker-power-menu",
}

local EmojiPickerEntry = {
	Wofi = "byte4work-wofi-emojipicker",
	Walker = "byte4work-walker-emojipicker",
}

local ClipboardEntry = {
	Wofi = "byte4work-wofi-clipboard",
	Walker = "byte4work-walker-clipboard",
}

local function get_menu_cmd(entryTable, menuKey, defaultCmd, featureName)
	local cmd = entryTable[menuKey]
	if not cmd then
		local err_msg = string.format(
			"Unsupported menu type '%s' for feature '%s'. Falling back to default.",
			tostring(p.menu),
			featureName
		)
		os.execute(string.format("echo '%s' | byte4work-hyprland-error-notify &", err_msg))
		return defaultCmd
	end
	return cmd
end

local menuKey = p.menu:gsub("^%l", string.upper)
p.launcherCmd = get_menu_cmd(LauncherMenuEntry, menuKey, "byte4work-walker-entry", "Launcher")
p.quickMenuCmd = get_menu_cmd(QuickMenuEntry, menuKey, "byte4work-walker-quick-menu", "Quick Menu")
p.powerMenuCmd = get_menu_cmd(PowerMenuEntry, menuKey, "byte4work-walker-power-menu", "Power Menu")
p.emojiPickerCmd = get_menu_cmd(EmojiPickerEntry, menuKey, "byte4work-walker-emojipicker", "Emoji Picker")
p.clipboardCmd = get_menu_cmd(ClipboardEntry, menuKey, "byte4work-walker-clipboard", "Clipboard")

hl.env("PRIMARY_MONITOR", p.primaryMonitor)
-- Read by Quickshell; empty shows the bar on every monitor.
hl.env("BAR_MONITOR", p.hostChoice("bar_monitor"))
hl.env("MENU", p.menu)
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("HYPRSHOT_DIR", home .. "/Pictures/Screenshots")
hl.env("SCREENSHOT_DIR", home .. "/Pictures/Screenshots")

hl.env("TERMINAL", p.terminal)
hl.env("PATH", session_path())

hl.env("GDK_BACKEND", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")

-- Do not let the compositor upscale XWayland windows on scaled monitors (blurry
-- text). XWayland apps then render at native pixels and must scale themselves,
-- e.g. the LINE Wine bottle uses LogPixels=192 (see bin/install_line_bottles).
hl.config({ xwayland = { force_zero_scaling = true } })

hl.env("mesa_glthread", "true")
-- hl.env("GSK_RENDERER", "nglyph") -- 幫助某些 GTK4 應用穩定
-- hl.env("WLR_RENDERER", "gles2")  -- 如果預設的 vulkan/gles3 噴 EGL 錯誤，可以退回 gles2 測試

return p
