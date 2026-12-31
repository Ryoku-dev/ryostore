-- Ryoku: the window borders, corners and shadow of Bound's theme.toml. Its layout, title bar and desktop
-- widgets are not in yet.
hl.config({
  general = {
    col = {
      active_border = "rgb(fff6e4)",
      inactive_border = "rgb(001317)",
    }
  },

  decoration = {
    rounding = 12,
    shadow = {
      enabled = true,
      range = 1,
      render_power = 4,
      color = "rgb(001317)",
    },
  },
})
