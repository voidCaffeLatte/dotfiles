local wezterm = require("wezterm")
local config = wezterm.config_builder()

config:set_strict_mode(true)

local function is_windows()
	return wezterm.target_triple:find("windows") ~= nil
end

local function pick_wsl_default_domain()
	local domains = wezterm.default_wsl_domains()
	if #domains == 0 then
		return nil
	end
	return domains[1].name
end

if is_windows() then
	local wsl_default_domain = pick_wsl_default_domain()
	if wsl_default_domain then
		config.default_domain = wsl_default_domain
	end
end

config.use_ime = true
config.macos_forward_to_ime_modifier_mask = "CTRL|SHIFT"

config.color_scheme = "Gruvbox dark, soft (base16)"
config.window_background_opacity = 0.9
config.win32_system_backdrop = "Acrylic"
config.macos_window_background_blur = 40

local font_with_fallback = wezterm.font_with_fallback({
	"Moralerspace Neon HW",
})
config.font = font_with_fallback
local font_size = is_windows() and 10.0 or 12.0
config.font_size = font_size
config.harfbuzz_features = { "calt", "liga=0", "clig=0" }

config.scrollback_lines = 30000
config.enable_scroll_bar = true

-- config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"
config.use_fancy_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.window_frame = {
	font = font_with_fallback,
	font_size = font_size,
}

config.inactive_pane_hsb = {
	saturation = 0.9,
	brightness = 0.5,
}

config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }
config.keys = {
	{
		key = "K",
		mods = "CTRL|SHIFT",
		action = wezterm.action.Multiple({
			wezterm.action.ClearScrollback("ScrollbackAndViewport"),
			wezterm.action.SendKey({ key = "L", mods = "CTRL" }),
		}),
	},
	{
		key = "Space",
		mods = "LEADER",
		action = wezterm.action.ShowLauncherArgs({
			flags = "FUZZY|TABS|WORKSPACES|DOMAINS|COMMANDS",
			title = "Launcher",
		}),
	},
	{ key = "a", mods = "LEADER|CTRL", action = wezterm.action.SendKey({ key = "Space", mods = "CTRL" }) },
	{
		key = "\\",
		mods = "LEADER",
		action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "-",
		mods = "LEADER",
		action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "h",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Left"),
	},
	{
		key = "j",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Down"),
	},
	{
		key = "k",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Up"),
	},
	{
		key = "l",
		mods = "LEADER",
		action = wezterm.action.ActivatePaneDirection("Right"),
	},
	{
		key = "[",
		mods = "LEADER",
		action = wezterm.action.ActivateCopyMode,
	},
	{
		key = "z",
		mods = "LEADER",
		action = wezterm.action.TogglePaneZoomState,
	},
	{
		key = "x",
		mods = "LEADER",
		action = wezterm.action.CloseCurrentPane({ confirm = true }),
	},
	{
		key = "c",
		mods = "LEADER",
		action = wezterm.action.SpawnTab("CurrentPaneDomain"),
	},
	{
		key = "w",
		mods = "LEADER",
		action = wezterm.action.CloseCurrentTab({ confirm = true }),
	},
	{
		key = "n",
		mods = "LEADER",
		action = wezterm.action.SpawnWindow,
	},
	{
		key = "p",
		mods = "LEADER",
		action = wezterm.action.PaneSelect,
	},
}

for i = 1, 9 do
	table.insert(config.keys, {
		key = tostring(i),
		mods = "LEADER",
		action = wezterm.action.ActivateTab(i - 1),
	})
end

wezterm.on("gui-startup", function(cmd)
	local tab, pane, window = wezterm.mux.spawn_window(cmd or {})
	window:gui_window():maximize()
end)

return config
