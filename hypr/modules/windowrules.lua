--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- hl.window_rule({
--   name = "suppress-maximize-events",
--   match = { class = ".*" },
--   suppress_event = "maximize"
-- })

hl.window_rule({
  name = "fix-xwayland-drags",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false
  },
  no_focus = true
})

-- Transparent Kitty terminal
hl.window_rule({
  name = "kitty-glass",
  match = {
    class = "kitty"
  },
  opacity = "0.7 0.75"
})
-- Open every window floating, like Windows
hl.window_rule({
  name = "float-everything",
  match = { class = ".*" },
  float = true
})
