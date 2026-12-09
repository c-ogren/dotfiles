-- Hyprland 0.57.0 configuration
--
-- Entry point; everything lives in modules/ (paths are relative to this file).
--   vars        shared values (which machine, its terminal, mod key, launcher,
--               wallpaper)
--   env         environment variables
--   monitors    monitor layout
--   appearance  general/decoration/input/misc/layout options
--   autostart   startup applications
--   binds       key and mouse bindings
--   rules       window rules
--   machine/    per-machine overrides, loaded last so they win:
--               laptop.lua (laptop chassis or battery: lighter eye candy) or
--               desktop.lua (full eye candy)

require("modules.env")
require("modules.monitors")
require("modules.appearance")
require("modules.autostart")
require("modules.binds")
require("modules.rules")

require("modules.machine." .. require("modules.vars").machine)
