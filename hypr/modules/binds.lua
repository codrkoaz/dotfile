---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
terminal = "kitty --single-instance"
fileManager = "thunar"
menu = "fuzzel"

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)

hl.bind(
  mainMod .. " + M",
  hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)

hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
-- hl.bind(mainMod .. " +  P", hl.dsp.exec_cmd(power))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("zen-browser"))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("/home/koaz/.config/waybar/scripts/launch.sh"))
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only

-- Dynamic Island Power Menu
hl.bind("ALT + P", hl.dsp.exec_cmd("qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island openPowerMenu"))
-- Dynamic Island App Launcher
hl.bind(
  "ALT + SPACE", hl.dsp.exec_cmd("qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island openLauncher")
)
-- Alt Keybinds to open wallpapers & themes
hl.bind("ALT + W", hl.dsp.exec_cmd("qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island openWallpapers"))

hl.bind("ALT + T", hl.dsp.exec_cmd("qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island openThemes"))

-- Screenshots
hl.bind("ALT + A", hl.dsp.exec_cmd("bash ~/Dev/dotfile/quickshell/settings/island-screenshot area"))
hl.bind("Print", hl.dsp.exec_cmd("bash ~/Dev/dotfile/quickshell/settings/island-screenshot full"))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

---------------------
---- MEDIA KEYS -----
---------------------

-- Volume controls: adjust audio and show the Dynamic Island OSD

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(
  "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island showVolume"
), {
  locked = true,
  repeating = true
})

hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(
  "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%- && qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island showVolume"
), {
  locked = true,
  repeating = true
})

hl.bind("XF86AudioMute", hl.dsp.exec_cmd(
  "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island showMute"
), {
  locked = true,
  repeating = true
})

-- Microphone mute
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), {
  locked = true,
  repeating = true
})

-- Brightness controls
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(
  "brightnessctl -e4 -n2 set 5%+ && qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island showBrightness"
), {
  locked = true,
  repeating = true
})

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(
  "brightnessctl -e4 -n2 set 5%- && qs -p /home/koaz/Dev/dotfile/quickshell/shell.qml ipc call island showBrightness"
), {
  locked = true,
  repeating = true
})

---------------------
---- MEDIA PLAYER ----
---------------------

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })



