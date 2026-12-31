---@diagnostic disable: undefined-global
-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

local function exec(cmd)
	hl.exec_cmd(cmd)
end

-- Electron apps read light/dark from the settings portal once at startup and stay light without it.
-- The GTK portal can be requested before WAYLAND_DISPLAY is imported; it then fails until systemd's
-- start limit blocks it, so clear that state and start it before the app.
-- The app still starts if the portal does not.
local function after_portal(cmd)
	return "systemctl --user import-environment WAYLAND_DISPLAY; "
		.. "systemctl --user reset-failed xdg-desktop-portal-gtk.service; "
		.. "timeout 10 systemctl --user start xdg-desktop-portal-gtk.service; "
		.. "exec "
		.. cmd
end

hl.on("hyprland.start", function()
	-- DBus/Systemd
	exec(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE GPG_TTY"
	)
	exec("gpg-connect-agent updatestartuptty /bye")
	exec("systemctl --user import-environment WAYLAND_DISPLAY XDG_RUNTIME_DIR HYPRLAND_INSTANCE_SIGNATURE")

	-- Daemons
	exec("sleep 1 && hypridle")
	exec("awww-daemon")
	exec("/usr/lib/polkit-kde-authentication-agent-1")
	exec("kwalletd6")
	exec("tomat daemon start")

	-- UI 相關應用
	-- Through its unit: an early notification makes D-Bus start swaync.service too,
	-- and next to a swaync started directly that second copy fails.
	-- Import first: the unit needs WAYLAND_DISPLAY, and exec calls do not wait for each other.
	exec("systemctl --user import-environment WAYLAND_DISPLAY && systemctl --user start swaync.service")
	exec("elephant")
	exec("swayosd-server")

	-- Laptop battery warnings and power profile; exits on machines without a battery.
	exec(os.getenv("HOME") .. "/.local/bin/common/byte4work-battery-watch")

	-- Fingerprint animation of hyprlock; exits on machines without fprintd.
	exec("byte4work-lock-fingerprint")

	-- 剪貼簿管理
	exec("wl-paste --type text --watch cliphist store")

	-- 系統主題與外觀設定
	exec("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
	exec("gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'")
	exec("gsettings set org.gnome.desktop.interface font-name 'sans-serif 11'")

	-- 外掛與自動化腳本
	-- Evening colour temperature, from ../hyprsunset.conf.
	-- Import first: the service needs WAYLAND_DISPLAY, and exec calls do not wait for each other.
	-- hyprshade (../hyprshade.toml, ../shaders) is kept as an alternative but not started.
	exec("systemctl --user import-environment WAYLAND_DISPLAY && systemctl --user start hyprsunset.service")
	-- exec("hyprpm reload")
	-- Full path: ~/.local/bin/common is not on the session PATH.
	exec(os.getenv("HOME") .. "/.local/bin/common/byte4work-watch-dots")

	-- 特定 Workspace 預載應用
	exec("quickshell --config $HOME/.config/quickshell/hyprland/")
	-- 終端機與 tmux
	exec("[workspace special:scratchpad-term] " .. myEnv.scratchpad)

	-- Agent 總覽(Herdr)與右側 tmux 同步
	-- "autostart_herdr=no" in requirements/hosts/<host>.conf skips it; SUPER+0 still opens Herdr.
	if myEnv.hostChoice("autostart_herdr") ~= "no" then
		exec("[workspace 10 silent] " .. myEnv.herdr)
		exec("byte4work-herdr-tmux-sync")
	end

	-- 通訊與多媒體 (silent 啟動)
	exec("[workspace special:msg silent] " .. after_portal(myEnv.workMsg))
	exec("[workspace special:msg silent] " .. after_portal(myEnv.personalMsg))
	exec("[workspace special:music silent] " .. myEnv.music)

	-- 預設開啟的主工作區
	exec("[workspace 1 silent] " .. myEnv.terminal)
	exec("[workspace 2 silent] " .. myEnv.browser)
end)
