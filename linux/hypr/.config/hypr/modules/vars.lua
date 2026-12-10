-- Shared values used across modules.

-- Laptop or desktop; hyprland.lua loads modules/machine/<machine>.lua.
-- The firmware's chassis type decides first, so the laptop stays a laptop with
-- its battery out or dead. A battery is the fallback when the firmware doesn't say.
local portable_chassis = {
	["8"] = true, -- portable
	["9"] = true, -- laptop
	["10"] = true, -- notebook (the XPS 15 9560)
	["14"] = true, -- sub notebook
	["31"] = true, -- convertible
	["32"] = true, -- detachable
}

local function chassis_is_portable()
	local file = io.open("/sys/class/dmi/id/chassis_type")
	if not file then
		return false
	end
	local chassis = file:read("*l")
	file:close()
	return portable_chassis[chassis] == true
end

local function has_battery()
	local handle = io.popen("ls -d /sys/class/power_supply/BAT* 2>/dev/null")
	if not handle then
		return false
	end
	local found = handle:read("*l") ~= nil
	handle:close()
	return found
end

local machine = (chassis_is_portable() or has_battery()) and "laptop" or "desktop"

-- The laptop uses foot: it draws on the CPU, so keystrokes show up much sooner
-- than in Ghostty on the laptop's 4K Intel iGPU. The desktop keeps Ghostty.
-- footclient opens its windows in one shared foot server (started in
-- laptop.lua), so new windows appear at once and share the loaded fonts.
-- class_flag sets the window class that window rules match (sysmonitor).
local terminals = {
	laptop = { cmd = "footclient", class_flag = "--app-id" },
	desktop = { cmd = "ghostty", class_flag = "--class" },
}

return {
	machine = machine,
	mainMod = "SUPER",
	terminal = terminals[machine].cmd,
	terminal_class_flag = terminals[machine].class_flag,
	menu = "rofi -show drun",
	-- Static wallpaper from the `wallpaper` stow package: the laptop's wallpaper,
	-- and the desktop's fallback. Also used by hyprlock.conf; keep the two in sync.
	wallpaper = "$HOME/wallpaper/wallpaper.png",
}
