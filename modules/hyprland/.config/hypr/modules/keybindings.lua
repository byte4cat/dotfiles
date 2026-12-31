---@diagnostic disable: undefined-global
---------------------
---- KEYBINDINGS ----
---------------------

local helper = require("modules.helper")

local mainMod = (myEnv and myEnv.mainMod) or "SUPER"
local secMod = (myEnv and myEnv.secMod) or "ALT"

-- ===================
-- 應用程式與視窗操作
-- ===================
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(myEnv.terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("byte4work-hyprland-toggle-monitor"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(myEnv.powerMenuCmd))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(myEnv.browser))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(myEnv.emojiPickerCmd))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(myEnv.fileManager))

-- =============
-- 視窗狀態操作
-- =============
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(myEnv.launcherCmd))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- 視窗輪替與通知控制
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("quickshell ipc --path $HOME/.config/quickshell/hyprland call notifications toggle"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.window.cycle_next({}))

-- 快捷選單與附加功能
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(myEnv.quickMenuCmd))

hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("byte4work-wallpaper menu sfw"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("byte4work-babycam"))
hl.bind(mainMod .. " + SHIFT + P", function()
	helper.scripts.toggle_pin_float()
end)

-- 剪貼簿管理
hl.bind(mainMod .. " + " .. secMod .. " + C", hl.dsp.exec_cmd(myEnv.clipboardCmd))

-- Voice dictation (voxtype): tap Right Alt to start, tap again to transcribe and type.
-- Fires on release so ALT combos held with Right Alt do not toggle it.
-- voxtype stops on its own after audio.max_duration_secs (60 s by default).
hl.bind("ALT + Alt_R", hl.dsp.exec_cmd("voxtype record toggle"), { release = true })

-- ====================
-- 視窗微調 (HJKL 移動與縮放)
-- ====================

-- Resize window
hl.bind(
	mainMod .. " + CONTROL + SHIFT + H",
	hl.dsp.window.resize({ x = -30, y = 0, relative = true }),
	{ repeating = true }
)
hl.bind(
	mainMod .. " + CONTROL + SHIFT + J",
	hl.dsp.window.resize({ x = 0, y = 30, relative = true }),
	{ repeating = true }
)
hl.bind(
	mainMod .. " + CONTROL + SHIFT + K",
	hl.dsp.window.resize({ x = 0, y = -30, relative = true }),
	{ repeating = true }
)
hl.bind(
	mainMod .. " + CONTROL + SHIFT + L",
	hl.dsp.window.resize({ x = 30, y = 0, relative = true }),
	{ repeating = true }
)

-- 移動視窗位置 (Move window)
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left", group_aware = true }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down", group_aware = true }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up", group_aware = true }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right", group_aware = true }))

-- 移動視窗焦點 (Focus) - Vim Style
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- ==========================
-- 分組管理 (Group / Tab Mode)
-- ==========================
hl.bind(mainMod .. " + G", function()
	hl.dispatch(hl.dsp.group.toggle())
end)
-- hl.bind(mainMod .. " + TAB", function()
-- 	hl.dispatch(hl.dsp.group.next())
-- end)
-- hl.bind(mainMod .. " + SHIFT + TAB", function()
-- 	hl.dispatch(hl.dsp.group.prev())
-- end)
hl.bind(mainMod .. " + GRAVE", function()
	hl.dispatch(hl.dsp.group.next())
end)
hl.bind(mainMod .. " + SHIFT + GRAVE", function()
	hl.dispatch(hl.dsp.group.prev())
end)
hl.bind(mainMod .. " + SHIFT + G", function()
	hl.dispatch(hl.dsp.window.move({ out_of_group = true }))
end)

-- ====================
-- 工作區管理 (Workspaces)
-- ====================

-- 常規工作區螢幕分配
for i = 1, 9 do
	hl.workspace_rule({ workspace = tostring(i), monitor = myEnv.primaryMonitor })
end
-- SUPER+0 的 Agent 總覽(Herdr):左側直立螢幕,關掉後再切回來會自動重開
hl.workspace_rule({ workspace = "10", monitor = myEnv.secondaryMonitor })

-- 動態創建 Special Workspaces 的空白預設
-- Programs opened when their workspace is created without a window, keyed by workspace name.
local open_when_empty = {
	["10"] = { cmd = myEnv.herdr },
	["special:scratchpad-term"] = { cmd = myEnv.scratchpad },
	["special:music"] = { cmd = myEnv.music, float = true },
}
-- Not workspace.created_early: it fires before a window that is opened on or moved to
-- the new workspace arrives, so is_empty is always true there (0.57.2).
hl.on("workspace.created", function(workspace)
	local program = open_when_empty[workspace.name]
	if program == nil or not workspace.is_empty then
		return
	end
	hl.exec_cmd(program.cmd, { workspace = workspace.name, float = program.float })
end)
hl.workspace_rule({ workspace = "special:temp-s" })
-- SUPER+X 的聊天視窗（Signal / LINE / WeChat…）：像 i3 一樣橫向排排站
-- (stacked top to bottom on the portrait monitor; see the SUPER+X binding)
hl.workspace_rule({ workspace = "special:msg", layout = "scrolling" })

-- 不自動平分欄寬：聊天 App 太窄會沒辦法開對話框，所以每欄維持固定寬度
-- （looknfeel.lua 的 scrolling.column_width），視窗多時用 SUPER+滾輪 或 SUPER+H/L 捲動。

hl.workspace_rule({ workspace = "special:temp-i" })
hl.workspace_rule({ workspace = "special:temp-o", monitor = myEnv.secondaryMonitor })

-- 常規 1-10 快捷鍵綁定
for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- 啟用工作區循環相容
hl.config({ binds = { allow_workspace_cycles = true } })
-- hl.bind(mainMod .. " + GRAVE", function()
-- 	hl.dispatch(hl.dsp.workspace.focus("previous"))
-- end)

-- =====================
-- 特殊工作區 (Special)
-- =====================

hl.bind(myEnv.mainMod .. " + S", hl.dsp.workspace.toggle_special("temp-s"))
hl.bind(myEnv.mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:temp-s" }))

hl.bind(myEnv.mainMod .. " + V", function()
	hl.dispatch(hl.dsp.focus({ monitor = myEnv.primaryMonitor }))
	hl.dispatch(hl.dsp.workspace.toggle_special("music"))
end)

-- On a rotated (portrait) monitor side-by-side columns get too narrow, so stack
-- the msg windows top to bottom there. Transforms 1/3/5/7 turn the monitor by
-- 90 or 270 degrees. Re-adding the rule only changes its layout options; the
-- scrolling layout reads them when it next lays the workspace out.
hl.bind(myEnv.mainMod .. " + X", function()
	local monitor = hl.get_active_monitor()
	local portrait = monitor ~= nil and monitor.transform % 2 == 1
	hl.workspace_rule({
		workspace = "special:msg",
		layout = "scrolling",
		layout_opts = { direction = portrait and "down" or "right" },
	})
	hl.dispatch(hl.dsp.workspace.toggle_special("msg"))
end)
hl.bind(myEnv.mainMod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "special:msg" }))

hl.bind(myEnv.mainMod .. " + A", function()
	hl.dispatch(hl.dsp.focus({ monitor = myEnv.primaryMonitor }))
	hl.dispatch(hl.dsp.workspace.toggle_special("scratchpad-term"))
end)

hl.bind(myEnv.mainMod .. " + I", hl.dsp.workspace.toggle_special("temp-i"))
hl.bind(myEnv.mainMod .. " + O", function()
	hl.dispatch(hl.dsp.focus({ monitor = myEnv.secondaryMonitor }))
	hl.dispatch(hl.dsp.workspace.toggle_special("temp-o"))
end)
hl.bind(myEnv.mainMod .. " + SHIFT + I", hl.dsp.window.move({ workspace = "special:temp-i" }))
hl.bind(myEnv.mainMod .. " + SHIFT + O", hl.dsp.window.move({ workspace = "special:temp-o" }))

-- =========
-- 滑鼠綁定
-- =========
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ===========
-- SCREENSHOT
-- ===========
-- 1 = 全螢幕, 2 = 視窗, 3 = 選區域 (加 SHIFT 則進 satty 標註)
-- 1 和 2 不會抓取輸入焦點,可用來截下拉選單
local shot = "byte4work-wl-screenshot"

hl.bind(mainMod .. " + CONTROL + 1", hl.dsp.exec_cmd(shot .. " full"))
hl.bind(mainMod .. " + CONTROL + 2", hl.dsp.exec_cmd(shot .. " window"))
hl.bind(mainMod .. " + CONTROL + 3", hl.dsp.exec_cmd(shot .. " region"))

hl.bind(mainMod .. " + CONTROL + SHIFT + 1", hl.dsp.exec_cmd(shot .. " full edit"))
hl.bind(mainMod .. " + CONTROL + SHIFT + 2", hl.dsp.exec_cmd(shot .. " window edit"))
hl.bind(mainMod .. " + CONTROL + SHIFT + 3", hl.dsp.exec_cmd(shot .. " region edit"))

-- =====
-- ZOOM
-- =====

local function adjust_zoom(factor)
	hl.config({ cursor = { zoom_factor = factor } })
end

local current_zoom = 1.0
local function apply_zoom(multiplier)
	current_zoom = math.max(1.0, math.min(5.0, current_zoom * multiplier))
	adjust_zoom(current_zoom)
end

hl.bind(mainMod .. " + equal", function()
	apply_zoom(1.1)
end, { repeating = true })

hl.bind(mainMod .. " + minus", function()
	apply_zoom(0.9)
end, { repeating = true })

-- Reset (SUPER+SHIFT+0 is "move window to workspace 10")
hl.bind(mainMod .. " + CONTROL + 0", function()
	current_zoom = 1.0
	adjust_zoom(1.0)
end)

-- 滑鼠滾輪綁定
hl.bind(mainMod .. " + SHIFT + mouse_up", function()
	apply_zoom(0.9)
end)
hl.bind(mainMod .. " + SHIFT + mouse_down", function()
	apply_zoom(1.1)
end)

-- SUPER+滾輪:在 msg(scrolling layout)左右捲動欄位。
-- 其他 workspace 不是 scrolling layout,所以只在該 special workspace 啟用。
local function scroll_msg(step)
	local sp = hl.get_active_special_workspace()
	if sp and sp.name == "special:msg" then
		hl.dispatch(hl.dsp.layout("move " .. step))
	end
end
hl.bind(mainMod .. " + mouse_up", function()
	scroll_msg("-col")
end)
hl.bind(mainMod .. " + mouse_down", function()
	scroll_msg("+col")
end)

-- =====================
-- MULTIMEDIA & SWAYOSD
-- =====================

local function swayosd_exec(action_arg)
	local target_cmd = string.format(
		"swayosd-client --monitor \"$(hyprctl monitors -j | jq -r '.[] | select(.focused == true).name')\" %s",
		action_arg
	)
	return target_cmd
end

-- swayosd both changes the value and shows the OSD; running wpctl or
-- brightnessctl as well would apply every step twice.
local vol_up_cmd = swayosd_exec("--output-volume +5")
local vol_down_cmd = swayosd_exec("--output-volume -5")
local vol_mute_cmd = swayosd_exec("--output-volume mute-toggle")
local mic_mute_cmd = swayosd_exec("--input-volume mute-toggle")

-- 筆電/標準多媒體鍵
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(vol_up_cmd), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(vol_down_cmd), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(vol_mute_cmd), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(mic_mute_cmd), { locked = true })

-- Volum control
hl.bind(mainMod .. " + bracketright", hl.dsp.exec_cmd(vol_up_cmd), { locked = true, repeating = true })
hl.bind(mainMod .. " + bracketleft", hl.dsp.exec_cmd(vol_down_cmd), { locked = true, repeating = true })
hl.bind(mainMod .. " + backslash", hl.dsp.exec_cmd(vol_mute_cmd), { locked = true, repeating = true })

-- 亮度控制
local br_up_cmd = swayosd_exec("--brightness +5")
local br_down_cmd = swayosd_exec("--brightness -5")

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(br_up_cmd), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(br_down_cmd), { locked = true, repeating = true })

-- Laptop lid. logind suspends when no external monitor is connected and ignores
-- the lid when one is; then only the built-in panel is turned off.
local displays_cmd = os.getenv("HOME") .. "/.local/bin/hyprland/byte4work-displays "
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd(displays_cmd .. "lid-close"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd(displays_cmd .. "lid-open"), { locked = true })

-- Playerctl 串流控制
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
