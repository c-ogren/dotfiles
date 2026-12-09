--------------------------------------------------
-- Environment
--------------------------------------------------

-- Machine-specific variables are in machine/laptop.lua / machine/desktop.lua.

local vars = require("modules.vars")

-- foot on the laptop, ghostty on the desktop (vars.lua), for anything Hyprland
-- launches, such as udiskie's "Browse". autostart.lua exports it to systemd/dbus.
hl.env("TERMINAL", vars.terminal)

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
