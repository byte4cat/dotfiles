---@diagnostic disable: undefined-global
--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- 基礎視窗規則
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

-- 設定當工作區只有一個可見視窗或全螢幕時，gaps 歸零
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
-- 如果連單視窗時的邊框與圓角也想一併清除
-- hl.window_rule({ match = { float = false, workspace = "w[tv1]" }, border_size = 0 })
-- hl.window_rule({ match = { float = false, workspace = "w[tv1]" }, rounding = 0 })

-- Windows on a special workspace get their own border color, on top of
-- dim_special, so a special workspace is easy to tell apart
hl.window_rule({
	name = "special-workspace-border",
	match = { workspace = "s[true]" },
	border_color = _G.colors.tertiary,
})

-- 當視窗是show me the key 時, disable border
hl.window_rule({
	match = { class = "^(one.alynx.showmethekey)$" },
	border_size = 0,
})

-- 常用工具規則
hl.window_rule({
	name = "pavucontrol-window",
	match = { class = "^(org.pulseaudio.pavucontrol)$" },
	float = true,
	center = true,
	size = { "(monitor_w * 0.8)", "(monitor_h * 0.5)" },
})

hl.window_rule({
	name = "waypaper-window",
	match = { class = "^(waypaper)$" },
	float = true,
	center = true,
	size = { "(monitor_w * 0.6)", "(monitor_h * 0.8)" },
})

-- Password prompt opened by byte4work-new-wifi-selector
hl.window_rule({
	name = "wifi-password-window",
	match = { class = "^(byte4work-wifi)$" },
	float = true,
	center = true,
})

-- Show Me The Key (展示工具)
hl.window_rule({
	name = "key-display-overlay",
	match = { class = "^(showmethekey-gtk)$" },
	float = true,
	pin = true,
	no_initial_focus = true,
	no_focus = true,
	no_shadow = true,
	move = { "(monitor_w * 0.8)", "(monitor_h * 0.8)" },
	size = { 600, 150 },
})

-- 媒體與攝像頭規則
hl.window_rule({
	name = "media-players-window",
	match = { class = "^(mpv|ffplay)$" },
	float = true,
	center = true,
	size = { 800, 450 },
})

hl.window_rule({
	name = "satty-screenshot",
	match = { class = "^(com\\.gabm\\.satty)$" },
	float = true,
	center = true,
	pin = true,
	size = { "(monitor_w * 0.5)", "(monitor_h * 0.5)" },
})

-- 2k resolution
-- hl.window_rule({
-- 	name = "babycam-window",
-- 	match = { initial_title = "BabyCam" },
-- 	monitor = myEnv.primaryMonitor,
-- 	size = { 320, 180 },
-- 	move = { "(monitor_w * 0.87)", "(monitor_h * 0.865)" },
-- 	float = true,
-- 	pin = true,
-- })

-- FHD resolution
hl.window_rule({
	name = "babycam-window",
	match = { initial_title = "BabyCam" },
	monitor = myEnv.primaryMonitor,
	size = { 320, 180 },
	move = { "(monitor_w * 0.83)", "(monitor_h * 0.83)" },
	float = true,
	pin = true,
})

-- Desktop companion (~/Development/personal/vtuber/companion): sits in the
-- bottom-right corner of the primary monitor and never takes focus. Its picker has the
-- same class but another title, and is a normal window that floats.
local companion_class = "companion"
local companion_title = "companion"
local companion_size = { width = 320, height = 420 }
hl.window_rule({
	name = "companion-window",
	match = { class = "^(" .. companion_class .. ")$", title = "^(" .. companion_title .. ")$" },
	monitor = myEnv.primaryMonitor,
	float = true,
	pin = true,
	no_initial_focus = true,
	no_focus = true,
	no_shadow = true,
	no_blur = true,
	border_size = 0,
	size = { companion_size.width, companion_size.height },
	move = {
		"(monitor_w - " .. companion_size.width .. ")",
		"(monitor_h - " .. companion_size.height .. ")",
	},
})

hl.window_rule({
	name = "companion-picker",
	match = { class = "^(" .. companion_class .. ")$", title = "^(選擇角色)$" },
	float = true,
	center = true,
})

-- The rule for the companion only applies when the window opens. Hyprland moves the window to
-- the other monitor when the primary one disconnects, so bring it back afterwards.
local companion_check_pending = false
local function return_companion_to_primary()
	companion_check_pending = false
	local primary = hl.get_monitor(myEnv.primaryMonitor)
	if primary == nil then
		return
	end
	for _, win in ipairs(hl.get_windows({ class = companion_class })) do
		if win.title == companion_title and win.monitor ~= nil and win.monitor.name ~= primary.name then
			local selector = "address:" .. win.address
			hl.dispatch(hl.dsp.window.move({ monitor = primary.name, follow = false, window = selector }))
			hl.dispatch(hl.dsp.window.move({
				x = primary.x + primary.width / primary.scale - companion_size.width,
				y = primary.y + primary.height / primary.scale - companion_size.height,
				window = selector,
			}))
		end
	end
end

-- window.move_to_workspace fires before the window's monitor changes (0.57.2),
-- window.update_rules fires after it
hl.on("window.update_rules", function(win)
	if companion_check_pending or win == nil or win.class ~= companion_class or win.title ~= companion_title then
		return
	end
	if win.monitor == nil or win.monitor.name == myEnv.primaryMonitor then
		return
	end
	companion_check_pending = true
	-- wait for a hotplug to settle: do not move windows while a monitor is going away
	hl.timer(return_companion_to_primary, { timeout = 500, type = "oneshot" })
end)

-- Special Workspaces 樣式與自動分配
-- Scratchpad (Ghostty/Tmux)
hl.window_rule({
	name = "scratchpadterm-auto-style",
	match = { workspace = "special:scratchpad-term", class = "^(com.mitchellh.ghostty|Alacritty|kitty|foot)$" },
	size = { "(monitor_w * 0.7)", "(monitor_h * 0.7)" },
	float = true,
	center = true,
	opacity = "0.9 override 0.1 override 1.0 override", -- active/inactive/fullscreen 三段
})

-- Music (Spotify)
hl.window_rule({
	name = "init-music",
	match = { class = "^(Spotify)$" },
	workspace = "special:music silent",
})

-- 通訊軟體分配
hl.window_rule({
	name = "place-msg",
	match = { initial_class = "^(signal|vesktop)$" },
	workspace = "special:msg silent",
})

hl.window_rule({
	name = "music-auto-style",
	match = { workspace = "special:music" },
	float = true,
	center = true,
	size = { "(monitor_w * 0.7)", "(monitor_h * 0.7)" },
	opacity = "0.9 override 0.1 override 1.0 override", -- active/inactive/fullscreen 三段
})

-- virt-manager:不讓 VM 檢視器接管快捷鍵,保留 Super+數字 切換工作區
hl.window_rule({
	name = "virt-manager-no-shortcuts-inhibit",
	match = { class = "^(virt-manager)$" },
	no_shortcuts_inhibit = true,
})
