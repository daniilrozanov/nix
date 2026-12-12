-- TODO: try to make hyprland keep env variable instead of setting it manually
-- Now hyprland removes variables that was set by nix conf (looks like error).
-- So to be removed in future
hl.env("LD_LIBRARY_PATH", "/run/current-system/sw/lib/pipewire")

-- XWayland apps scale factor
hl.env("GDK_SCALE", "2")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "2")
hl.env("QT_ENABLE_HIGHDPI_SCALING", "1")

hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "auto",
})

hl.monitor({
  output = "desc:Huawei Technologies Co. Inc. MateView",
  mode = "highres",
  position = "auto",
  scale = "auto",
})

local terminal = "kitty"
local fileManager = "thunar"
local menu = "rofi -show drun"
local browser = "firefox"

hl.on("hyprland.start", function()
  hl.exec_cmd("hyprpaper")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("quickshell")
  hl.exec_cmd("systemctl --user enable --now hyprpolkitagent.service")
end)

local screenshotWindow = "eval $(hyprshot -m window -f $(date '+%Y-%m-%dT%H%M%S').png -o $HOME/Pictures/Screenshots -z)"
local screenshotRegion = "hyprshot -m region -f $(date '+%Y-%m-%dT%H%M%S').png -o $HOME/Pictures/Screenshots -z"

hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,

    border_size = 1,

    col = {
      active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
      inactive_border = "rgba(595959aa)",
    },

    resize_on_border = false,

    allow_tearing = false,

    -- layout = "dwindle",
    layout = "scrolling",
  },

  decoration = {
    rounding = 10,
    rounding_power = 2,

    active_opacity = 1.0,
    inactive_opacity = 1.0,

    shadow = {
      enabled = true,
      range = 4,
      render_power = 3,
      color = 0xee1a1a1a,
    },

    blur = {
      enabled = true,
      size = 3,
      passes = 3,
      vibrancy = 0.1696,
    },
  },

  animations = {
    enabled = true,
  },

  group = {
    groupbar = {
      font_size = 14,
    },
  },

  -- dwindle layout
  dwindle = {
    preserve_split = true, -- You probably want this
  },

  -- scrolling layout
  scrolling = {
    fullscreen_on_one_column = true,
  },

  input = {
    kb_layout = "us, ru",
    kb_variant = "",
    kb_model = "",
    kb_options = "grp:alt_shift_toggle",
    kb_rules = "",

    repeat_rate = 35,
    repeat_delay = 400,

    follow_mouse = 1,

    sensitivity = 0,

    touchpad = {
      natural_scroll = true,
    },
  },

  cursor = {
    inactive_timeout = 60,
  },

  xwayland = {
    force_zero_scaling = true,
  },

  misc = {
    force_default_wallpaper = 0, -- Set to 0 or 1 to disable the anime mascot wallpapers
    disable_hyprland_logo = false, -- If true disables the random hyprland logo / anime girl background. :(
  },
})

hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })
hl.gesture({ fingers = 2, direction = "pinch", mods = "SUPER", action = "cursorZoom", zoom_level = 1, mode = "live" })

-- Smart gaps
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
hl.window_rule({
  name = "no-gaps-wtv1",
  match = { float = false, workspace = "w[tv1]" },
  border_size = 0,
  rounding = 0,
})
hl.window_rule({
  name = "no-gaps-f1",
  match = { float = false, workspace = "f[1]" },
  border_size = 0,
  rounding = 0,
})

-- Ignore maximize requests from all apps.
hl.window_rule({
  name = "suppress-maximize-events",
  match = { class = ".*" },

  suppress_event = "maximize",
})

local mainMod = "SUPER"

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("handy --toggle-transcription"))
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.exec_cmd("handy --toggle-post-process"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
-- hl.bind(mainMod .. " + C", hl.dsp.window.center())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + G", function() end)
hl.bind(mainMod .. " + SHIFT + G", function() end)
hl.bind(mainMod .. " + CTRL + G", hl.dsp.group.toggle())

local navBinds = {
  ["left"] = { "left", "H" },
  ["right"] = { "right", "L" },
  ["up"] = { "up", "K" },
  ["down"] = { "down", "J" },
}

for direction, binds in pairs(navBinds) do
  hl.bind(mainMod .. " + " .. binds[1], hl.dsp.focus({ direction = direction }))
  hl.bind(mainMod .. " + " .. binds[2], hl.dsp.focus({ direction = direction }))
  hl.bind(mainMod .. " + SHIFT + " .. binds[1], hl.dsp.window.move({ direction = direction }))
  hl.bind(mainMod .. " + SHIFT + " .. binds[2], hl.dsp.window.move({ direction = direction }))
end

for i = 1, 10 do
  local key = i % 10
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous_per_monitor" }))

-- colresize
-- hl.bind(mainMod .. " + period", hl.dsp.layout("move +col"))
hl.bind(mainMod .. " + comma", hl.dsp.layout("swapcol l"))
hl.bind(mainMod .. " + period", hl.dsp.layout("swapcol r"))
hl.bind(mainMod .. " + R", hl.dsp.layout("colresize +conf"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.layout("colresize -conf"))

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
  "XF86AudioRaiseVolume",
  hl.dsp.exec_cmd("sh $HOME/.config/hypr/volume.sh up"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioLowerVolume",
  hl.dsp.exec_cmd("sh $HOME/.config/hypr/volume.sh down"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioMute",
  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioMicMute",
  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
  { locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Follow the bar's selected player, with playerctl as a fallback without Quickshell.
local mediaCommand = 'sh "$HOME/.config/hypr/media.sh" '
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(mediaCommand .. "next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(mediaCommand .. "play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(mediaCommand .. "play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(mediaCommand .. "previous"), { locked = true })
hl.bind("SHIFT + XF86AudioNext", hl.dsp.exec_cmd(mediaCommand .. "next-player"), { locked = true })
hl.bind("SHIFT + XF86AudioPrev", hl.dsp.exec_cmd(mediaCommand .. "previous-player"), { locked = true })

hl.bind("Print", hl.dsp.exec_cmd(screenshotWindow))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(screenshotRegion))

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 329.2633, dampening = 18.8273644 })

hl.animation({ leaf = "global", enabled = true, speed = 3, bezier = "default" })
-- hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
-- hl.animation({ leaf = "windows", enabled = true, speed = 2.79, spring = "easy" })
-- hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.1, spring = "easy", style = "popin 87%" })
-- hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
-- hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
-- hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
-- hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
-- hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
-- hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
-- hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
-- hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
-- hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
-- hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
-- hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
-- hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
-- hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

hl.layer_rule({
  -- Full regex match, not a prefix; shared with quickshell/Config.qml.
  match = { namespace = "quickshell:notification(s|-history)" },
  blur = true,
})
