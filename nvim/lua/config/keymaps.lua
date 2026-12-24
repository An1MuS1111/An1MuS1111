-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Exit insert mode with jk or jj
vim.keymap.set("i", "jk", "<esc>", { desc = "Escape insert mode" })
vim.keymap.set("i", "jj", "<esc>", { desc = "Escape insert mode" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { noremap = true })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { noremap = true })

if vim.fn.has("linux") == 1 then
  vim.keymap.set("i", "<C-BS>", "<C-w>", { desc = "Delete word backwards (Linux)" })
end

-- Neovide: zoom in/out with Ctrl +/-, reset with Ctrl 0
if vim.g.neovide then
  vim.g.neovide_scale_factor = vim.g.neovide_scale_factor or 1.0
  local function zoom(delta)
    vim.g.neovide_scale_factor = delta and vim.g.neovide_scale_factor * delta or 1.0
  end
  local modes = { "n", "i", "v", "t" }
  vim.keymap.set(modes, "<C-=>", function() zoom(1.1) end, { desc = "Zoom in (Neovide)" })
  vim.keymap.set(modes, "<C-+>", function() zoom(1.1) end, { desc = "Zoom in (Neovide)" })
  vim.keymap.set(modes, "<C-->", function() zoom(1 / 1.1) end, { desc = "Zoom out (Neovide)" })
  vim.keymap.set(modes, "<C-0>", function() zoom(nil) end, { desc = "Reset zoom (Neovide)" })

  -- Ctrl+/ opens an Alacritty popup on the project's tmux session (replaces LazyVim's built-in terminal)
  local function project_root()
    local buf = vim.api.nvim_get_current_buf()
    if vim.bo[buf].buftype ~= "" or vim.api.nvim_buf_get_name(buf) == "" then
      -- Explorer, dashboard etc.: go by the most recently used file instead
      local last = -1
      for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if b.name ~= "" and vim.bo[b.bufnr].buftype == "" and b.lastused > last then
          last, buf = b.lastused, b.bufnr
        end
      end
    end
    return vim.fs.root(buf, ".git") or LazyVim.root({ buf = buf })
  end
  local function toggle_term()
    vim.system({ vim.fn.expand("~/.local/bin/neovide-term"), project_root() }, { detach = true })
  end
  vim.keymap.set(modes, "<C-/>", toggle_term, { desc = "Terminal popup (Neovide)" })
  vim.keymap.set(modes, "<C-_>", toggle_term, { desc = "which_key_ignore" })
end

-- if vim.fn.has("wsl") == 1 then
--   -- Force Ctrl + v to enter Visual Block mode (overriding any paste mappings)
--   vim.keymap.set("n", "<C-v>", "<C-v>", { desc = "Visual block mode" })
--   vim.keymap.set("v", "<C-v>", "<C-v>", { desc = "Visual block mode" })
-- end
