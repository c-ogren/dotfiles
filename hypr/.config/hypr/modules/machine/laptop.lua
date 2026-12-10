--------------------------------------------------
-- Laptop only (XPS 15 9560, Intel HD 630): lighter eye candy
--------------------------------------------------
-- hyprland.lua loads this on laptops (see vars.lua), after appearance.lua.
-- It turns on most of the desktop's look (machine/desktop.lua), minus what
-- costs the 4K iGPU on every frame or isn't wanted here:
--   - no glow: it is redrawn over the whole focused window on every update
--     (keystrokes included), measured at ~16% extra GPU time, more than
--     rounding (~4%), blur (~3%), shadows and animations (~0%) together
--   - no blur (bar, launcher, notifications): it is recomputed at 4K on every
--     frame of a workspace switch, measured at ~20% extra GPU time while
--     switching, and the 90-95% opaque bar barely shows it
--   - workspaces switch with a short plain slide: slidefade draws and blends
--     both workspaces, measured at ~8% more GPU time than a slide
--   - no rotating border gradient: it redraws the border constantly
--   - no motion blur or wobble while dragging
-- Apply edits with `hyprctl reload`, then check `hyprctl configerrors`.

-- Don't set AQ_NO_MODIFIERS: it forces Hyprland's 4K screen buffers to LINEAR,
-- the slowest layout for the iGPU to render into, and it adds typing lag.

hl.config({
	decoration = {
		rounding = 12,
		-- 2 is a circle; higher is squarer ("squircle").
		rounding_power = 3,

		shadow = {
			enabled = true,
			range = 24,
			render_power = 3,
			color = "rgba(010409cc)",
			color_inactive = "rgba(01040966)",
			offset = { 0, 6 },
		},
	},

	animations = {
		enabled = true,
	},
})

--------------------------------------------------
-- Animations
--------------------------------------------------
-- Same as the desktop, minus the rotating border (borderangle), and
-- workspaces slide plainly and quicker (see the top of this file).

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

--------------------------------------------------
-- foot server (footclient is the laptop's terminal, see vars.lua)
--------------------------------------------------
-- foot ships foot-server.socket: systemd listens on the socket and starts
-- the server on the first footclient, and again if the server ever exits.
-- Starting it here, after handing systemd this session's WAYLAND_DISPLAY,
-- works at every login without enabling anything outside the dotfiles.

hl.on("hyprland.start", function()
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY && systemctl --user start foot-server.socket")
end)
