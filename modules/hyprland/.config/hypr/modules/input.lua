---@diagnostic disable: undefined-global
---------------
---- INPUT ----
---------------

-- Per-host choices from requirements/hosts/<host>.conf; the keys are described in lib/host_config.
local natural_scroll = myEnv.hostChoice("natural_scroll", "yes") == "yes"
local three_finger_drag = myEnv.hostChoice("three_finger_drag", "yes") == "yes"

hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = myEnv.hostChoice("kb_options"),
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = natural_scroll,
			tap_to_click = true,
			disable_while_typing = true,
			drag_3fg = three_finger_drag and 1 or 0, -- 0 = off, 1 = three fingers, 2 = four
		},
	},
})

-- Four fingers when three are taken by drag_3fg.
hl.gesture({
	fingers = three_finger_drag and 4 or 3,
	direction = "horizontal",
	action = "workspace",
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
-- hl.device({
-- 	name = "epic-mouse-v1",
-- 	sensitivity = -0.5,
-- })
