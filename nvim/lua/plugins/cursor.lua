return {
  "sphamba/smear-cursor.nvim",
  -- Neovide animates the cursor itself; running both draws a second "shadow" cursor
  cond = not vim.g.neovide,
  opts = {
    stiffness = 0.8,
    trailing_stiffness = 0.6,
    stiffness_insert_mode = 0.7,
    trailing_stiffness_insert_mode = 0.7,
    damping = 0.95,
    damping_insert_mode = 0.95,
  },
}
