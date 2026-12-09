-- Shared values used across modules.

-- A battery means the laptop. hyprland.lua loads modules/machine/<machine>.lua.
local function has_battery()
	local handle = io.popen("ls -d /sys/class/power_supply/BAT* 2>/dev/null")
	if not handle then
		return false
	end
	local found = handle:read("*l") ~= nil
	handle:close()
	return found
end

local machine = has_battery() and "laptop" or "desktop"

-- The laptop uses foot: it draws on the CPU, so keystrokes show up much sooner
-- than in Ghostty on the laptop's 4K Intel iGPU. The desktop keeps Ghostty.
-- class_flag sets the window class that window rules match (sysmonitor).
local terminals = {
	laptop = { cmd = "foot", class_flag = "--app-id" },
	desktop = { cmd = "ghostty", class_flag = "--class" },
}

return {
	machine = machine,
	mainMod = "SUPER",
	terminal = terminals[machine].cmd,
	terminal_class_flag = terminals[machine].class_flag,
	menu = "rofi -show drun",
	-- Also used by hyprlock.conf; keep the two in sync.
	wallpaper = "$HOME/wallpaper/wallpaper.png",
}
